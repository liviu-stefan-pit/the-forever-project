-- ForeverGuide map maths (plan §6.1), in world yards: north and west, as UnitPosition gives them. Map
-- positions are percent, as in the data. Angles are radians counter-clockwise from north, as GetPlayerFacing.
--
-- A map is usable when the client gives it a rect; its name or id never decides that.

local NS = ForeverGuideNS
if NS.Geo then return end
local read, isSecret = NS.State.read, NS.isSecret
local atan2, sqrt, TURN = math.atan2, math.sqrt, 2 * math.pi

local Geo = {}
NS.Geo = Geo

-- Finite, not secret.
local function num(v)
    return not isSecret(v) and type(v) == "number" and v - v == 0 and v or nil
end

local rects = {} -- map id -> { top, left, width, height, instance }, false: the client gave none

local function readRect(id)
    local C = C_Map
    if type(C) ~= "table" or type(CreateVector2D) ~= "function" then return false end
    local w, h = NS.safe(C.GetMapWorldSize, id)
    local instance, centre = NS.safe(C.GetWorldPosFromMapPos, id, read(CreateVector2D, 0.5, 0.5))
    if isSecret(centre) or type(centre) ~= "table" then return false end
    local north, west = NS.safe(centre.GetXY, centre)
    w, h, north, west, instance = num(w), num(h), num(north), num(west), num(instance)
    if not (w and h and north and west and instance) or w <= 0 or h <= 0 then return false end
    return { north + h / 2, west + w / 2, w, h, instance }
end

-- The rect of a map, asked of the client once. again: also when it gave none before.
function Geo.rect(id, again)
    if not id then return false end
    local r = rects[id]
    if r == nil or (again and not r) then
        r = readRect(id)
        rects[id] = r
    end
    return r
end

-- World position of a map position: north, west, instance. nil when the map has no rect.
function Geo.world(id, x, y)
    local r = x and y and Geo.rect(id)
    if not r then return nil end
    return r[1] - r[4] * y / 100, r[2] - r[3] * x / 100, r[5]
end

-- Yards and direction from one world position to another.
function Geo.vector(north, west, toNorth, toWest)
    local dN, dW = toNorth - north, toWest - west
    return sqrt(dN * dN + dW * dW), atan2(dW, dN)
end

-- How far an up-pointing texture is turned. The one place to flip a sign.
function Geo.rotation(bearing, facing)
    return (bearing - facing) % TURN
end

-- Yards from a world position (State.position) to a map position; nil without a rect or on another
-- continent. Makes no garbage: for a planner with many targets.
function Geo.distance(north, west, instance, id, x, y)
    local n, w, i = Geo.world(id, x, y)
    if not n or not north or i ~= instance then return nil end
    return (Geo.vector(north, west, n, w))
end
