-- Dev-only, OpenTW engine: a short film of what the terraforming engine adds.
-- Three shots, every frame saved by the engine:
--   plot   a house placed on a slope: its ground is levelled and paved, and it goes up
--   roads  from above: buildings go up around the town, each with its road
--   tool   the landscaping tool (L): a hill raised stroke by stroke, a path painted up it
-- The film's clock is frame-locked (1/30 s a saved frame), so the hitch after
-- each land edit doesn't make the camera jump.
-- Run: tools/film_opentw.sh <out>   (films, then writes <out>/opentw.mp4)
local core = require('openmw.core')
local camera = require('openmw.camera')
local util = require('openmw.util')
local self = require('openmw.self')
local types = require('openmw.types')
local debug = require('openmw.debug')
local I = require('openmw.interfaces')

local v3 = util.vector3
local FPS = 30
local VILLAGE = v3(-2504, -55848, 1300) -- the meadow the other OpenTW scenes use
local function log(...) print('[OPENTW_FILM]', ...) end
local function dbg(e) core.sendGlobalEvent('TMW_Debug', e) end
local function lerp(a, b, u) return a + (b - a) * u end
local function ease(u) u = math.max(0, math.min(1, u)) return u * u * (3 - 2 * u) end

local base -- the storehouse, once founded
local function ground(x, y) return core.land.getHeightAt(v3(x, y, 0), self.cell) end
local function at(dx, dy, lift)
    local x, y = base.x + dx, base.y + dy
    return v3(x, y, ground(x, y) + (lift or 0))
end

local function setCam(pos, target)
    camera.setStaticPosition(pos)
    local d = target - pos
    camera.setYaw(math.atan2(d.x, d.y))
    camera.setPitch(math.atan2(pos.z - target.z, util.vector2(d.x, d.y):length()))
end

-- a site that rises over `dur` seconds of film, from `t0` on
local rising = {}
local function site(kind, dx, dy, r, opts)
    local p = at(dx, dy)
    opts = opts or {}
    -- on a slope, the floor sits halfway between the lowest and highest ground around it
    if opts.slope then
        local lo, hi = math.huge, -math.huge
        for i = 0, 7 do
            local a = i * math.pi / 4
            local z = ground(p.x + math.sin(a) * r * 0.76, p.y + math.cos(a) * r * 0.76)
            lo, hi = math.min(lo, z), math.max(hi, z)
        end
        log(string.format('%s on a slope: %.0f..%.0f', kind, lo, hi))
        p = v3(p.x, p.y, (lo + hi) / 2)
    end
    dbg({ cmd = 'build', kind = kind, pos = p, variant = opts.variant, yaw = opts.yaw or 0, built = false,
        leveled = true, radius = r })
    return p
end
local function rise(p, t0, dur) rising[#rising + 1] = { p = p, t0 = t0, dur = dur } end
local function updateRising(ft)
    for _, s in ipairs(rising) do
        if not s.done and ft >= s.t0 then
            local u = (ft - s.t0) / s.dur
            if u >= 1 then
                s.done = true
                dbg({ cmd = 'sitestate', at = s.p, finish = true })
            else
                dbg({ cmd = 'sitestate', at = s.p, delivered = math.min(1, u * 4), progress = math.max(0, (u - 0.2) / 0.8) * 0.99 })
            end
        end
    end
end

-- the landscaping tool's own strokes: a few edits a second while a key is held
local function landscape(op) core.sendGlobalEvent('TMW_Landscape', op) end

-- where things go (offsets from the storehouse: open ground the scout scene
-- found, opentw_scout.lua). Every camera looks between west and north, so the
-- morning sun (south-east) is behind it.
local HOUSE = { 1500, -1250 } -- the steepest open spot near the town
local HILL = { -3500, 1500 }
local P = {}                  -- positions, fixed once before filming
local SUN_AWAY = math.rad(315) -- the direction a camera should face

local function azimuth(dx, dy) return math.atan2(dx, dy) % (2 * math.pi) end
local function angleOff(a, b) local d = math.abs(a - b) % (2 * math.pi) return math.min(d, 2 * math.pi - d) end

local function prepare()
    -- the plot: seen from the side of its slope (a little from downhill), the
    -- side that faces away from the sun
    local h = at(HOUSE[1], HOUSE[2])
    local gx = ground(h.x + 200, h.y) - ground(h.x - 200, h.y)
    local gy = ground(h.x, h.y + 200) - ground(h.x, h.y - 200)
    local g = util.vector2(gx, gy):normalize() -- uphill
    local best
    for _, side in ipairs({ util.vector2(-g.y, g.x), util.vector2(g.y, -g.x) }) do
        local off = (side - g * 0.45):normalize() -- camera offset from the house
        local score = angleOff(azimuth(-off.x, -off.y), SUN_AWAY)
        if not best or score < best.score then best = { off = off, score = score } end
    end
    P.house, P.houseOff = h, best.off
    log(string.format('plot: uphill (%.2f, %.2f), camera from (%.2f, %.2f), facing %.0f deg',
        g.x, g.y, best.off.x, best.off.y, math.deg(azimuth(-best.off.x, -best.off.y))))
    P.plotEye = function(u)
        local d = lerp(1200, 980, ease(u))
        local side = util.vector2(-P.houseOff.y, P.houseOff.x) * lerp(-150, 150, ease(u))
        return v3(h.x + P.houseOff.x * d + side.x, h.y + P.houseOff.y * d + side.y, h.z + lerp(430, 360, ease(u)))
    end
    -- the town from the south, a little to the east
    P.town = v3(base.x + 300, base.y + 1100, base.z)
    P.townEye = function(u)
        return P.town + v3(lerp(900, 300, ease(u)), lerp(-5200, -4600, ease(u)), lerp(3300, 2900, ease(u)))
    end
    -- the hill: from the south-east
    P.hill = at(HILL[1], HILL[2])
    P.hillEye = function(u)
        local a = math.rad(lerp(128, 140, ease(u))) -- offset direction, from north
        return v3(P.hill.x + math.sin(a) * 3300, P.hill.y + math.cos(a) * 3300, P.hill.z + 1150)
    end
    -- staging: nothing between a camera and what it films; the hill's ground
    -- clear, as objects don't follow the land yet
    core.sendGlobalEvent('OTF_Clear', { name = 'plot', from = P.plotEye(0), to = h, width = 350, keep = 500 })
    core.sendGlobalEvent('OTF_Clear', { name = 'plot end', from = P.plotEye(1), to = h, width = 350, keep = 500 })
    core.sendGlobalEvent('OTF_Clear', { name = 'hill', from = P.hillEye(0), to = P.hill, width = 450 })
    core.sendGlobalEvent('OTF_Clear', { name = 'hill end', from = P.hillEye(1), to = P.hill, width = 450 })
    core.sendGlobalEvent('OTF_ClearAround', { name = 'hill ground', at = P.hill, r = 1500 })
end

local SHOTS = {
    {
        name = 'plot', dur = 13,
        cam = function(u) return P.plotEye(u), P.house + v3(0, 0, 150) end,
        events = {
            { 2.5, function(st) st.house = site('house', HOUSE[1], HOUSE[2], 450, { slope = true, variant = 2, yaw = azimuth(P.houseOff.x, P.houseOff.y) + math.pi }) end }, -- its door to the camera
            { 3.0, function(st) rise(st.house, 3.2, 7.3) end },
        },
    },
    {
        name = 'roads', dur = 16,
        cam = function(u) return P.townEye(u), P.town end,
        events = {
            { 1.5, function(st) rise(site('farm', 0, 3300, 300), 1.6, 3.0) end },
            { 3.5, function(st) rise(site('house', 3750, 2100, 450, { variant = 5, yaw = 4.0 }), 3.6, 3.0) end },
            { 5.5, function(st) rise(site('smelter', 2000, -1000, 200), 5.6, 3.0) end },
            { 7.5, function(st) rise(site('lumber', 2750, -2250, 250), 7.6, 3.0) end },
            { 9.5, function(st) rise(site('market', -250, 750, 250), 9.6, 3.0) end },
            { 11.5, function(st) rise(site('warehouse', -3300, 2300, 260), 11.6, 3.0) end },
        },
    },
    {
        name = 'tool', dur = 14,
        cam = function(u) return P.hillEye(u), P.hill + v3(0, 0, 350) end,
        events = {},
        -- per frame: the hill goes up (as if holding Up), then a cobbled path is
        -- painted from the camera's side up to its top
        frame = function(st, ft)
            local c = P.hill
            st.next = st.next or 1.5
            if ft >= st.next and ft < 6.5 then
                st.next = st.next + 0.15
                -- a wide brush, held for 5 s
                landscape({ k = 'raise', x = c.x, y = c.y, r = 500, h = 21, f = 800 }) -- about 700 up in all
            end
            -- the path comes up the side facing the camera
            local toward = util.vector2(math.sin(math.rad(134)), math.cos(math.rad(134)))
            local across = util.vector2(-toward.y, toward.x)
            for i = 1, 8 do
                local key = 'path' .. i
                if not st[key] and ft >= 7.3 + i * 0.45 then
                    st[key] = true
                    local f = (8 - i) / 8
                    local p = util.vector2(c.x, c.y) + toward * (1500 * f) + across * (math.sin(f * 3.1) * 350)
                    landscape({ k = 'paint', x = p.x, y = p.y, r = 300, tex = 'AI_Grass_Cobbles' })
                end
            end
        end,
    },
}

local t, done = 0, {}
local filming, shot, shotT, frame = false, 0, 0, 0
local state = {}
local function once(key, at_, fn)
    if not done[key] and t >= at_ then
        done[key] = true
        local ok, err = pcall(fn)
        if not ok then log('error in', key, err) end
    end
end

local function startShot(i)
    shot, shotT, state = i, 0, {}
    log('shot', SHOTS[i].name, 'from frame', frame + 1)
end

local function step()
    local s = SHOTS[shot]
    local u = shotT / s.dur
    local ok, err = pcall(function()
        for idx, ev in ipairs(s.events) do
            if not state['ev' .. idx] and shotT >= ev[1] then
                state['ev' .. idx] = true
                ev[2](state)
            end
        end
        if s.frame then s.frame(state, shotT) end
        updateRising(shotT)
        setCam(s.cam(u))
    end)
    if not ok then log('error in shot', s.name, err) end
end

return {
    engineHandlers = {
        onUpdate = function(dt)
            if dt <= 0 then return end
            t = t + dt
            local hp = types.Actor.stats.dynamic.health(self)
            if hp.current < hp.base then hp.current = hp.base end
            if done.found and not done.quitAt then
                done.skyT = (done.skyT or 0) - dt
                if done.skyT <= 0 then
                    done.skyT = 4
                    core.sendGlobalEvent('TRL_Sky', {})
                    core.sendGlobalEvent('TRL_Clean')
                    dbg({ cmd = 'give', amounts = { food = 100 } })
                end
            end
            once('ui', 1, function()
                I.Camera.disableModeControl('opentw_film')
                I.UI.setHudVisibility(false)
                dbg({ cmd = 'tp', pos = VILLAGE, lookAt = VILLAGE + v3(0, 100, 0) })
            end)
            once('found', 3, function()
                core.sendGlobalEvent('TMW_Found', { yaw = 0 })
                dbg({ cmd = 'quiet', on = true })
                dbg({ cmd = 'hour', hour = 10 }) -- the sun in the south-east, behind the cameras
                core.sendGlobalEvent('TRL_Sky', { timeScale = 1 })
            end)
            once('setup', 5, function()
                base = self.position
                dbg({ cmd = 'give', amounts = { wood = 400, ore = 100, ingot = 60, food = 200 } })
                dbg({ cmd = 'spawn', n = 6 })
                -- the player waits behind every camera, out of the pictures but near
                -- enough that the cells they film stay loaded
                dbg({ cmd = 'tp', pos = base + v3(800, -4800, 0), lookAt = base })
                camera.setMode(camera.MODE.Static)
                prepare()
            end)
            -- the first shot's camera a moment before its first frame
            once('prime', 11, function()
                startShot(1)
                step()
            end)
            once('film', 12, function() filming = true end)
            if done.quitAt and t > done.quitAt + 3 then core.quit() end
        end,
        onFrame = function()
            if not filming then return end
            frame = frame + 1
            debug.takeScreenshot()
            shotT = shotT + 1 / FPS
            if shotT >= SHOTS[shot].dur then
                -- the sites that are still rising carry on into the next shot
                for _, s in ipairs(rising) do s.t0 = s.t0 - SHOTS[shot].dur end
                if shot == #SHOTS then
                    filming = false
                    done.quitAt = t
                    log('done, frames', frame)
                    return
                end
                startShot(shot + 1)
            end
            step()
        end,
    },
}
