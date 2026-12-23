-- Run from the mod folder: lua tests/lua/test_particle_amount.lua
package.path = "./?.lua;" .. package.path

---@param condition any
---@param message string
local function check(condition, message)
    if not condition then error(message, 2) end
end

rawset(_G, "data", { raw = { ["trivial-smoke"] = { own = {}, other = {} } } })
local particle_amount = require("common.particle-amount")

do
    local effect = { type = "create-trivial-smoke" }
    particle_amount.scale(effect, 1)
    check(effect.probability == nil and effect.repeat_count == nil, "scale at 1 changed unset fields")
    effect.probability, effect.repeat_count = 0.25, 3
    particle_amount.scale(effect, 1)
    check(effect.probability == 0.25 and effect.repeat_count == 3, "scale at 1 changed set fields")
end

for _, pair in ipairs({
    {0.2, 1}, {0.1, 1}, {0.15, 1}, {0.5, 2}, {0.25, nil}, {nil, nil}
}) do
    for _, multiplier in ipairs({0.01, 0.5, 1.5, 3, 20}) do
        local original_probability, original_repeat = pair[1], pair[2]
        local expected = (original_probability or 1) * (original_repeat or 1) * multiplier
        local effect = { type = "create-trivial-smoke", probability = original_probability, repeat_count = original_repeat }
        particle_amount.scale(effect, multiplier)
        check(math.abs(effect.probability * effect.repeat_count - expected) < 1e-9, "scaled expected amount differs")
        check(effect.probability > 0 and effect.probability <= 1, "scaled probability is out of range")
        check(effect.repeat_count % 1 == 0 and effect.repeat_count <= expected + 1, "repeat_count is invalid")
    end
end

do
    local effect = { probability = 0.15 }
    particle_amount.scale(effect, 20)
    check(effect.repeat_count == 3 and effect.probability == 1, "0.15 times 20 was not represented as three repeats")
end

do
    local effect = { probability = 1 }
    particle_amount.scale(effect, 1 + 5e-10)
    check(effect.repeat_count == 1 and effect.probability == 1,
        "a value just above one escaped the probability cap")
end

do
    local effect = { probability = 1 }
    particle_amount.scale(effect, 1e-10)
    check(effect.repeat_count == 1 and effect.probability == 1e-10,
        "a tiny positive multiplier did not retain a single repeat")
end

do
    local visited = {}
    local visit = function(effect) visited[#visited + 1] = effect end
    particle_amount.each_smoke({}, visit)
    particle_amount.each_smoke({ action_delivery = {} }, visit)
    particle_amount.each_smoke({ action_delivery = {
        { source_effects = { { type = "create-trivial-smoke", smoke_name = "one" },
            { type = "create-entity", entity_name = "ignored" }, "ignored" } },
        { source_effects = { type = "create-trivial-smoke", smoke_name = "two" } },
        "invalid delivery", function() end
    } }, visit)
    particle_amount.each_smoke({ action_delivery = { source_effects = "ignored" } }, visit)
    particle_amount.each_smoke({ action_delivery = { source_effects = { type = "create-entity", entity_name = "ignored" } } }, visit)
    check(#visited == 2 and visited[1].smoke_name == "one" and visited[2].smoke_name == "two",
        "each_smoke visited an invalid effect or skipped a smoke")
end

do
    local effects = {}
    local trigger = { action_delivery = { source_effects = { type = "create-trivial-smoke", smoke_name = "own" } } }
    particle_amount.add(effects, trigger, 0)
    check(#effects == 0 and data.raw["trivial-smoke"].own == nil and data.raw["trivial-smoke"].other ~= nil,
        "add at zero did not remove only its smoke")
    local trivial_smokes = data.raw["trivial-smoke"]
    data.raw["trivial-smoke"] = nil
    particle_amount.add(effects, { action_delivery = { source_effects = {
        type = "create-trivial-smoke", smoke_name = "missing-category" } } }, 0)
    data.raw["trivial-smoke"] = trivial_smokes
    particle_amount.add(effects, { action_delivery = { source_effects = { type = "create-trivial-smoke" } } }, 0)
    local scaled = { action_delivery = { source_effects = { type = "create-trivial-smoke", smoke_name = "other", probability = 0.5 } } }
    particle_amount.add(effects, scaled, 0.5)
    check(#effects == 1 and scaled.action_delivery.source_effects.probability == 0.25,
        "add did not scale and add a positive multiplier")
    local scaled20 = { action_delivery = { source_effects = {
        type = "create-trivial-smoke", smoke_name = "other", probability = 0.5 } } }
    particle_amount.add(effects, scaled20, 20)
    local smoke20 = scaled20.action_delivery.source_effects
    check(#effects == 2 and smoke20.probability == 1 and smoke20.repeat_count == 10,
        "add at 20 did not scale and add the trigger")
end

do
    local effects = {}
    local smoke_a = { type = "create-trivial-smoke", smoke_name = "other", probability = 0.4, repeat_count = 3 }
    local smoke_b = { type = "create-trivial-smoke", smoke_name = "own-2" }
    local trigger = { action_delivery = { source_effects = { smoke_a, smoke_b } } }
    data.raw["trivial-smoke"]["own-2"] = data.raw["trivial-smoke"].other
    particle_amount.add(effects, trigger, 1)
    check(#effects == 1 and effects[1] == trigger and data.raw["trivial-smoke"].other ~= nil
        and data.raw["trivial-smoke"]["own-2"] ~= nil,
        "add at one did not insert the original trigger and preserve its smoke")
    check(smoke_a.probability == 0.4 and smoke_a.repeat_count == 3,
        "add at one changed the first smoke probability or repeat count")
    check(smoke_b.probability == nil and smoke_b.repeat_count == nil,
        "add at one set probability or repeat count on the second smoke")
end

do
    local effects = {}
    local smoke_a = { type = "create-trivial-smoke", smoke_name = "own" }
    local smoke_b = { type = "create-trivial-smoke", smoke_name = "own-2" }
    local trigger = { action_delivery = { source_effects = { smoke_a, smoke_b } } }
    particle_amount.add(effects, trigger, 0)
    check(#effects == 0 and data.raw["trivial-smoke"].own == nil and data.raw["trivial-smoke"]["own-2"] == nil
        and data.raw["trivial-smoke"].other ~= nil, "add at zero did not remove both of its smokes only")
end

do
    local effects = {}
    local smoke = { type = "create-trivial-smoke", smoke_name = "other" }
    local trigger = { type = "cluster", cluster_count = 8, distance = 8, distance_deviation = 8,
        action_delivery = { source_effects = smoke } }
    particle_amount.add_count(effects, trigger, 0)
    particle_amount.add_count(effects, trigger, 0.5)
    check(#effects == 0 and data.raw["trivial-smoke"].other ~= nil, "add_count below one changed effects or smoke")
    particle_amount.add_count(effects, trigger, 1)
    check(#effects == 1 and trigger.type == "direct" and trigger.cluster_count == nil and trigger.distance == nil
        and trigger.distance_deviation == nil, "add_count one did not make a direct trigger")
    local direct = { type = "direct", action_delivery = { source_effects = smoke } }
    particle_amount.add_count(effects, direct, 2)
    check(direct.type == "cluster" and direct.cluster_count == 2 and direct.distance == 0
        and direct.distance_deviation == 0, "add_count two did not make a cluster")
    local existing = { type = "cluster", distance = 8, distance_deviation = 8 }
    particle_amount.add_count(effects, existing, 8)
    check(existing.cluster_count == 8 and existing.distance == 8 and existing.distance_deviation == 8,
        "add_count overwrote configured cluster distances")
    local fractional = {}
    particle_amount.add_count(effects, fractional, 2.5)
    check(fractional.cluster_count == 2, "add_count did not floor the count")
    local fractional_one = { type = "cluster", cluster_count = 3, distance = 8, distance_deviation = 8 }
    particle_amount.add_count(effects, fractional_one, 1.5)
    check(#effects == 5 and effects[#effects] == fractional_one and fractional_one.type == "direct"
        and fractional_one.cluster_count == nil and fractional_one.distance == nil
        and fractional_one.distance_deviation == nil, "add_count 1.5 did not insert one direct trigger")
end

do
    for _, count in ipairs({ 1, 2, 2.5, 8 }) do
        local effects = {}
        local trigger = {}
        particle_amount.add_count(effects, trigger, count)
        check(#effects == 1 and effects[#effects] == trigger,
            "add_count did not insert exactly one trigger for " .. count)
        if count == 1 then
            check(trigger.type == "direct", "add_count one did not make a direct trigger")
        else
            check(trigger.type == "cluster", "add_count did not make a cluster for " .. count)
        end
    end
end

print("particle amount: ok")
