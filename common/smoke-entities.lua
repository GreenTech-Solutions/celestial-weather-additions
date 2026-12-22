-- The engine allows at most 255 trivial-smoke prototypes in the whole game ("Reached id limit for trivial-smoke"),
-- while entities share a limit of 65535. smoke-with-trigger does not apply start_scale or end_scale, so a smoke with
-- one fixed size gets that scale multiplied into its animation before it is converted. Growing and shrinking smokes
-- stay trivial. If more room is needed, the remaining fixed-size effects move first without changing their
-- appearance; the others move only afterward, and their on-screen size changes.
-- smoke-with-trigger also grows from nothing over spread_duration, so a converted fixed-size smoke gets 0.
-- Measured in 2.1.25, 200 smokes a tick with 600 ticks of life: trivial-smoke +0.03 ms, entity +3.6 ms a tick;
-- 3000 entities alive cost about 0.03 ms.

local smoke_entities = {}

local LIMIT = 255
-- a smoke with at most this many particles alive around one player becomes an entity
local SPARSE_ALIVE = 1500
local PLANET_TYPES = { "planet", "space-location", "surface" }

local function list_of(value)
    if value == nil then return {} end
    if value[1] ~= nil or next(value) == nil then return value end
    return { value }
end

-- calls visit(effect, per_tick) for every create-trivial-smoke effect of a trigger
local function each_smoke_effect(trigger, multiplier, visit)
    for _, item in pairs(list_of(trigger)) do
        local count = multiplier * (item.repeat_count or 1) * (item.probability or 1)
        if item.type == "cluster" then count = count * (item.cluster_count or 1) end
        for _, delivery in pairs(list_of(item.action_delivery)) do
            for _, key in pairs({ "source_effects", "target_effects" }) do
                for _, effect in pairs(list_of(delivery[key])) do
                    local effect_count = count * (effect.repeat_count or 1) * (effect.probability or 1)
                    if effect.type == "create-trivial-smoke" then
                        visit(effect, effect_count)
                    elseif effect.type == "nested-result" then
                        each_smoke_effect(effect.action, effect_count, visit)
                    end
                end
            end
        end
    end
end

local function each_planet(visit)
    for _, type_name in pairs(PLANET_TYPES) do
        for _, prototype in pairs(data.raw[type_name] or {}) do
            if prototype.player_effects then
                local period = math.max(1, prototype.ticks_between_player_effects or 1)
                each_smoke_effect(prototype.player_effects, 1 / period, visit)
            end
        end
    end
end

local function entity_name_taken(name)
    for type_name in pairs(defines.prototypes.entity) do
        if data.raw[type_name] and data.raw[type_name][name] then return true end
    end
    return false
end

-- the scale a smoke keeps for its whole life, nil if it grows, shrinks or is not above 0
---@param smoke table
---@return number?
local function fixed_scale(smoke)
    local scale = smoke.start_scale or 1
    if scale > 0 and (smoke.end_scale or 1) == scale then return scale end
end

-- a copy of the animation drawn `factor` times as large; the original may belong to other prototypes too.
-- The shift is scaled with the picture: it is part of the drawn sprite.
---@param animation table?
---@param factor number
---@return table?
local function scaled_animation(animation, factor)
    if not animation then return nil end
    local result = table.deepcopy(animation)
    if animation.layers then
        -- the game reads nothing but the layers then
        for index, layer in pairs(animation.layers) do
            result.layers[index] = scaled_animation(layer, factor)
        end
    else
        result.scale = (animation.scale or 1) * factor
        local shift = animation.shift
        if shift then
            result.shift = { (shift.x or shift[1]) * factor, (shift.y or shift[2]) * factor }
        end
    end
    return result
end

-- makes the entity look like the fixed-size smoke: no growth, and the scale moves into the animations, which
-- smoke-with-trigger does apply
---@param smoke table
local function bake_scale(smoke)
    local factor = fixed_scale(smoke)
    if not factor then return end
    smoke.spread_duration = 0
    if factor == 1 then return end
    smoke.animation = scaled_animation(smoke.animation, factor)
    smoke.glow_animation = scaled_animation(smoke.glow_animation, factor)
    smoke.start_scale = 1
    smoke.end_scale = 1
end

local function convert(names)
    local smokes = data.raw["trivial-smoke"]
    local chosen = {}
    for _, name in pairs(names) do
        local smoke = smokes[name]
        if smoke and not entity_name_taken(name) then
            smokes[name] = nil
            bake_scale(smoke)
            smoke.type = "smoke-with-trigger"
            smoke.flags = { "not-on-map", "placeable-off-grid", "not-selectable-in-game" }
            smoke.hidden = true
            data:extend({ smoke })
            chosen[name] = true
        end
    end
    each_planet(function(effect)
        if chosen[effect.smoke_name] then
            effect.type = "create-smoke"
            effect.entity_name = effect.smoke_name
            effect.smoke_name = nil
            effect.max_radius = nil
        end
    end)
    return chosen
end

-- `before`: names of the trivial-smokes that existed before this mod made its own
function smoke_entities.run(before)
    local smokes = data.raw["trivial-smoke"]
    if not smokes then return end

    -- particles alive around one player, the largest among the planets
    local alive = {}
    for _, type_name in pairs(PLANET_TYPES) do
        for _, prototype in pairs(data.raw[type_name] or {}) do
            if prototype.player_effects then
                local here = {}
                local period = math.max(1, prototype.ticks_between_player_effects or 1)
                each_smoke_effect(prototype.player_effects, 1 / period, function(effect, per_tick)
                    local smoke = smokes[effect.smoke_name]
                    if smoke then
                        here[effect.smoke_name] = (here[effect.smoke_name] or 0) + per_tick * smoke.duration
                    end
                end)
                for name, count in pairs(here) do
                    alive[name] = math.max(alive[name] or 0, count)
                end
            end
        end
    end

    local own = {}
    for name in pairs(smokes) do
        if not before[name] and alive[name] then table.insert(own, name) end
    end
    table.sort(own, function(a, b)
        if alive[a] ~= alive[b] then return alive[a] < alive[b] end
        return a < b
    end)

    local sparse = {}
    local forced_fixed_size, forced_changing_size = {}, {}
    for _, name in ipairs(own) do
        local fixed = fixed_scale(smokes[name])
        if fixed and alive[name] <= SPARSE_ALIVE then
            table.insert(sparse, name)
            table.insert(forced_fixed_size, name)
        elseif fixed then
            table.insert(forced_fixed_size, name)
        else
            table.insert(forced_changing_size, name)
        end
    end
    local moved = convert(sparse)

    -- still over the limit: the game would not load, so try every untranslated effect
    local forced = {}
    local over = table_size(smokes) - LIMIT
    if over > 0 then
        for _, candidates in ipairs({ forced_fixed_size, forced_changing_size }) do
            for _, name in ipairs(candidates) do
                if over <= 0 then break end
                if not moved[name] then
                    local converted = convert({ name })
                    if converted[name] then
                        moved[name] = true
                        table.insert(forced, name)
                        over = table_size(smokes) - LIMIT
                        if candidates == forced_changing_size then
                            log("celestial-weather-additions-updated: forced " .. name
                                .. " to smoke-with-trigger; its on-screen size will change")
                        end
                    end
                end
            end
            if over <= 0 then break end
        end
    end

    log("celestial-weather-additions-updated: " .. table_size(moved) .. " smokes became entities, "
        .. table_size(smokes) .. " trivial-smoke prototypes left (limit " .. LIMIT .. ")")
    if #forced > 0 then
        log("celestial-weather-additions-updated: over the trivial-smoke limit, additional smokes became entities: "
            .. table.concat(forced, ", "))
    end
    if table_size(smokes) > LIMIT then
        log("celestial-weather-additions-updated: " .. table_size(smokes)
            .. " trivial-smoke prototypes, the game allows " .. LIMIT .. "; other mods have to free some")
    end
end

return smoke_entities
