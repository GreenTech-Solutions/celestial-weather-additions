-- Run from the mod folder: lua tests/lua/test_real_wind.lua
package.path = "./?.lua;" .. package.path

---@param condition any
---@param message string
local function check(condition, message)
    if not condition then error(message, 2) end
end

local cases = {
    { planet = "igrys", mod = "Igrys", effect = "enable-sparkles", amount = "cwn-igrys-sparkles-amount", surface = "igrys" },
    { planet = "panglia", mod = "panglia_planet", effect = "enable-sparks", amount = "cwn-panglia-sparks-amount", surface = "panglia" },
    { planet = "khemia", mod = "alchemy-khemia", effect = "enable-sparkles", amount = "cwn-khemia-sparkles-amount", surface = "alchemy-planet" },
    { planet = "cubium", mod = "cubium", effect = "enable-sparks", amount = "cwn-cubium-sparks-amount", surface = "cubium" },
    { planet = "muria", mod = "Muria", effect = "enable-spores", amount = "cwn-muria-spores-amount", surface = "muria" },
}

---@param startup table<string, any>
---@param installed string
---@param with_registry boolean?
---@param initial table<string, table>?
---@return table?
local function run(startup, installed, with_registry, initial)
    local registry
    if with_registry ~= false then registry = { data = initial or {} } end
    rawset(_G, "data", { raw = { ["mod-data"] = registry and { ["real-wind-planets"] = registry } or {} } })
    rawset(_G, "settings", { startup = startup })
    rawset(_G, "mods", { [installed] = true })
    package.loaded["compat.real-wind"] = nil
    require("compat.real-wind")
    return registry
end

---@param case table
---@param value number
---@return table<string, table>
local function active_startup(case, value)
    return {
        ["shibadisaster-cwa-enable-" .. case.planet .. "-changes"] = { value = true },
        ["shibadisaster-cwa-" .. case.planet .. "-" .. case.effect] = { value = true },
        [case.amount] = { value = value },
    }
end

for _, case in ipairs(cases) do
    local enabled = run(active_startup(case, 1), case.mod)
    check(enabled.data[case.surface] ~= nil, case.planet .. " was not registered at amount 1")

    local disabled = run(active_startup(case, 0), case.mod)
    check(disabled.data[case.surface] == nil, case.planet .. " was registered at amount 0")

    local small = run(active_startup(case, 0.01), case.mod)
    check(small.data[case.surface] ~= nil, case.planet .. " was not registered at amount 0.01")
end

do
    local case = cases[4]
    local startup = active_startup(case, 0)
    startup["shibadisaster-cwa-cubium-enable-clouds"] = { value = true }
    local registry = run(startup, case.mod)
    check(registry.data.cubium ~= nil, "Cubium clouds did not keep its registration when sparks were off")
end

do
    local case = cases[4]
    local startup = active_startup(case, 1)
    startup["shibadisaster-cwa-enable-cubium-changes"].value = false
    local registry = run(startup, case.mod)
    check(registry.data.cubium == nil, "Cubium was registered with its master switch off")
end

do
    local case = cases[4]
    local startup = active_startup(case, 0)
    startup["cwn-weather-preset"] = { value = "vivid" }
    startup["cwn-cubium-preset"] = { value = "vivid" }
    local registry = run(startup, case.mod)
    check(registry.data.cubium ~= nil, "explicit Vivid did not register Cubium at player amount zero")
end

do
    local case = cases[4]
    local startup = active_startup(case, 0)
    startup["cwn-weather-preset"] = { value = "vivid" }
    startup["cwn-cubium-preset"] = { value = "auto" }
    local registry = run(startup, case.mod)
    check(registry.data.cubium == nil, "Auto did not remove Cubium when its custom amount was zero")
end

do
    local case = cases[4]
    local startup = active_startup(case, 1)
    startup["shibadisaster-cwa-cubium-enable-sparks"].value = false
    local registry = run(startup, case.mod)
    check(registry.data.cubium == nil, "Cubium was registered with its sparks switch off")
end

do
    local case = cases[4]
    local startup = active_startup(case, 1)
    startup[case.amount] = nil
    local registry = run(startup, case.mod)
    check(registry.data.cubium ~= nil, "Cubium was not registered when its optional amount setting was absent")
end

do
    local case = cases[4]
    local startup = active_startup(case, 1)
    local existing = { gust_speed_multiplier = 99, custom = true }
    local registry = run(startup, case.mod, true, { cubium = existing })
    check(registry.data.cubium == existing and existing.gust_speed_multiplier == 99 and existing.custom,
        "Real Wind overwrote another mod's Cubium entry")
end

do
    run({}, "cubium", false)
end

print("real wind: ok")
