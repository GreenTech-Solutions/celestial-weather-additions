local presets = require("common.presets")
local common_effects = require("common.common-effects")
local particle_amount = require("common.particle-amount")

local function premultiply_alpha(color)
    local red = color.r or color[1]
    local green = color.g or color[2]
    local blue = color.b or color[3]
    local alpha = color.a
    if alpha == nil then
        alpha = color[4]
    end
    if alpha == nil then
        alpha = 1
    end
    return {red * alpha, green * alpha, blue * alpha, alpha}
end

local function add_particle_effect(player_effects, effect)
    if not settings.startup[effect.setting].value then
        return
    end

    local animation = {
        filename = effect.filename,
        size = effect.size,
        frame_count = 1,
        line_length = 1,
        animation_speed = 1,
        draw_as_glow = effect.draw_as_glow,
        flags = {"smoke"}
    }
    if effect.blend_mode then
        animation.blend_mode = effect.blend_mode
    end

    data:extend({
        {
            type = "trivial-smoke",
            name = effect.name,
            duration = effect.duration,
            spread_duration = effect.duration,
            fade_in_duration = effect.fade_in_duration,
            fade_away_duration = effect.fade_away_duration,
            start_scale = effect.start_scale * (effect.size_setting and presets.value(effect.size_setting) or 1),
            end_scale = effect.end_scale * (effect.size_setting and presets.value(effect.size_setting) or 1),
            color = premultiply_alpha(effect.color),
            movement_slow_down_factor = 1,
            affected_by_wind = false,
            cyclic = true,
            render_layer = "smoke",
            animation = animation
        }
    })

    local trigger = table.deepcopy(common_effects.direct_particles)
    local source_effects = trigger.action_delivery.source_effects
    source_effects.smoke_name = effect.name
    source_effects.speed = effect.speed
    source_effects.speed_multiplier = 1.0
    source_effects.speed_multiplier_deviation = effect.speed_multiplier_deviation
    source_effects.probability = effect.probability
    if effect.repeat_count then
        source_effects.repeat_count = effect.repeat_count
    end
    particle_amount.add(player_effects, trigger, effect.amount_setting and presets.value(effect.amount_setting) or 1)
end

local function get_player_effects(planet)
    if not planet.player_effects then
        return {}
    end
    if planet.player_effects.type then
        return {planet.player_effects}
    end
    return table.deepcopy(planet.player_effects)
end

local function set_player_effects(planet, player_effects)
    if #player_effects >= 1 then
        planet.ticks_between_player_effects = 1
        planet.player_effects = player_effects
    end
end

local function add_maraxsis_caustics(planet)
    if not settings.startup["cwn-maraxsis-caustics"].value then
        return
    end

    local fog = table.deepcopy(common_effects.fog)
    fog.fog_type = "gleba"
    fog.color1 = {0.75, 0.95, 1.0}
    fog.color2 = {0.75, 0.95, 1.0}
    fog.tick_factor = 0.000005
    fog.detail_noise_texture.filename = "__celestial-weather-additions-updated__/graphics/vfx/caustics-fog.png"

    planet.surface_render_parameters = planet.surface_render_parameters or {}
    planet.surface_render_parameters.fog = fog

    for _, tile_name in ipairs({"sand-1-underwater", "sand-2-underwater", "sand-3-underwater", "dirt-5-underwater"}) do
        if data.raw.tile[tile_name] then
            data.raw.tile[tile_name].lowland_fog = true
        end
    end
end

local planets = {
    {
        name = "maraxsis",
        effects = {
            {
                setting = "cwn-maraxsis-marine-snow",
                name = "cwn-maraxsis-marine-snow",
                filename = "__core__/graphics/light-small.png",
                size = 150,
                color = {0.88, 0.96, 1.0, 1.0},
                start_scale = 0.054,
                end_scale = 0.054,
                duration = 900,
                fade_in_duration = 150,
                fade_away_duration = 150,
                speed = {0.003, 0.006},
                speed_multiplier_deviation = 0.6,
                probability = 0.75,
                repeat_count = 2,
                draw_as_glow = false
            },
            {
                setting = "cwn-maraxsis-mist",
                name = "cwn-maraxsis-mist",
                filename = "__celestial-weather-additions-updated__/graphics/vfx/cloud-b.png",
                size = 512,
                color = {0.6, 0.85, 0.95, 0.16},
                start_scale = 2.5,
                end_scale = 4.0,
                duration = 900,
                fade_in_duration = 300,
                fade_away_duration = 300,
                speed = {0.004, 0.001},
                speed_multiplier_deviation = 0.3,
                probability = 0.025,
                draw_as_glow = false
            },
            {
                setting = "cwn-maraxsis-light-rays",
                name = "cwn-maraxsis-light-rays",
                filename = "__celestial-weather-additions-updated__/graphics/vfx/light-rays.png",
                size = 512,
                color = {0.85, 0.97, 1.0, 0.35},
                start_scale = 1.5,
                end_scale = 1.6,
                duration = 600,
                fade_in_duration = 200,
                fade_away_duration = 200,
                speed = {0.004, 0.002},
                speed_multiplier_deviation = 0.3,
                probability = 0.03,
                blend_mode = "additive",
                draw_as_glow = false
            }
        }
    },
    {
        name = "maraxsis-trench",
        effects = {
            {
                setting = "cwn-maraxsis-trench-marine-snow",
                amount_setting = "cwn-maraxsis-trench-amount",
                name = "cwn-maraxsis-trench-marine-snow",
                filename = "__core__/graphics/light-small.png",
                size = 150,
                color = {0.55, 0.65, 0.72, 0.65},
                start_scale = 0.041,
                end_scale = 0.041,
                size_setting = "cwn-maraxsis-trench-size",
                duration = 900,
                fade_in_duration = 150,
                fade_away_duration = 150,
                speed = {0.002, 0.004},
                speed_multiplier_deviation = 0.6,
                probability = 0.5,
                repeat_count = 2,
                draw_as_glow = false
            },
            {
                setting = "cwn-maraxsis-trench-motes",
                amount_setting = "cwn-maraxsis-trench-amount",
                name = "cwn-maraxsis-trench-motes",
                filename = "__core__/graphics/light-small.png",
                size = 150,
                color = {0.3, 1.0, 0.8, 0.8},
                start_scale = 0.07,
                end_scale = 0.09,
                size_setting = "cwn-maraxsis-trench-size",
                duration = 300,
                fade_in_duration = 100,
                fade_away_duration = 150,
                speed = {0.002, -0.003},
                speed_multiplier_deviation = 1.0,
                probability = 0.25,
                blend_mode = "additive",
                draw_as_glow = true
            }
        }
    }
}

for _, planet_data in ipairs(planets) do
    local planet = data.raw.planet[planet_data.name]
    if not planet then
        log("celestial-weather-additions-updated: planet " .. planet_data.name .. " not found, its weather skipped")
    else
        local player_effects = get_player_effects(planet)
        for _, effect in ipairs(planet_data.effects) do
            add_particle_effect(player_effects, effect)
        end
        if planet_data.name == "maraxsis" then
            add_maraxsis_caustics(planet)
        end
        set_player_effects(planet, player_effects)
    end
end
