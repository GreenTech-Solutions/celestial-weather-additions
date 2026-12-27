-- Run from the mod folder: lua tests/lua/test_presets.lua
package.path = "./?.lua;" .. package.path

---@param condition any
---@param message string
local function check(condition, message)
    if not condition then error(message, 2) end
end

local presets = require("common.presets")

---@param key string
---@return table
local function planet_by_key(key)
    for _, planet in ipairs(presets.planets) do
        if planet.key == key then return planet end
    end
    error("no planet " .. key)
end

---@param value any
---@return any
local function clone(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = item end
    return result
end

---@param global string?
---@return table<string, table>
local function startup(global)
    local result = { ["cwn-weather-preset"] = { value = global } }
    for _, planet in ipairs(presets.planets) do
        result[presets.setting_name(planet.key)] = { value = "auto" }
        for name, value in pairs(planet.defaults) do result[name] = { value = clone(value) } end
    end
    return result
end

---@param name string
---@param value any
---@return nil
local function set(name, value)
    settings.startup[name] = { value = value }
end

---@param actual any
---@param expected any
---@param message string
local function equal(actual, expected, message)
    if type(expected) == "table" then
        check(type(actual) == "table", message)
        local indices = { r = 1, g = 2, b = 3, a = 4 }
        for _, key in ipairs({ "r", "g", "b", "a" }) do
            local a = actual[key]
            local e = expected[key]
            if a == nil then a = actual[indices[key]] end
            if e == nil then e = expected[indices[key]] end
            if key == "a" then a, e = a or 1, e or 1 end
            check(a ~= nil and e ~= nil and math.abs(a - e) <= 1e-9, message)
        end
    elseif type(expected) == "number" then
        check(type(actual) == "number" and math.abs(actual - expected) <= 1e-9, message)
    else
        check(actual == expected, message)
    end
end

check(presets.setting_name("nauvis") == "cwn-nauvis-preset", "setting_name returned the wrong name")

for _, level in ipairs({ "subtle", "normal", "vivid" }) do
    settings = { startup = startup(level) }
    for _, planet in ipairs(presets.planets) do
        for name, default in pairs(planet.defaults) do
            local expected = default
            if planet[level] and planet[level][name] ~= nil then expected = planet[level][name] end
            equal(presets.value(name), expected, planet.key .. " did not apply global " .. level .. " to " .. name)
        end
    end
end

do
    settings = { startup = startup("vivid") }
    local muria = planet_by_key("muria")
    set(presets.setting_name(muria.key), "custom")
    set("cwn-muria-spores-amount", 7)
    equal(presets.value("cwn-muria-spores-amount"), 7, "Custom did not return the player's amount")
    equal(presets.value("cwn-muria-spores-size"), 1, "Custom used the global preset for an unchanged value")
end

do
    settings = { startup = startup("vivid") }
    set(presets.setting_name("muria"), "auto")
    set("cwn-muria-spores-amount", 4)
    equal(presets.value("cwn-muria-spores-amount"), 4, "Auto did not keep the changed amount")
    equal(presets.value("cwn-muria-spores-size"), 1, "Auto did not use custom values for the whole planet")
    equal(presets.value("cwn-cubium-sparks-amount"), 5, "a Muria edit changed the neighboring planet preset")
end

do
    settings = { startup = startup("vivid") }
    set("cwn-rubia-particle-amount", 0)
    equal(presets.value("cwn-rubia-particle-amount"), 0, "Auto did not preserve an amount of zero")
    set("shibadisaster-cwa-rubia-particle-speed", 1.00005)
    equal(presets.value("shibadisaster-cwa-rubia-particle-speed"), 1.00005,
        "Auto did not preserve a small but meaningful speed change")
end

do
    settings = { startup = startup("subtle") }
    set(presets.setting_name("muria"), "vivid")
    set("cwn-muria-spores-amount", 0)
    equal(presets.value("cwn-muria-spores-amount"), 12, "explicit Vivid used the player's amount")
    set(presets.setting_name("muria"), "subtle")
    equal(presets.value("cwn-muria-spores-amount"), 1, "explicit Subtle used the player's amount")
end

do
    settings = { startup = startup("vivid") }
    local cubium_default = 47 / 255
    set("shibadisaster-cwa-cubium-sparks-color", { r = 0.18431372940540314, g = 63 / 255, b = 119 / 255 })
    equal(presets.value("cwn-cubium-sparks-amount"), 5, "float color noise incorrectly switched Auto to Custom")
    set("shibadisaster-cwa-cubium-sparks-color", { r = cubium_default + 0.01, g = 63 / 255, b = 119 / 255 })
    equal(presets.value("cwn-cubium-sparks-amount"), 1, "a visible color change did not switch Auto to Custom")
    equal(presets.value("shibadisaster-cwa-cubium-sparks-color"),
        { r = cubium_default + 0.01, g = 63 / 255, b = 119 / 255 }, "Custom changed a color without alpha")
end

do
    settings = { startup = startup("vivid") }
    set("shibadisaster-cwa-cubium-sparks-color", { 47 / 255, 63 / 255, 119 / 255 })
    equal(presets.value("cwn-cubium-sparks-amount"), 5, "an indexed color with no alpha incorrectly switched Auto to Custom")
end

do
    local planet = planet_by_key("nauvis")
    local name = "cwn-nauvis-rain-amount"
    local saved = planet.defaults[name]
    planet.defaults[name] = 0
    settings = { startup = startup("vivid") }
    set(name, 1e-9)
    equal(presets.value(name), 30, "a numeric change at the tolerance boundary switched Auto to Custom")
    planet.defaults[name] = saved
end

do
    local planet = planet_by_key("cubium")
    local name = "shibadisaster-cwa-cubium-sparks-color"
    local saved = planet.defaults[name]
    planet.defaults[name] = { r = 0, g = 0.25, b = 0.5, a = 1 }
    settings = { startup = startup("vivid") }
    set(name, { r = 1e-4, g = 0.25, b = 0.5, a = 1 })
    equal(presets.value(name), { r = 0.59, g = 0.78, b = 1, a = 1 },
        "a color change at the tolerance boundary switched Auto to Custom")
    planet.defaults[name] = saved
end

do
    settings = { startup = startup("vivid") }
    set("cwn-muria-spores-amount", "changed type")
    equal(presets.value("cwn-muria-spores-amount"), "changed type", "a changed value type did not switch Auto to Custom")
    set("shibadisaster-cwa-cubium-sparks-color", "changed type")
    equal(presets.value("shibadisaster-cwa-cubium-sparks-color"), "changed type",
        "a changed color type did not switch Auto to Custom")
end

do
    settings = { startup = startup("vivid") }
    set("shibadisaster-cwa-cubium-sparks-color", { r = 47 / 255, g = 63 / 255 })
    local value = presets.value("shibadisaster-cwa-cubium-sparks-color")
    check(type(value) == "table" and value.b == nil, "a missing color channel did not switch Auto to Custom")
end

do
    settings = { startup = startup(nil) }
    settings.startup["cwn-weather-preset"] = nil
    equal(presets.value("cwn-cubium-sparks-amount"), 2, "missing global preset did not default to Normal")
    settings.startup[presets.setting_name("cubium")] = nil
    equal(presets.value("cwn-cubium-sparks-amount"), 2, "missing planet preset did not default to Auto")
    settings.startup["unlisted-setting"] = { value = 9 }
    equal(presets.value("unlisted-setting"), 9, "an unlisted setting was changed")
    equal(presets.value("missing-setting"), nil, "an absent setting did not return nil")
end

do
    settings = { startup = startup("normal") }
    local original = presets.value("shibadisaster-cwa-cubium-sparks-color")
    original.r = 0
    equal(presets.value("shibadisaster-cwa-cubium-sparks-color"), { r = 0.59, g = 0.78, b = 1, a = 1 },
        "changing the returned color changed the next answer")
end

do
    settings = { startup = startup("vivid") }
    set(presets.setting_name("cubium"), "custom")
    set("shibadisaster-cwa-cubium-sparks-color", { 0.1, 0.2, 0.3 })
    equal(presets.value("shibadisaster-cwa-cubium-sparks-color"),
        { r = 0.1, g = 0.2, b = 0.3, a = 1 }, "Custom did not copy an indexed color correctly")
    set("shibadisaster-cwa-cubium-sparks-color", { 0.1, 0.2, 0.3, 0.4 })
    equal(presets.value("shibadisaster-cwa-cubium-sparks-color"),
        { r = 0.1, g = 0.2, b = 0.3, a = 0.4 }, "Custom did not copy an indexed alpha channel")
end

---@param installed table<string, boolean>
---@return table<string, table<string, table>>
local function load_settings(installed)
    local raw = {}
    rawset(_G, "data", { raw = raw, extend = function(_, definitions)
        for _, definition in ipairs(definitions) do
            raw[definition.type] = raw[definition.type] or {}
            raw[definition.type][definition.name] = definition
        end
    end })
    rawset(_G, "mods", installed)
    package.preload["__celestial-weather-additions-updated__.celestial-weather.settings"] = function()
        dofile("celestial-weather/settings.lua")
        return true
    end
    package.loaded["__celestial-weather-additions-updated__.celestial-weather.settings"] = nil
    dofile("settings.lua")
    return raw
end

local all_mods = {}
for _, planet in ipairs(presets.planets) do
    if planet.mod then all_mods[planet.mod] = true end
end
local definitions = load_settings(all_mods)
---@class PresetTestSetting
---@field default_value any
---@field allowed_values any[]?
---@field type string
---@field minimum_value number?
---@field maximum_value number?
---@field hidden boolean?
---@field value any
---@type table<string, PresetTestSetting>
local settings_by_name = {}
for _, category in pairs(definitions) do
    for name, definition in pairs(category) do settings_by_name[name] = definition end
end

local global_definition = settings_by_name["cwn-weather-preset"]
check(global_definition ~= nil and global_definition.default_value == "normal", "global preset default differs")
for index, value in ipairs({ "subtle", "normal", "vivid" }) do
    check(global_definition.allowed_values[index] == value, "global preset values differ")
end

for _, planet in ipairs(presets.planets) do
    local preset_definition = settings_by_name[presets.setting_name(planet.key)]
    check(preset_definition ~= nil and preset_definition.default_value == "auto", "planet preset default differs for " .. planet.key)
    for index, value in ipairs({ "auto", "subtle", "normal", "vivid", "custom" }) do
        check(preset_definition.allowed_values[index] == value, "planet preset values differ for " .. planet.key)
    end
    for name, default in pairs(planet.defaults) do
        local definition = settings_by_name[name]
        check(definition ~= nil, "settings.lua does not declare " .. name)
        equal(definition.default_value, default, "settings.lua default differs for " .. name)
        for _, level in ipairs({ "subtle", "normal", "vivid" }) do
            local value = planet[level] and planet[level][name]
            if value ~= nil and type(value) == "number" then
                check(value >= (definition.minimum_value or value) and value <= (definition.maximum_value or value),
                    level .. " is outside the setting bounds for " .. name)
                if definition.type == "int-setting" then
                    check(value % 1 == 0, level .. " is not an integer for " .. name)
                end
            end
        end
    end
    for name in pairs(planet.subtle or {}) do check(planet.defaults[name] ~= nil, "subtle contains unknown key " .. name) end
    for name in pairs(planet.normal) do check(planet.defaults[name] ~= nil, "normal contains unknown key " .. name) end
    for name in pairs(planet.vivid) do check(planet.defaults[name] ~= nil, "vivid contains unknown key " .. name) end
end

for _, category in pairs(definitions) do
    for name, definition in pairs(category) do
        if definition.type == "int-setting" or definition.type == "double-setting" or definition.type == "color-setting" then
            for _, planet in ipairs(presets.planets) do
                if name:find(planet.key, 1, true) and name ~= "cwn-nauvis-rain-volume" then
                    check(planet.defaults[name] ~= nil, "planet setting is missing from defaults: " .. name)
                end
            end
        end
    end
end

local base_only = load_settings({})
for _, planet in ipairs(presets.planets) do
    local listed = base_only["string-setting"] and base_only["string-setting"][presets.setting_name(planet.key)] ~= nil
    local expected = planet.mod == nil
    check(listed == expected, "planet list availability differs for " .. planet.key)
end
local hidden_nauvis = load_settings({ ["real-rain"] = true })
check(hidden_nauvis["string-setting"][presets.setting_name("nauvis")].hidden == true,
    "Real Rain did not hide the Nauvis preset")

---@param text string
---@return table<string, table<string, string>>
local function parse_locale(text)
    local sections = {}
    local section = nil
    for line in text:gmatch("[^\r\n]+") do
        local header = line:match("^%[([^%]]+)%]$")
        if header then
            section = header
            sections[section] = sections[section] or {}
        elseif section then
            local key, value = line:match("^([^=]+)=(.*)$")
            if key then sections[section][key] = value end
        end
    end
    return sections
end

local planet_names_in_main = { nauvis = true, paracelsin = true, rubia = true, muria = true, cubium = true,
    rabbasca = true, panglia = true, igrys = true, khemia = true, pelagos = true, cerys = true,
    ["maraxsis-trench"] = true }
local indented_planets = { paracelsin = true, rubia = true, muria = true, cubium = true, rabbasca = true,
    panglia = true, igrys = true, khemia = true, pelagos = true, cerys = true, ["maraxsis-trench"] = true }
local prefixed_new_settings = { ["cwn-rubia-clouds-amount"] = true, ["cwn-paracelsin-ash-color"] = true, ["cwn-panglia-sparks-size"] = true,
    ["cwn-pelagos-water-ripples-speed"] = true, ["cwn-maraxsis-trench-size"] = true }

for _, lang in ipairs({ "en", "ru" }) do
    local main_text = assert(io.open("locale/" .. lang .. "/locale.cfg", "r")):read("*a")
    local inherited_text = assert(io.open("locale/" .. lang .. "/celestial-weather.cfg", "r")):read("*a")
    local main = parse_locale(main_text)
    local inherited = parse_locale(inherited_text)
    local setting_names = main["mod-setting-name"] or {}
    local setting_values = main["string-mod-setting"] or {}
    local descriptions = main["cwn-preset"] or {}
    check(setting_names["cwn-weather-preset"], lang .. " locale is missing the global preset name")
    check(setting_values["cwn-weather-preset-subtle"] and setting_values["cwn-weather-preset-normal"]
        and setting_values["cwn-weather-preset-vivid"], lang .. " locale is missing global preset values")
    check(not setting_values["cwn-weather-preset-auto"] and not setting_values["cwn-weather-preset-custom"],
        lang .. " locale has invalid global preset values")
    check(descriptions["planet-description"], lang .. " locale is missing the planet description")

    for _, planet in ipairs(presets.planets) do
        local source = planet_names_in_main[planet.key] and setting_names or inherited["mod-setting-name"] or {}
        local name = presets.setting_name(planet.key)
        check(source[name], lang .. " locale is missing setting name " .. name)
        local allowed_values = assert(settings_by_name[name].allowed_values)
        for _, value in ipairs(allowed_values) do
            check(setting_values[name .. "-" .. value], lang .. " locale is missing " .. name .. "-" .. value)
        end
        for value in pairs(setting_values) do
            if value:sub(1, #name + 1) == name .. "-" then
                local suffix = value:sub(#name + 2)
                local declared = false
                for _, allowed in ipairs(allowed_values) do
                    if suffix == allowed then declared = true end
                end
                check(declared, lang .. " locale has undeclared value " .. value)
            end
        end
        local should_have_prefix = indented_planets[planet.key] == true
        local line = source[name]
        local has_prefix = line and line:find("[virtual-signal=shape-corner-4]", 1, true) ~= nil
        check(has_prefix == should_have_prefix, lang .. " locale preset indentation differs for " .. planet.key)
    end

    for name in pairs(prefixed_new_settings) do
        check(setting_names[name], lang .. " locale is missing setting name " .. name)
        local line = setting_names[name]
        check(line and line:find("[virtual-signal=shape-corner-4]", 1, true),
            lang .. " locale is missing the signal prefix for " .. name)
        if lang == "ru" then
            check(line:find("[virtual-signal=shape-corner-4] ", 1, true),
                "Russian locale is missing the space after the signal prefix for " .. name)
        elseif name == "cwn-maraxsis-trench-size" then
            check(line:sub(1, 1) == "[", "English trench size has extra whitespace before its signal prefix")
        end
    end
end

print("presets: ok")
