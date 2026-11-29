-- Dev-only: clear skies for roads_shot.lua.
local core = require('openmw.core')
local world = require('openmw.world')
return {
    eventHandlers = {
        RS_Clear = function()
            local region = world.players[1].cell.region
            for _, w in ipairs(core.weather.records) do
                if w.name:lower() == 'clear' then pcall(core.weather.changeWeather, region, w) end
            end
        end,
    },
}
