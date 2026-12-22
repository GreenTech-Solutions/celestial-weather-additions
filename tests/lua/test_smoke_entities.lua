-- Run from the mod folder: lua tests/lua/test_smoke_entities.lua
package.path = "./?.lua;" .. package.path

---@param condition any
---@param message string
local function check(condition, message)
    if not condition then error(message, 2) end
end

---@param value any
---@param seen table?
---@return any
local function deepcopy(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for key, entry in pairs(value) do result[deepcopy(key, seen)] = deepcopy(entry, seen) end
    return result
end

rawset(table, "deepcopy", deepcopy)
rawset(_G, "table_size", function(list)
    local count = 0
    for _ in pairs(list) do count = count + 1 end
    return count
end)
rawset(_G, "log", function() end)
rawset(_G, "defines", { prototypes = { entity = { ["smoke-with-trigger"] = 0 } } })

local smoke_dedup = require("common.smoke-dedup")
local smoke_entities = require("common.smoke-entities")

-- a data stage with one planet that emits each of `smokes` once a tick
---@param smokes table<string, table>
---@param others table<string, table>? smokes that existed before this mod
---@return table<string, table> trivial
---@return table<string, table> entities
---@return table planet
---@return table<string, boolean> before
local function load_stage(smokes, others)
    local raw = { ["trivial-smoke"] = {}, ["smoke-with-trigger"] = {}, planet = {} }
    local before = {}
    for name, smoke in pairs(others or {}) do
        smoke.type, smoke.name = "trivial-smoke", name
        raw["trivial-smoke"][name] = smoke
        before[name] = true
    end
    local names = {}
    for name, smoke in pairs(smokes) do
        smoke.type, smoke.name = "trivial-smoke", name
        smoke.duration = smoke.duration or 600
        raw["trivial-smoke"][name] = smoke
        names[#names + 1] = name
    end
    table.sort(names)
    local effects = {}
    for _, name in ipairs(names) do
        effects[#effects + 1] = { type = "direct", action_delivery = { type = "instant",
            source_effects = { type = "create-trivial-smoke", smoke_name = name } } }
    end
    local planet = { type = "planet", name = "test", player_effects = effects }
    raw.planet.test = planet
    rawset(_G, "data", { raw = raw, extend = function(_, list)
        for _, prototype in ipairs(list) do raw[prototype.type][prototype.name] = prototype end
    end })
    return raw["trivial-smoke"], raw["smoke-with-trigger"], planet, before
end

---@param smokes table<string, table>
---@param others table<string, table>?
---@return table<string, table> trivial
---@return table<string, table> entities
---@return table planet
local function run(smokes, others)
    local trivial, entities, planet, before = load_stage(smokes, others)
    smoke_entities.run(before)
    return trivial, entities, planet
end

-- a fixed size moves, with the size in the animation
do
    local trivial, entities, planet = run({
        spark = { start_scale = 0.25, end_scale = 0.25, spread_duration = 900, animation = { filename = "a.png", shift = { -0.5, 1 } } },
        dust = { start_scale = 2, end_scale = 2, animation = { filename = "a.png", scale = 1.5,
            shift = { x = 1, y = -2 } } },
    })
    check(not trivial.spark and not trivial.dust, "fixed-size smokes are still trivial")
    local spark, dust = entities.spark, entities.dust
    check(spark and dust, "fixed-size smokes did not become entities")
    check(spark.animation.scale == 0.25, "an animation without a scale is not scaled from 1")
    check(spark.animation.shift[1] == -0.125 and spark.animation.shift[2] == 0.25, "the shift is not scaled")
    check(dust.animation.scale == 3, "the animation's own scale is lost")
    check(dust.animation.shift[1] == 2 and dust.animation.shift[2] == -4, "a shift with x and y is not scaled")
    check(spark.start_scale == 1 and spark.end_scale == 1, "the scales stay on the entity")
    check(spark.spread_duration == 0, "a fixed-size smoke still grows from nothing")
    check(spark.glow_animation == nil, "a glow animation appeared")
    local effect = planet.player_effects[1].action_delivery.source_effects
    check(effect.type == "create-smoke" and effect.entity_name == "dust", "the planet still makes a trivial smoke")
end

-- a changing size, a size of zero or below, and a dense effect stay trivial and keep their scales
do
    local animation = { filename = "a.png", shift = { 1, 1 } }
    local trivial, entities = run({
        growing = { start_scale = 3, end_scale = 5, spread_duration = 400, animation = animation },
        start_only = { start_scale = 2, animation = animation },
        end_only = { end_scale = 2, animation = animation },
        zero = { start_scale = 0, end_scale = 0, animation = animation },
        negative = { start_scale = -1, end_scale = -1, animation = animation },
        dense = { start_scale = 2, end_scale = 2, duration = 2000, spread_duration = 400, animation = animation },
    })
    check(next(entities) == nil, "a smoke that cannot keep its look became an entity")
    for _, name in ipairs({ "growing", "start_only", "end_only", "zero", "negative", "dense" }) do
        check(trivial[name].animation == animation, name .. " got another animation")
    end
    check(animation.scale == nil and animation.shift[1] == 1, "the animation of a trivial smoke changed")
    check(trivial.growing.start_scale == 3 and trivial.growing.end_scale == 5, "the growing smoke lost its scales")
    check(trivial.dense.start_scale == 2 and trivial.dense.end_scale == 2, "the dense smoke lost its scales")
    check(trivial.growing.spread_duration == 400 and trivial.dense.spread_duration == 400,
        "a trivial smoke lost its spread duration")
end

-- a smoke at scale 1, written or not, moves with its animation as it was
do
    local animation = { filename = "a.png", shift = { 1, 1 } }
    local _, entities = run({
        written = { start_scale = 1, end_scale = 1, spread_duration = 400, animation = animation },
        unwritten = { spread_duration = 400, animation = animation },
    })
    check(entities.written.animation == animation and entities.unwritten.animation == animation,
        "an animation at scale 1 was replaced")
    check(animation.scale == nil, "an animation at scale 1 was scaled")
    check(entities.written.spread_duration == 0 and entities.unwritten.spread_duration == 0,
        "a smoke at scale 1 still grows from nothing")
end

-- an animation another prototype uses too stays as it was
do
    local shared = { filename = "a.png", scale = 0.5, shift = { 1, 2 } }
    local glow = { filename = "g.png" }
    local trivial, entities = run(
        { spark = { start_scale = 4, end_scale = 4, animation = shared, glow_animation = glow } },
        { base_smoke = { start_scale = 4, end_scale = 4, animation = shared, glow_animation = glow } })
    check(entities.spark.animation.scale == 2 and entities.spark.glow_animation.scale == 4,
        "the animation or the glow animation is not scaled")
    check(shared.scale == 0.5 and shared.shift[1] == 1 and shared.shift[2] == 2, "the shared animation changed")
    check(glow.scale == nil, "the shared glow animation changed")
    check(trivial.base_smoke.animation == shared and trivial.base_smoke.start_scale == 4,
        "a smoke that existed before this mod changed")
end

-- layers are scaled one by one, a layer used twice only once each time, and the unused top level is left alone
do
    local layer = { filename = "a.png", scale = 0.5, shift = { 1, 0 } }
    local nested = { layers = { { filename = "b.png" } } }
    local animation = { layers = { layer, layer, nested } }
    local _, entities = run({ spark = { start_scale = 4, end_scale = 4, animation = animation } })
    local result = entities.spark.animation
    check(result.scale == nil, "an animation with layers got a scale of its own")
    for index = 1, 2 do
        check(result.layers[index].scale == 2 and result.layers[index].shift[1] == 4,
            "layer " .. index .. " is not scaled once")
    end
    check(result.layers[3].layers[1].scale == 4, "a nested layer is not scaled")
    check(layer.scale == 0.5 and layer.shift[1] == 1 and nested.layers[1].scale == nil, "the original layers changed")
end

-- stripes and filenames take the scale of their animation
do
    local _, entities = run({
        striped = { start_scale = 2, end_scale = 2, animation = {
            stripes = { { filename = "a.png", width_in_frames = 1, height_in_frames = 1 } } } },
        files = { start_scale = 3, end_scale = 3, animation = { filenames = { "a.png" }, lines_per_file = 1 } },
    })
    check(entities.striped.animation.scale == 2 and entities.files.animation.scale == 3,
        "stripes or filenames are not scaled")
    check(entities.striped.animation.stripes[1].filename == "a.png", "the stripes are lost")
end

-- over the limit: fixed sizes move before changing ones, whatever the number of particles
do
    local smokes = {
        a_growing = { start_scale = 1, end_scale = 2, duration = 10, animation = { filename = "a.png" } },
        b_dense = { start_scale = 2, end_scale = 2, duration = 2000, animation = { filename = "a.png" } },
    }
    local others = {}
    for index = 1, 254 do others["base_" .. index] = { duration = 1 } end
    local trivial, entities = run(smokes, others)
    check(entities.b_dense and entities.b_dense.animation.scale == 2, "the dense fixed size did not move first")
    check(trivial.a_growing and trivial.a_growing.end_scale == 2, "a changing size moved though there was room")
end

do
    local others = {}
    for index = 1, 255 do others["base_" .. index] = { duration = 1 } end
    local animation = { filename = "a.png" }
    local _, entities = run(
        { growing = { start_scale = 3, end_scale = 5, spread_duration = 400, animation = animation } }, others)
    check(entities.growing.animation == animation and animation.scale == nil, "a changing size was baked")
    check(entities.growing.start_scale == 3 and entities.growing.end_scale == 5, "a changing size lost its scales")
    check(entities.growing.spread_duration == 400, "a changing size lost its spread duration")
end

-- identical smokes are merged first, the kept one is scaled once
do
    ---@param filename string
    ---@return table
    local function spark(filename)
        return { start_scale = 0.5, end_scale = 0.5, animation = { filename = filename, scale = 2 } }
    end
    local trivial, entities, planet, before = load_stage({ one = spark("a.png"), two = spark("a.png") })
    smoke_dedup.run(before)
    smoke_entities.run(before)
    check(entities.one and not entities.two and next(trivial) == nil, "the copies were not merged and moved")
    check(entities.one.animation.scale == 1, "the merged smoke is not scaled once")
    for _, trigger in ipairs(planet.player_effects) do
        check(trigger.action_delivery.source_effects.entity_name == "one", "an effect does not make the kept smoke")
    end
end

print("smoke entities: ok")
