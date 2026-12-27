local function modify_surface_visuals(surface)
    ------ PARACELSIN ------
    if surface.name == "paracelsin" then
        -- The surface outlives a removed planet mod, and another mod can create one with this name: the settings exist
        -- only while Paracelsin is installed.
        local enable_changes = settings.startup["shibadisaster-cwa-enable-paracelsin-changes"]
        local always_dark = settings.startup["shibadisaster-cwa-paracelsin-always-dark"]
        if enable_changes and always_dark and enable_changes.value and always_dark.value then
            surface.daytime = 0.5
            surface.freeze_daytime = true
        end
    end


    ------ RUBIA ------
    -- if surface.name == "rubia" then
    --     if settings.startup["shibadisaster-cwa-enable-rubia-changes"].value then
    --         surface.wind_speed = 0.5
    --         surface.wind_orientation = 0.25
    --         surface.wind_orientation_change = 0.0
    --     end
    -- end
end


local migrated_storage = require("migrated_storage")

-- A save that had Celestial Weather or its Additions (migrates_from in info.json) hands their storage over; they keep
-- nothing there, so it is dropped.
local function drop_original_storage()
    while migrated_storage.take({ "celestial-weather-additions", "celestial-weather", "celestial-weather-updated" }) do
    end
end

---@param surface LuaSurface?
local function release_paracelsin_clock(surface)
    local enable_changes = settings.startup["shibadisaster-cwa-enable-paracelsin-changes"]
    local always_dark = settings.startup["shibadisaster-cwa-paracelsin-always-dark"]
    if not surface or not enable_changes or not always_dark then
        return
    end

    if enable_changes.value and always_dark.value then
        return
    end

    if surface.freeze_daytime == true and surface.daytime == 0.5 then
        surface.freeze_daytime = false
    end
end

script.on_configuration_changed(function()
    drop_original_storage()
    release_paracelsin_clock(game.surfaces["paracelsin"])
end)

-- modify existing planets on load/save creation
script.on_init(function()
    drop_original_storage()
    for _, surface in pairs(game.surfaces) do
        modify_surface_visuals(surface)
    end
    release_paracelsin_clock(game.surfaces["paracelsin"])
end)

-- modify surfaces that get created
script.on_event(defines.events.on_surface_created, function(event)
    local surface = game.surfaces[event.surface_index]
    modify_surface_visuals(surface)
end)

-- modify surfaces every 5 seconds (todo: on save loading?)
script.on_nth_tick(300, function()
    for _, surface in pairs(game.surfaces) do
        modify_surface_visuals(surface)
    end
end)
