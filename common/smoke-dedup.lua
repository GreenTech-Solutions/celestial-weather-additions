-- The engine allows at most 255 trivial-smoke prototypes in the whole game, and this mod makes one per planet and
-- effect. Big packs reach the limit ("Reached id limit for trivial-smoke"), so identical smokes this mod made (the
-- same snow on several planets) become one; the look does not change.
-- References in the player effects of planets, space locations and surfaces move to the kept smoke.

local smoke_dedup = {}

local MOD = "celestial-weather-additions-updated"

-- names of the trivial-smoke prototypes that exist now
function smoke_dedup.snapshot()
    local names = {}
    for name in pairs(data.raw["trivial-smoke"] or {}) do
        names[name] = true
    end
    return names
end

-- a stable text form of a value: keys sorted, so equal tables give equal strings
local function serialize(value, skip)
    if type(value) ~= "table" then
        return type(value) .. ":" .. tostring(value)
    end
    local keys = {}
    for key in pairs(value) do
        if not (skip and skip[key]) then
            table.insert(keys, key)
        end
    end
    table.sort(keys, function(a, b)
        local ta, tb = type(a), type(b)
        if ta ~= tb then return ta < tb end
        return a < b
    end)
    local parts = {}
    for _, key in ipairs(keys) do
        table.insert(parts, serialize(key) .. "=" .. serialize(value[key]))
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

-- replaces smoke_name everywhere inside a trigger tree
local function remap_names(node, remap, seen)
    if type(node) ~= "table" or seen[node] then return end
    seen[node] = true
    for key, value in pairs(node) do
        if key == "smoke_name" and type(value) == "string" and remap[value] then
            node[key] = remap[value]
        else
            remap_names(value, remap, seen)
        end
    end
end

local function remap_references(remap)
    local seen = {}
    for _, type_name in pairs({ "planet", "space-location", "surface" }) do
        for _, prototype in pairs(data.raw[type_name] or {}) do
            remap_names(prototype.player_effects, remap, seen)
        end
    end
end

-- merges the smokes made since `before` (a snapshot)
function smoke_dedup.run(before)
    ---@type table<string, table>
    local smokes = data.raw["trivial-smoke"]
    if not smokes then return end

    local names = {}
    for name in pairs(smokes) do
        if not before[name] then
            table.insert(names, name)
        end
    end
    table.sort(names)

    local skip = { name = true }

    -- key -> names of the smokes with that key, the first one is kept
    ---@type table<string, string[]>
    local groups = {}
    ---@type string[]
    local order = {}
    for _, name in ipairs(names) do
        local key = serialize(smokes[name], skip)
        if not groups[key] then
            groups[key] = {}
            table.insert(order, key)
        end
        table.insert(groups[key], name)
    end

    local remap, merged = {}, 0
    for _, key in ipairs(order) do
        local group = groups[key] --[[@as string[] ]]
        if #group > 1 then
            for i = 2, #group do
                remap[group[i]] = group[1]
                smokes[group[i]] = nil
                merged = merged + 1
                log(MOD .. ": trivial-smoke " .. group[i] .. " merged into " .. group[1])
            end
        end
    end

    if merged > 0 then
        remap_references(remap)
    end
    log(MOD .. ": " .. #names .. " trivial-smoke prototypes made, " .. merged .. " merged, " .. (#names - merged) .. " left")
end

return smoke_dedup
