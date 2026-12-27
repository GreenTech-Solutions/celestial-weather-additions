-- Real Wind (1.0.13 and later) blows gusts on the surfaces in its "real-wind-planets" registry; only Nauvis is there by
-- default. The planets this mod gives weather to join it, so their dust, snow, rain and clouds move with the gusts.
--
-- Left out: Nauvis (Real Wind has it already), Rubia, Muluna and Cerys (their mods set the surface wind themselves),
-- Maraxsis (under water) and Rabbasca (almost no atmosphere).

local presets = require("common.presets")
--
-- Multipliers scale Real Wind's base and gust speed: above 1 where the weather is a storm, below 1 where it is calm.
-- Leaves and swaying trees only on Lignumis: elsewhere the trees are dead lichen or there are none.

local registry = data.raw["mod-data"] and data.raw["mod-data"]["real-wind-planets"]
if not registry then return end

local option = settings.startup["cwn-real-wind-planets"]
if option and not option.value then return end

-- planet settings exist only while their planet mod is installed
local function on(name)
    local setting = settings.startup[name]
    return setting ~= nil and setting.value == true
end

local function any(names)
    for _, name in pairs(names) do
        if on(name) then return true end
    end
    return false
end

-- a planet with the "Enable <planet> changes" switch and its separate effects; an effect whose amount setting is 0 counts as off
---@param planet string
---@param effects table
---@param amounts table?
local function additions(planet, effects, amounts)
    if not on("shibadisaster-cwa-enable-" .. planet .. "-changes") then return false end
    local any_enabled = false
    for _, effect in pairs(effects) do
        local name = "shibadisaster-cwa-" .. planet .. "-" .. effect
        if on(name) then
            local amount_name = amounts and amounts[effect]
            local amount = amount_name and presets.value(amount_name)
            if not amount or amount > 0 then any_enabled = true end
        end
    end
    return any_enabled
end

local no_trees = { enable_leaves = false, enable_tree_sway = false }

local planets = {
    -- sand storms
    { surface = "fulgora", base = 1.5, gust = 1.6, weather = on("enable-fulgora-weather") },
    { mod = "Moshine", surface = "moshine", base = 1.5, gust = 1.6,
        weather = any({ "enable-moshine-weather-sand", "enable-moshine-weather-fire" }) },
    { mod = "corrundum", surface = "corrundum", base = 1.4, gust = 1.5,
        weather = any({ "enable-corrundum-weather-sand", "enable-corrundum-weather-rain" }) },
    -- ash and dust
    { surface = "vulcanus", base = 1.2, gust = 1.3,
        weather = any({ "enable-vulcanus-weather-ash", "enable-vulcanus-weather-rain", "enable-vulcanus-weather-fire" }) },
    { mod = "Igrys", surface = "igrys", base = 1.2, gust = 1.4,
        weather = additions("igrys", { "enable-fog", "enable-clouds", "enable-sparkles", "enable-dust" },
            { ["enable-sparkles"] = "cwn-igrys-sparkles-amount" }) },
    { mod = "panglia_planet", surface = "panglia", base = 1.2, gust = 1.4,
        weather = additions("panglia", { "enable-clouds", "enable-sparks", "enable-dust", "enable-antilinear-fog" },
            { ["enable-sparks"] = "cwn-panglia-sparks-amount" }) },
    { mod = "alchemy-khemia", surface = "alchemy-planet", base = 1.0, gust = 1.2,
        weather = additions("khemia", { "enable-clouds", "enable-sparkles", "enable-fog", "enable-dust" },
            { ["enable-sparkles"] = "cwn-khemia-sparkles-amount" }) },
    { mod = "cubium", surface = "cubium", base = 1.0, gust = 1.2,
        weather = additions("cubium", { "enable-clouds", "enable-sparks" },
            { ["enable-sparks"] = "cwn-cubium-sparks-amount" }) },
    -- snow: a blizzard on Frozeta, calm snowfall elsewhere
    { mod = "secretas", surface = "frozeta", base = 2.0, gust = 2.0, weather = on("enable-frozeta-weather") },
    { surface = "aquilo", base = 1.2, gust = 1.3, weather = on("enable-aquilo-weather") },
    { mod = "dea-dia-system", surface = "lemures", base = 1.0, gust = 1.0, weather = on("enable-lemures-weather") },
    { mod = "metal-and-stars", surface = "nix", base = 0.8, gust = 0.9, weather = on("enable-nix-weather") },
    { mod = "Paracelsin", surface = "paracelsin", base = 0.8, gust = 1.0,
        weather = on("enable-paracelsin-weather") or additions("paracelsin", { "ash-snow" }) },
    -- rain and clouds
    { mod = "lignumis", surface = "lignumis", base = 1.0, gust = 1.2, trees = true, weather = on("enable-lignumis-weather") },
    { mod = "pelagos", surface = "pelagos", base = 1.1, gust = 1.4, weather = additions("pelagos", { "enable-clouds" }) },
    { mod = "Muria", surface = "muria", base = 1.0, gust = 1.2,
        weather = additions("muria", { "enable-original-rain", "enable-clouds", "enable-fog", "enable-spores", "enable-dust" },
            { ["enable-spores"] = "cwn-muria-spores-amount" }) },
    { mod = "skewer_planet_vesta", surface = "vesta", base = 1.0, gust = 1.2,
        weather = additions("vesta", { "enable-fog", "enable-clouds", "enable-thick-clouds" }) },
    { mod = "carna", surface = "carna", base = 1.0, gust = 1.0, weather = additions("carna", { "enable-plasma-fog", "enable-sparks" }) },
}

for _, planet in pairs(planets) do
    -- another mod's entry for the surface wins
    if planet.weather and (not planet.mod or mods[planet.mod]) and registry.data[planet.surface] == nil then
        local entry = {
            base_speed_multiplier = planet.base,
            gust_speed_multiplier = planet.gust,
        }
        if not planet.trees then
            for key, value in pairs(no_trees) do entry[key] = value end
        end
        registry.data[planet.surface] = entry
    end
end
