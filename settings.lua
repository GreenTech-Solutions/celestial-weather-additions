-- Celestial Weather settings (merged base mod), names unchanged so existing values carry over
require("__celestial-weather-additions-updated__.celestial-weather.settings")
local presets = require("common.presets")

-- TODO: make settings disappear when relevant mod isn't loaded
if mods["rubia"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-rubia-changes",
            setting_type = "startup",
            default_value = true,
            order = "a0"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "shibadisaster-cwa-rubia-particle-speed",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0.01,
            maximum_value = 10.0,
            order = "a1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-rubia-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "a2"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-rubia-enable-additional-dust",
            setting_type = "startup",
            default_value = true,
            order = "a3"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-rubia-particle-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "a1a"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-rubia-clouds-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "a4"
        }
    })
end


if mods["skewer_planet_vesta"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-vesta-changes",
            setting_type = "startup",
            default_value = true,
            order = "b0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-vesta-enable-fog",
            setting_type = "startup",
            default_value = true,
            order = "b1"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-vesta-fog-color",
            setting_type = "startup",
            default_value = {242.0/255.0, 189.0/255.0, 219.0/255.0, 1.0},
            order = "b2"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-vesta-enable-thick-clouds",
            setting_type = "startup",
            default_value = true,
            order = "b3"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-vesta-thick-cloud-color",
            setting_type = "startup",
            default_value = {48.0/255.0, 48.0/255.0, 48.0/255.0, 255.0/255.0},
            order = "b4"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-vesta-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "b5"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-vesta-cloud-color",
            setting_type = "startup",
            default_value = {48.0/255.0, 48.0/255.0, 48.0/255.0, 255.0/255.0},
            order = "b6"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-vesta-reduce-cloud-cover",
            setting_type = "startup",
            default_value = false,
            order = "b7"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "shibadisaster-cwa-vesta-cloud-duration-multiplier",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0.1,
            maximum_value = 10.0,
            order = "b8"
        }
    })
end


if mods["Muria"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-muria-changes",
            setting_type = "startup",
            default_value = true,
            order = "c0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-muria-enable-original-rain",
            setting_type = "startup",
            default_value = false,
            order = "c1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-muria-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "c2"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-muria-cloud-color",
            setting_type = "startup",
            default_value = {8.0/255.0, 13.0/255.0, 2.0/255.0, 38.0/255.0},
            order = "c3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-muria-enable-fog",
            setting_type = "startup",
            default_value = true,
            order = "c4"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-muria-fog-color",
            setting_type = "startup",
            default_value = {126.0/255.0 * 0.5, 31.0/255.0 * 0.5, 91.0/255.0 * 0.5, 1.0 * 0.5},
            order = "c5"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-muria-fog-speed",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 10,
            order = "c5a"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-muria-enable-spores",
            setting_type = "startup",
            default_value = true,
            order = "c6"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-muria-spore-color",
            setting_type = "startup",
            default_value = {0.83, 0.35, 0.52},
            order = "c7"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-muria-enable-dust",
            setting_type = "startup",
            default_value = true,
            order = "c8"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-muria-spores-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "c7a"
        },
        {
            type = "double-setting",
            name = "cwn-muria-spores-size",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0.25,
            maximum_value = 4,
            order = "c7b"
        }
    })
end


if mods["Paracelsin"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-paracelsin-changes",
            setting_type = "startup",
            default_value = true,
            order = "d0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-paracelsin-ash-snow",
            setting_type = "startup",
            default_value = true,
            order = "d1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-paracelsin-always-dark",
            setting_type = "startup",
            default_value = true,
            order = "d2"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "cwn-paracelsin-ash-color",
            setting_type = "startup",
            default_value = {0.188, 0.188, 0.188, 1.0},
            order = "d3"
        }
    })
end


if mods["cubium"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-cubium-changes",
            setting_type = "startup",
            default_value = true,
            order = "e0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-cubium-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "e1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-cubium-enable-sparks",
            setting_type = "startup",
            default_value = true,
            order = "e2"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-cubium-sparks-color",
            setting_type = "startup",
            default_value = {47.0/255.0 * 1.0, 63.0/255.0 * 1.0, 119.0/255.0 * 1.0, 1.0 * 1.0},
            order = "e3"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-cubium-sparks-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "e3a"
        },
        {
            type = "double-setting",
            name = "cwn-cubium-sparks-size",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0.25,
            maximum_value = 4,
            order = "e3b"
        }
    })
end


if mods["planet-rabbasca"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-rabbasca-changes",
            setting_type = "startup",
            default_value = true,
            order = "f0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-rabbasca-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "f1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-rabbasca-enable-sparks",
            setting_type = "startup",
            default_value = true,
            order = "f2"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-rabbasca-sparks-color",
            setting_type = "startup",
            default_value = {1.0, 0.5, 1.0},
            order = "f3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-rabbasca-enable-fog",
            setting_type = "startup",
            default_value = true,
            order = "f4"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-rabbasca-enable-dust",
            setting_type = "startup",
            default_value = true,
            order = "f5"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-rabbasca-sparks-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "f3a"
        },
        {
            type = "double-setting",
            name = "cwn-rabbasca-sparks-size",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0.25,
            maximum_value = 4,
            order = "f3b"
        },
        {
            type = "double-setting",
            name = "cwn-rabbasca-fog-speed",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 10,
            order = "f4a"
        }
    })
end


if mods["panglia_planet"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-panglia-changes",
            setting_type = "startup",
            default_value = true,
            order = "g0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-panglia-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "g1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-panglia-enable-sparks",
            setting_type = "startup",
            default_value = true,
            order = "g2"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-panglia-enable-dust",
            setting_type = "startup",
            default_value = true,
            order = "g3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-panglia-enable-antilinear-fog",
            setting_type = "startup",
            default_value = true,
            order = "g4"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-panglia-antilinear-fog-color",
            setting_type = "startup",
            default_value = {191.0/255.0, 191.0/255.0, 255.0/255.0},
            order = "g5"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "shibadisaster-cwa-panglia-antilinear-fog-speed-multiplier",
            setting_type = "startup",
            default_value = 1.0,
            order = "g6"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-panglia-sparks-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "g2a"
        },
        {
            type = "double-setting",
            name = "cwn-panglia-sparks-size",
            setting_type = "startup",
            default_value = 1,
            minimum_value = 0.25,
            maximum_value = 4,
            order = "g2b"
        }
    })
end


if mods["Igrys"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-igrys-changes",
            setting_type = "startup",
            default_value = true,
            order = "h0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-igrys-enable-fog",
            setting_type = "startup",
            default_value = true,
            order = "h1"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-igrys-fog-color",
            setting_type = "startup",
            default_value = {1.0, 1.0, 1.0},
            order = "h2"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-igrys-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "h3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-igrys-enable-sparkles",
            setting_type = "startup",
            default_value = true,
            order = "h4"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-igrys-sparkles-color",
            setting_type = "startup",
            default_value = {1.0, 0.75, 0.5},
            order = "h5"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-igrys-enable-dust",
            setting_type = "startup",
            default_value = true,
            order = "h6"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-igrys-sparkles-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "h5a"
        },
        {
            type = "double-setting",
            name = "cwn-igrys-sparkles-size",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0.25,
            maximum_value = 4,
            order = "h5b"
        }
    })
end


if mods["alchemy-khemia"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-khemia-changes",
            setting_type = "startup",
            default_value = true,
            order = "i0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-khemia-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "i1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-khemia-enable-sparkles",
            setting_type = "startup",
            default_value = true,
            order = "i2"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-khemia-sparkles-color",
            setting_type = "startup",
            default_value = {1.0, 0.25, 0.5},
            order = "i3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-khemia-enable-fog",
            setting_type = "startup",
            default_value = true,
            order = "i4"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-khemia-fog-color",
            setting_type = "startup",
            default_value = {255.0/255.0, 191.0/255.0, 221.0/255.0},
            order = "i5"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-khemia-enable-dust",
            setting_type = "startup",
            default_value = true,
            order = "i6"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-khemia-sparkles-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "i3a"
        },
        {
            type = "double-setting",
            name = "cwn-khemia-sparkles-size",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0.25,
            maximum_value = 4,
            order = "i3b"
        }
    })
end


if mods["pelagos"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-pelagos-changes",
            setting_type = "startup",
            default_value = true,
            order = "j0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-pelagos-enable-tropical-recolor",
            setting_type = "startup",
            default_value = false,
            order = "j1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-pelagos-enable-clouds",
            setting_type = "startup",
            default_value = true,
            order = "j2"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-pelagos-enable-water-ripples",
            setting_type = "startup",
            default_value = true,
            order = "j3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-pelagos-larger-water-ripples",
            setting_type = "startup",
            default_value = false,
            order = "j4"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "cwn-pelagos-water-ripples-color",
            setting_type = "startup",
            default_value = {224.0/255.0, 224.0/255.0, 1.0, 1.0},
            order = "j4a"
        },
        {
            type = "double-setting",
            name = "cwn-pelagos-water-ripples-speed",
            setting_type = "startup",
            default_value = 1,
            minimum_value = 0,
            maximum_value = 50,
            order = "j4b"
        }
    })
end


if mods["carna"] then
    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-enable-carna-changes",
            setting_type = "startup",
            default_value = true,
            order = "k0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-carna-enable-plasma-fog",
            setting_type = "startup",
            default_value = true,
            order = "k1"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-carna-plasma-fog-color-1",
            setting_type = "startup",
            default_value = {0.0/255.0, 127.0/255.0, 63.0/255.0},
            order = "k2"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "shibadisaster-cwa-carna-plasma-fog-color-2",
            setting_type = "startup",
            default_value = {0.0/255.0, 117.0/255.0, 58.0/255.0},
            order = "k3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "shibadisaster-cwa-carna-enable-sparks",
            setting_type = "startup",
            default_value = true,
            order = "k4"
        }
    })
end

if mods["Cerys-Moon-of-Fulgora"] then
    data:extend({
        {
            type = "bool-setting",
            name = "cwn-enable-cerys-changes",
            setting_type = "startup",
            default_value = true,
            order = "l0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-cerys-plasma-arcs",
            setting_type = "startup",
            default_value = true,
            order = "l1"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "cwn-cerys-plasma-arcs-color",
            setting_type = "startup",
            default_value = {0.55, 0.75, 1.0, 0.8},
            order = "l2"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-cerys-aurora",
            setting_type = "startup",
            default_value = true,
            order = "l3"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "cwn-cerys-aurora-color",
            setting_type = "startup",
            default_value = {0.35, 0.3, 0.95, 0.45},
            order = "l4"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-cerys-sparks",
            setting_type = "startup",
            default_value = true,
            order = "l5"
        }
    })

    data:extend({
        {
            type = "color-setting",
            name = "cwn-cerys-sparks-color",
            setting_type = "startup",
            default_value = {0.7, 0.9, 1.0, 1.0},
            order = "l6"
        }
    })
end

if mods["maraxsis"] then
    data:extend({
        {
            type = "bool-setting",
            name = "cwn-enable-maraxsis-changes",
            setting_type = "startup",
            default_value = true,
            order = "m0"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-maraxsis-caustics",
            setting_type = "startup",
            default_value = true,
            order = "m1"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-maraxsis-marine-snow",
            setting_type = "startup",
            default_value = true,
            order = "m2"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-maraxsis-mist",
            setting_type = "startup",
            default_value = true,
            order = "m3"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-maraxsis-light-rays",
            setting_type = "startup",
            default_value = true,
            order = "m4"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-maraxsis-trench-marine-snow",
            setting_type = "startup",
            default_value = true,
            order = "m5"
        }
    })

    data:extend({
        {
            type = "bool-setting",
            name = "cwn-maraxsis-trench-motes",
            setting_type = "startup",
            default_value = true,
            order = "m6"
        }
    })

    data:extend({
        {
            type = "double-setting",
            name = "cwn-maraxsis-trench-amount",
            setting_type = "startup",
            default_value = 1.0,
            minimum_value = 0,
            maximum_value = 20,
            order = "m6a"
        },
        {
            type = "double-setting",
            name = "cwn-maraxsis-trench-size",
            setting_type = "startup",
            default_value = 1,
            minimum_value = 0.25,
            maximum_value = 4,
            order = "m6b"
        }
    })
end

-- Nauvis: off by default, the developers kept rain and lowland fog for Gleba
data:extend({
    {
        type = "bool-setting",
        name = "cwn-nauvis-rain",
        setting_type = "startup",
        default_value = false,
        order = "0a0"
    },
    {
        type = "int-setting",
        name = "cwn-nauvis-rain-amount",
        setting_type = "startup",
        default_value = 5,
        minimum_value = 1,
        maximum_value = 30,
        order = "0a1"
    },
    {
        type = "double-setting",
        name = "cwn-nauvis-rain-volume",
        setting_type = "startup",
        default_value = 0.15,
        minimum_value = 0,
        maximum_value = 1,
        order = "0a2"
    },
    {
        type = "bool-setting",
        name = "cwn-nauvis-deepwater-fog",
        setting_type = "startup",
        default_value = false,
        order = "0a3"
    },
    {
        type = "bool-setting",
        name = "cwn-nauvis-water-fog",
        setting_type = "startup",
        default_value = false,
        order = "0a4"
    },
    {
        type = "bool-setting",
        name = "cwn-nauvis-falling-leaves",
        setting_type = "startup",
        default_value = false,
        order = "0a5"
    },
    {
        type = "bool-setting",
        name = "cwn-nauvis-pollen",
        setting_type = "startup",
        default_value = false,
        order = "0a6"
    },
    {
        type = "bool-setting",
        name = "cwn-nauvis-golden-hours",
        setting_type = "startup",
        default_value = false,
        order = "0a7"
    },
    {
        type = "bool-setting",
        name = "cwn-nauvis-wind-gusts",
        setting_type = "startup",
        default_value = false,
        order = "0a8"
    }
})

-- Real Rain and Real Wind give Nauvis their own weather cycle; the static rain, falling leaves and wind gusts of this
-- mod would come on top of it, so they are turned off and hidden while those mods are installed
local preset_settings = {
    {
        type = "string-setting", name = "cwn-weather-preset", setting_type = "startup",
        default_value = "normal", allowed_values = { "subtle", "normal", "vivid" }, order = "0"
    }
}
for _, planet in ipairs(presets.planets) do
    if not planet.mod or mods[planet.mod] then
        table.insert(preset_settings, {
            type = "string-setting",
            name = presets.setting_name(planet.key),
            setting_type = "startup",
            default_value = "auto",
            allowed_values = { "auto", "subtle", "normal", "vivid", "custom" },
            order = planet.order,
            localised_description = { "cwn-preset.planet-description" }
        })
    end
end
data:extend(preset_settings)

local real_weather_overlaps = {
    ["real-rain"] = { "cwn-nauvis-rain", "cwn-nauvis-rain-amount", "cwn-nauvis-rain-volume", "cwn-nauvis-preset" },
    ["real-wind"] = { "cwn-nauvis-falling-leaves", "cwn-nauvis-wind-gusts" }
}
for mod_name, setting_names in pairs(real_weather_overlaps) do
    if mods[mod_name] then
        for _, name in pairs(setting_names) do
            for _, setting_type in pairs({ "bool-setting", "int-setting", "double-setting", "string-setting" }) do
                local setting = data.raw[setting_type] and data.raw[setting_type][name]
                if setting then
                    setting.hidden = true
                    if setting_type == "bool-setting" then
                        setting.forced_value = false
                    end
                end
            end
        end
    end
end

if mods["real-wind"] then
    data:extend({
        {
            type = "bool-setting",
            name = "cwn-real-wind-planets",
            setting_type = "startup",
            default_value = true,
            order = "0b"
        }
    })
end
