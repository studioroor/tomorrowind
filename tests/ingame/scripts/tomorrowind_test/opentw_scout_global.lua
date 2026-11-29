-- Dev-only: what the OpenTW film needs from a global script.
--   OTF_Scan  { base }: logs open patches (no trees or rocks near) and sloping
--             spots around the town, to place the film's shots
--   OTF_Clear { from, to, width, keep }: disables the trees and rocks between a
--             camera and what it films (staging, as for the trailers)
--   OTF_ClearAround { at, r }: and those standing on ground about to be reshaped
local world = require('openmw.world')
local types = require('openmw.types')
local util = require('openmw.util')
local core = require('openmw.core')

local function log(...) print('[OPENTW_SCOUT]', ...) end

local function statics(base, r)
    local list, seen = {}, {}
    local cx, cy = math.floor(base.x / 8192), math.floor(base.y / 8192)
    for x = cx - 1, cx + 1 do
        for y = cy - 1, cy + 1 do
            local ok, cell = pcall(world.getExteriorCell, x, y)
            if ok and cell then
                for _, o in ipairs(cell:getAll(types.Static)) do
                    local p = o.position
                    if not seen[o.id] and o.enabled and (util.vector2(p.x - base.x, p.y - base.y)):length() < r then
                        seen[o.id] = true
                        local ok2, box = pcall(o.getBoundingBox, o)
                        local size = ok2 and box and math.max(box.halfSize.x, box.halfSize.y) or 100
                        if size > 40 then list[#list + 1] = { o = o, p = p, size = size } end
                    end
                end
            end
        end
    end
    return list
end

local function height(x, y) return core.land.getHeightAt(util.vector3(x, y, 0), world.players[1].cell) end

return {
    eventHandlers = {
        OTF_Scan = function(e)
            local base = e.base
            local list = statics(base, 6500)
            log('statics around', #list)
            local spots = {}
            for dx = -4000, 4000, 250 do
                for dy = -4000, 4000, 250 do
                    local x, y = base.x + dx, base.y + dy
                    local free = math.huge
                    for _, s in ipairs(list) do
                        local d = util.vector2(s.p.x - x, s.p.y - y):length() - s.size
                        if d < free then free = d end
                    end
                    local lo, hi = math.huge, -math.huge
                    for i = 0, 7 do
                        local a = i * math.pi / 4
                        local z = height(x + math.sin(a) * 380, y + math.cos(a) * 380)
                        lo, hi = math.min(lo, z), math.max(hi, z)
                    end
                    spots[#spots + 1] = { dx = dx, dy = dy, free = free, slope = hi - lo, z = height(x, y) }
                end
            end
            table.sort(spots, function(a, b) return a.free > b.free end)
            for i = 1, 25 do
                local s = spots[i]
                log(string.format('open %5d %5d  free %4.0f  slope %3.0f  z %5.0f', s.dx, s.dy, s.free, s.slope, s.z))
            end
            table.sort(spots, function(a, b)
                local ka = (a.free > 450 and 1 or 0) * a.slope
                local kb = (b.free > 450 and 1 or 0) * b.slope
                return ka > kb
            end)
            for i = 1, 25 do
                local s = spots[i]
                log(string.format('slope %5d %5d  free %4.0f  slope %3.0f  z %5.0f', s.dx, s.dy, s.free, s.slope, s.z))
            end
        end,
        OTF_Clear = function(e)
            local from, to = e.from, e.to
            local list = statics(to, util.vector2(from.x - to.x, from.y - to.y):length() + 1500)
            local seg = util.vector2(to.x - from.x, to.y - from.y)
            local len = seg:length()
            local n = 0
            for _, s in ipairs(list) do
                local rel = util.vector2(s.p.x - from.x, s.p.y - from.y)
                local along = rel:dot(seg) / len
                local off = math.abs(rel.x * seg.y - rel.y * seg.x) / len
                local stop = len - (e.keep or 0) -- leave what stands around the subject itself
                if along > -200 and along < stop and off < (e.width or 400) + s.size then
                    s.o.enabled = false
                    n = n + 1
                end
            end
            log('cleared', n, 'for', e.name or '?')
        end,
        -- OTF_ClearAround { at, r }: the trees and rocks standing within r
        OTF_ClearAround = function(e)
            local n = 0
            for _, s in ipairs(statics(e.at, e.r + 600)) do
                if util.vector2(s.p.x - e.at.x, s.p.y - e.at.y):length() < e.r + s.size * 0.5 then
                    s.o.enabled = false
                    n = n + 1
                end
            end
            log('cleared', n, 'for', e.name or '?')
        end,
    },
}
