local M = {}

---@type table[]
M.planets = {
    { key = "nauvis", mod = nil, order = "0a", defaults = {
        ["cwn-nauvis-rain-amount"] = 5,
    }, normal = { ["cwn-nauvis-rain-amount"] = 15 }, vivid = { ["cwn-nauvis-rain-amount"] = 30 } },
    { key = "vulcanus", mod = nil, order = "j", defaults = {
        ["vulcanus-ash-particle-amount"] = 2, ["vulcanus-ash-particle-speed"] = 0.2,
        ["vulcanus-rain-particle-amount"] = 2, ["vulcanus-rain-particle-speed"] = 2.5,
        ["vulcanus-fire-particle-amount"] = 2, ["vulcanus-fire-particle-speed"] = 0.04,
        ["vulcanus-fog-speed"] = 1,
    }, normal = {
        ["vulcanus-ash-particle-amount"] = 4, ["vulcanus-rain-particle-amount"] = 6,
        ["vulcanus-rain-particle-speed"] = 1.5, ["vulcanus-fire-particle-amount"] = 5,
    }, vivid = {
        ["vulcanus-ash-particle-amount"] = 12, ["vulcanus-rain-particle-amount"] = 20,
        ["vulcanus-rain-particle-speed"] = 1, ["vulcanus-fire-particle-amount"] = 15,
    } },
    { key = "corrundum", mod = "corrundum", order = "b9", defaults = {
        ["corrundum-sand-particle-amount"] = 8, ["corrundum-sand-particle-speed"] = 1.2,
        ["corrundum-sand-color"] = { r = 0.494, g = 0.380, b = 0.290 },
        ["corrundum-rain-particle-amount"] = 8, ["corrundum-rain-particle-speed"] = 2,
        ["corrundum-fog-speed"] = 1,
    }, normal = {
        ["corrundum-sand-particle-amount"] = 16, ["corrundum-sand-color"] = { r = 0.85, g = 0.68, b = 0.5 },
        ["corrundum-rain-particle-amount"] = 16, ["corrundum-rain-particle-speed"] = 1.5,
    }, vivid = {
        ["corrundum-sand-particle-amount"] = 40, ["corrundum-sand-color"] = { r = 0.85, g = 0.68, b = 0.5 },
        ["corrundum-rain-particle-amount"] = 30, ["corrundum-rain-particle-speed"] = 1,
    } },
    { key = "muluna", mod = "planet-muluna", order = "h", defaults = {
        ["muluna-particle-amount"] = 2, ["muluna-particle-speed"] = 0.2,
    }, normal = { ["muluna-particle-amount"] = 10 }, vivid = { ["muluna-particle-amount"] = 48 } },
    { key = "lignumis", mod = "lignumis", order = "i", defaults = {
        ["lignumis-particle-amount"] = 10, ["lignumis-particle-speed"] = 2.5, ["lignumis-fog-speed"] = 1,
    }, normal = { ["lignumis-particle-amount"] = 18, ["lignumis-particle-speed"] = 1.5 },
    vivid = { ["lignumis-particle-amount"] = 30, ["lignumis-particle-speed"] = 1 } },
    { key = "paracelsin", mod = "Paracelsin", order = "d0a", defaults = {
        ["paracelsin-particle-amount"] = 40, ["paracelsin-particle-speed"] = 0.7, ["paracelsin-fog-speed"] = 1,
        ["cwn-paracelsin-ash-color"] = { r = 0.188, g = 0.188, b = 0.188, a = 1 },
    }, normal = { ["paracelsin-particle-amount"] = 80, ["cwn-paracelsin-ash-color"] = { r = 0.8, g = 0.8, b = 0.8, a = 1 } },
    vivid = { ["paracelsin-particle-amount"] = 120, ["cwn-paracelsin-ash-color"] = { r = 1, g = 1, b = 1, a = 1 } } },
    { key = "rubia", mod = "rubia", order = "a0a", defaults = {
        ["cwn-rubia-particle-amount"] = 1, ["cwn-rubia-clouds-amount"] = 1,
        ["shibadisaster-cwa-rubia-particle-speed"] = 1,
    }, subtle = { ["cwn-rubia-particle-amount"] = 0.5, ["cwn-rubia-clouds-amount"] = 0.25,
        ["shibadisaster-cwa-rubia-particle-speed"] = 0.025 },
    normal = { ["cwn-rubia-particle-amount"] = 1.5, ["cwn-rubia-clouds-amount"] = 0.25,
        ["shibadisaster-cwa-rubia-particle-speed"] = 0.025 },
    vivid = { ["cwn-rubia-particle-amount"] = 4, ["cwn-rubia-clouds-amount"] = 0.25,
        ["shibadisaster-cwa-rubia-particle-speed"] = 0.025 } },
    { key = "muria", mod = "Muria", order = "c0a", defaults = {
        ["cwn-muria-spores-amount"] = 1, ["cwn-muria-spores-size"] = 1,
        ["shibadisaster-cwa-muria-spore-color"] = { r = 0.83, g = 0.35, b = 0.52 },
        ["shibadisaster-cwa-muria-cloud-color"] = { r = 8 / 255, g = 13 / 255, b = 2 / 255, a = 38 / 255 },
        ["shibadisaster-cwa-muria-fog-color"] = { r = 63 / 255, g = 15.5 / 255, b = 45.5 / 255, a = 0.5 },
        ["cwn-muria-fog-speed"] = 1,
    }, normal = { ["cwn-muria-spores-amount"] = 4, ["cwn-muria-spores-size"] = 1.5,
        ["shibadisaster-cwa-muria-spore-color"] = { r = 1, g = 0.8, b = 0.95 } },
    vivid = { ["cwn-muria-spores-amount"] = 12, ["cwn-muria-spores-size"] = 2,
        ["shibadisaster-cwa-muria-spore-color"] = { r = 1, g = 0.8, b = 0.95 } } },
    { key = "cubium", mod = "cubium", order = "e0a", defaults = {
        ["cwn-cubium-sparks-amount"] = 1, ["cwn-cubium-sparks-size"] = 1,
        ["shibadisaster-cwa-cubium-sparks-color"] = { r = 47 / 255, g = 63 / 255, b = 119 / 255, a = 1 },
    }, normal = { ["cwn-cubium-sparks-amount"] = 2, ["cwn-cubium-sparks-size"] = 1.25,
        ["shibadisaster-cwa-cubium-sparks-color"] = { r = 0.59, g = 0.78, b = 1, a = 1 } },
    vivid = { ["cwn-cubium-sparks-amount"] = 5, ["cwn-cubium-sparks-size"] = 1.5,
        ["shibadisaster-cwa-cubium-sparks-color"] = { r = 0.59, g = 0.78, b = 1, a = 1 } } },
    { key = "rabbasca", mod = "planet-rabbasca", order = "f0a", defaults = {
        ["cwn-rabbasca-sparks-amount"] = 1, ["cwn-rabbasca-sparks-size"] = 1,
        ["shibadisaster-cwa-rabbasca-sparks-color"] = { r = 1, g = 0.5, b = 1 }, ["cwn-rabbasca-fog-speed"] = 1,
    }, normal = { ["cwn-rabbasca-sparks-amount"] = 3, ["cwn-rabbasca-sparks-size"] = 1.5,
        ["shibadisaster-cwa-rabbasca-sparks-color"] = { r = 1, g = 0.9, b = 1 }, ["cwn-rabbasca-fog-speed"] = 2 },
    vivid = { ["cwn-rabbasca-sparks-amount"] = 8, ["cwn-rabbasca-sparks-size"] = 2,
        ["shibadisaster-cwa-rabbasca-sparks-color"] = { r = 1, g = 0.9, b = 1 }, ["cwn-rabbasca-fog-speed"] = 5 } },
    { key = "panglia", mod = "panglia_planet", order = "g0a", defaults = {
        ["cwn-panglia-sparks-amount"] = 1, ["cwn-panglia-sparks-size"] = 1,
        ["shibadisaster-cwa-panglia-antilinear-fog-color"] = { r = 191 / 255, g = 191 / 255, b = 1 },
        ["shibadisaster-cwa-panglia-antilinear-fog-speed-multiplier"] = 1,
    }, normal = { ["cwn-panglia-sparks-amount"] = 5, ["cwn-panglia-sparks-size"] = 1.5,
        ["shibadisaster-cwa-panglia-antilinear-fog-color"] = { r = 1, g = 1, b = 1 },
        ["shibadisaster-cwa-panglia-antilinear-fog-speed-multiplier"] = 2 },
    vivid = { ["cwn-panglia-sparks-amount"] = 15, ["cwn-panglia-sparks-size"] = 2,
        ["shibadisaster-cwa-panglia-antilinear-fog-color"] = { r = 1, g = 1, b = 1 },
        ["shibadisaster-cwa-panglia-antilinear-fog-speed-multiplier"] = 3 } },
    { key = "igrys", mod = "Igrys", order = "h0a", defaults = {
        ["cwn-igrys-sparkles-amount"] = 1, ["cwn-igrys-sparkles-size"] = 1,
        ["shibadisaster-cwa-igrys-sparkles-color"] = { r = 1, g = 0.75, b = 0.5 },
        ["shibadisaster-cwa-igrys-fog-color"] = { r = 1, g = 1, b = 1 },
    }, normal = { ["cwn-igrys-sparkles-amount"] = 2, ["cwn-igrys-sparkles-size"] = 1.25,
        ["shibadisaster-cwa-igrys-sparkles-color"] = { r = 1, g = 0.95, b = 0.8 } },
    vivid = { ["cwn-igrys-sparkles-amount"] = 5, ["cwn-igrys-sparkles-size"] = 1.5,
        ["shibadisaster-cwa-igrys-sparkles-color"] = { r = 1, g = 0.95, b = 0.8 } } },
    { key = "khemia", mod = "alchemy-khemia", order = "i0a", defaults = {
        ["cwn-khemia-sparkles-amount"] = 1, ["cwn-khemia-sparkles-size"] = 1,
        ["shibadisaster-cwa-khemia-sparkles-color"] = { r = 1, g = 0.25, b = 0.5 },
        ["shibadisaster-cwa-khemia-fog-color"] = { r = 1, g = 191 / 255, b = 221 / 255 },
    }, normal = { ["cwn-khemia-sparkles-amount"] = 2, ["cwn-khemia-sparkles-size"] = 1.25,
        ["shibadisaster-cwa-khemia-sparkles-color"] = { r = 1, g = 0.9, b = 1 } },
    vivid = { ["cwn-khemia-sparkles-amount"] = 5, ["cwn-khemia-sparkles-size"] = 1.5,
        ["shibadisaster-cwa-khemia-sparkles-color"] = { r = 1, g = 0.9, b = 1 } } },
    { key = "pelagos", mod = "pelagos", order = "j0a", defaults = {
        ["shibadisaster-cwa-pelagos-larger-water-ripples"] = false,
        ["cwn-pelagos-water-ripples-color"] = { r = 224 / 255, g = 224 / 255, b = 1, a = 1 },
        ["cwn-pelagos-water-ripples-speed"] = 1,
    }, normal = { ["shibadisaster-cwa-pelagos-larger-water-ripples"] = true,
        ["cwn-pelagos-water-ripples-color"] = { r = 1, g = 1, b = 1, a = 1 },
        ["cwn-pelagos-water-ripples-speed"] = 10 },
    vivid = { ["shibadisaster-cwa-pelagos-larger-water-ripples"] = true,
        ["cwn-pelagos-water-ripples-color"] = { r = 1, g = 1, b = 1, a = 1 },
        ["cwn-pelagos-water-ripples-speed"] = 25 } },
    { key = "cerys", mod = "Cerys-Moon-of-Fulgora", order = "l0a", defaults = {
        ["cwn-cerys-aurora-color"] = { r = 0.35, g = 0.3, b = 0.95, a = 0.45 },
        ["cwn-cerys-plasma-arcs-color"] = { r = 0.55, g = 0.75, b = 1, a = 0.8 },
        ["cwn-cerys-sparks-color"] = { r = 0.7, g = 0.9, b = 1, a = 1 },
    }, normal = { ["cwn-cerys-aurora-color"] = { r = 0.35, g = 0.3, b = 0.95, a = 0.65 },
        ["cwn-cerys-plasma-arcs-color"] = { r = 0.55, g = 0.75, b = 1, a = 0.9 } },
    vivid = { ["cwn-cerys-aurora-color"] = { r = 0.35, g = 0.3, b = 0.95, a = 0.9 },
        ["cwn-cerys-plasma-arcs-color"] = { r = 0.55, g = 0.75, b = 1, a = 1 } } },
    { key = "maraxsis-trench", mod = "maraxsis", order = "m4a", defaults = {
        ["cwn-maraxsis-trench-amount"] = 1, ["cwn-maraxsis-trench-size"] = 1,
    }, normal = { ["cwn-maraxsis-trench-amount"] = 12, ["cwn-maraxsis-trench-size"] = 1.5 },
    vivid = { ["cwn-maraxsis-trench-amount"] = 20, ["cwn-maraxsis-trench-size"] = 2 } },
}

---@param color table
---@return table
local function copy_color(color)
    local alpha = color.a
    if alpha == nil then alpha = color[4] end
    if alpha == nil then alpha = 1 end
    return {
        r = color.r or color[1],
        g = color.g or color[2],
        b = color.b or color[3],
        a = alpha,
    }
end

---@param name string
---@return string
function M.setting_name(name)
    return "cwn-" .. name .. "-preset"
end

---@param actual any
---@param expected any
---@return boolean
local function matches(actual, expected)
    if type(expected) ~= "table" then
        if type(actual) ~= type(expected) then return false end
        if type(expected) == "number" then return math.abs(actual - expected) <= 1e-9 end
        return actual == expected
    end
    if type(actual) ~= "table" then return false end
    for index, key in ipairs({ "r", "g", "b", "a" }) do
        local expected_channel = expected[key]
        if expected_channel == nil then expected_channel = expected[index] end
        local actual_channel = actual[key]
        if actual_channel == nil then actual_channel = actual[index] end
        if index == 4 then
            if expected_channel == nil then expected_channel = 1 end
            if actual_channel == nil then actual_channel = 1 end
        end
        if expected_channel == nil or actual_channel == nil or math.abs(actual_channel - expected_channel) > 1e-4 then
            return false
        end
    end
    return true
end

---@param value any
---@return any
local function copy(value)
    if type(value) == "table" then return copy_color(value) end
    return value
end

---@param name string
---@return any
function M.value(name)
    local setting = settings.startup[name]
    if not setting then return nil end

    local planet
    for _, candidate in ipairs(M.planets) do
        if candidate.defaults[name] ~= nil then
            planet = candidate
            break
        end
    end
    if not planet then return setting.value end

    local preset_setting = settings.startup[M.setting_name(planet.key)]
    local preset = preset_setting and preset_setting.value or "auto"
    if preset == "auto" then
        local custom = false
        for setting_name, default in pairs(planet.defaults) do
            local current = settings.startup[setting_name]
            if current and not matches(current.value, default) then
                custom = true
                break
            end
        end
        if custom then
            preset = "custom"
        else
            local global = settings.startup["cwn-weather-preset"]
            preset = global and global.value or "normal"
        end
    end

    if preset == "custom" then return copy(setting.value) end
    -- a planet without its own Subtle values uses the defaults
    local values = planet[preset] or (preset == "subtle" and planet.defaults) or planet.normal
    local value = values[name]
    if value == nil then value = planet.defaults[name] end
    return copy(value)
end

return M
