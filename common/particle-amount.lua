-- How many particles the weather effects make, from the startup settings.
local particle_amount = {}

-- A probability above 1 makes no more particles, so the expected number per tick is split into repeats and a chance for
-- each repeat.
---@param effect table
---@param multiplier any
function particle_amount.scale(effect, multiplier)
    if multiplier == 1 then return end

    local expected = (effect.probability or 1) * (effect.repeat_count or 1) * multiplier
    -- 0.1 * 3 is a little above 0.3 in floating point: no extra repeat for that
    local repeat_count = math.max(1, math.ceil(expected - 1e-9))
    effect.repeat_count = repeat_count
    effect.probability = math.min(1, expected / repeat_count)
end

---@param trigger table
---@param visit fun(effect: table)
function particle_amount.each_smoke(trigger, visit)
    ---@param source_effects table
    local function visit_source_effects(source_effects)
        if type(source_effects) ~= "table" then return end
        if source_effects.type then
            if source_effects.type == "create-trivial-smoke" then visit(source_effects) end
            return
        end
        for _, effect in pairs(source_effects) do
            if type(effect) == "table" and effect.type == "create-trivial-smoke" then visit(effect) end
        end
    end

    ---@param delivery table
    local function visit_delivery(delivery)
        if type(delivery) ~= "table" then return end
        if delivery.source_effects ~= nil then
            visit_source_effects(delivery.source_effects)
        end
    end

    if type(trigger) ~= "table" then return end
    local delivery = trigger.action_delivery
    if type(delivery) ~= "table" then return end
    if delivery.source_effects ~= nil then
        visit_delivery(delivery)
    else
        for _, item in pairs(delivery) do visit_delivery(item) end
    end
end

-- At 0 it adds nothing and removes the smoke made for the trigger, so it takes no place in the game's limit of 255.
---@param effects table
---@param trigger table
---@param multiplier any
function particle_amount.add(effects, trigger, multiplier)
    if multiplier > 0 then
        particle_amount.each_smoke(trigger, function(effect)
            particle_amount.scale(effect, multiplier)
        end)
        table.insert(effects, trigger)
        return
    end

    particle_amount.each_smoke(trigger, function(effect)
        if type(effect.smoke_name) == "string" and data.raw["trivial-smoke"] then
            data.raw["trivial-smoke"][effect.smoke_name] = nil
        end
    end)
end

-- The game does not load a cluster of fewer than 2 particles, so a single one is a direct trigger. Below 1 nothing is
-- added, but the smoke stays: weather/paracelsin.lua recolors pa_snow.
---@param effects table
---@param trigger table
---@param count any
function particle_amount.add_count(effects, trigger, count)
    count = math.floor(count)
    if count < 1 then return end

    if count == 1 then
        trigger.type = "direct"
        trigger.cluster_count = nil
        trigger.distance = nil
        trigger.distance_deviation = nil
    else
        trigger.type = "cluster"
        trigger.cluster_count = count
        if trigger.distance == nil then trigger.distance = 0 end
        if trigger.distance_deviation == nil then trigger.distance_deviation = 0 end
    end
    table.insert(effects, trigger)
end

return particle_amount
