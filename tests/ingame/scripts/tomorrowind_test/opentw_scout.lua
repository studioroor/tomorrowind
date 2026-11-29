-- Dev-only: finds where the OpenTW film's shots can go (open ground, slopes)
-- around the meadow the OpenTW scenes found their colony in.
-- Run: OPENMW=<opentw>/openmw TEST_CONTENT=opentw_scout.omwscripts SHOTS="" tools/playtest.sh <out>
local core = require('openmw.core')
local util = require('openmw.util')
local self = require('openmw.self')
local v3 = util.vector3

local VILLAGE = v3(-2504, -55848, 1300)
local t, done = 0, {}
local function once(key, at, fn)
    if not done[key] and t >= at then done[key] = true fn() end
end
local function dbg(e) core.sendGlobalEvent('TMW_Debug', e) end

return {
    engineHandlers = {
        onUpdate = function(dt)
            t = t + dt
            once('tp', 1, function() dbg({ cmd = 'tp', pos = VILLAGE, lookAt = VILLAGE + v3(0, 100, 0) }) end)
            once('found', 3, function() core.sendGlobalEvent('TMW_Found', { yaw = 0 }) end)
            once('scan', 6, function()
                print('[OPENTW_SCOUT] base', self.position)
                core.sendGlobalEvent('OTF_Scan', { base = self.position })
            end)
            once('quit', 9, function() core.quit() end)
        end,
    },
}
