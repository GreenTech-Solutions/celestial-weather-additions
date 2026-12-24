local presets = require("common.presets")
local common_effects = require("common.common-effects")

local cerys = data.raw.planet["cerys"]
if not cerys then
    log("celestial-weather-additions-updated: planet cerys not found, Cerys weather skipped")
    return
end

local player_effects = {}
if cerys.player_effects then
    if cerys.player_effects.type then
        player_effects = {cerys.player_effects}
    else
        player_effects = table.deepcopy(cerys.player_effects)
    end
end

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

local function add_particle_effect(effect)
    if not settings.startup[effect.setting].value then
        return
    end

    data:extend({
        {
            type = "trivial-smoke",
            name = effect.name,
            duration = effect.duration,
            spread_duration = effect.duration,
            fade_in_duration = effect.fade_in_duration,
            fade_away_duration = effect.fade_away_duration,
            start_scale = effect.start_scale,
            end_scale = effect.end_scale,
            color = premultiply_alpha(presets.value(effect.color_setting)),
            movement_slow_down_factor = 1,
            affected_by_wind = false,
            cyclic = true,
            render_layer = "smoke",
            animation = {
                filename = effect.filename,
                size = effect.size,
                frame_count = effect.frame_count,
                line_length = effect.line_length,
                animation_speed = effect.animation_speed,
                blend_mode = "additive",
                draw_as_glow = true,
                flags = {"smoke"}
            }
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
    table.insert(player_effects, trigger)
end

local effects = {
    {
        setting = "cwn-cerys-plasma-arcs",
        color_setting = "cwn-cerys-plasma-arcs-color",
        name = "cwn-cerys-plasma-arcs",
        filename = "__celestial-weather-additions-updated__/graphics/vfx/plasma-arcs.png",
        size = 256,
        frame_count = 8,
        line_length = 4,
        animation_speed = 0.3,
        start_scale = 0.35,
        end_scale = 0.45,
        duration = 50,
        fade_in_duration = 8,
        fade_away_duration = 25,
        speed = {0.03, 0.0},
        speed_multiplier_deviation = 0.3,
        probability = 0.7
    },
    {
        setting = "cwn-cerys-aurora",
        color_setting = "cwn-cerys-aurora-color",
        name = "cwn-cerys-aurora",
        filename = "__celestial-weather-additions-updated__/graphics/vfx/diffuse-cloud.png",
        size = 512,
        frame_count = 1,
        line_length = 1,
        animation_speed = 1,
        start_scale = 3.0,
        end_scale = 4.5,
        duration = 720,
        fade_in_duration = 240,
        fade_away_duration = 240,
        speed = {0.008, 0.0},
        speed_multiplier_deviation = 0.2,
        probability = 0.04
    },
    {
        setting = "cwn-cerys-sparks",
        color_setting = "cwn-cerys-sparks-color",
        name = "cwn-cerys-sparks",
        filename = "__celestial-weather-additions-updated__/graphics/vfx/pointy-spark-a.png",
        size = 204,
        frame_count = 100,
        line_length = 10,
        animation_speed = 20.0,
        start_scale = 0.06,
        end_scale = 0.1,
        duration = 40,
        fade_in_duration = 10,
        fade_away_duration = 15,
        speed = {0.12, 0.0},
        speed_multiplier_deviation = 0.2,
        probability = 0.7,
        repeat_count = 2
    }
}

for _, effect in ipairs(effects) do
    add_particle_effect(effect)
end

if #player_effects >= 1 then
    cerys.ticks_between_player_effects = 1
    cerys.player_effects = player_effects
end
