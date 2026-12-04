-- The engine allows at most 255 trivial-smoke prototypes in the whole game ("Reached id limit for trivial-smoke"),
-- while entities share a limit of 65535. A smoke-with-trigger entity has the same fields as a trivial-smoke and the
-- "create-smoke" effect the same as "create-trivial-smoke", so the look does not change. An entity costs more to
-- update, so only the sparse effects move: clouds, sparks, light dust. Dense ones (snowfall, sand storms) stay
-- trivial-smokes; they move too only when the game would not load otherwise.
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

local function convert(names)
    local smokes = data.raw["trivial-smoke"]
    local chosen = {}
    for _, name in pairs(names) do
        local smoke = smokes[name]
        if smoke and not entity_name_taken(name) then
            smokes[name] = nil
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

    local sparse, dense = {}, {}
    for _, name in ipairs(own) do
        table.insert(alive[name] <= SPARSE_ALIVE and sparse or dense, name)
    end
    local moved = convert(sparse)

    -- still over the limit: the game would not load, so the lightest of the dense ones move too
    local forced = {}
    local over = table_size(smokes) - LIMIT
    if over > 0 then
        for _, name in ipairs(dense) do
            if over <= 0 then break end
            table.insert(forced, name)
            over = over - 1
        end
        for name in pairs(convert(forced)) do moved[name] = true end
    end

    log("celestial-weather-additions-updated: " .. table_size(moved) .. " smokes became entities, "
        .. table_size(smokes) .. " trivial-smoke prototypes left (limit " .. LIMIT .. ")")
    if #forced > 0 then
        log("celestial-weather-additions-updated: over the trivial-smoke limit, dense smokes became entities too: "
            .. table.concat(forced, ", "))
    end
    if table_size(smokes) > LIMIT then
        log("celestial-weather-additions-updated: " .. table_size(smokes)
            .. " trivial-smoke prototypes, the game allows " .. LIMIT .. "; other mods have to free some")
    end
end

return smoke_entities
