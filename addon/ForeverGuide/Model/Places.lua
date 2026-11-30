-- ForeverGuide places: does the place the client reports prove a "set your hearthstone" /
-- "get the flight path" action (plan §7.5)? The place is generated with the action
-- ({"H", "Razor Hill"}, {"F", "Orgrimmar"}) in English, as the client reports it. On another
-- language, or for an action without a place, the player ticks it.

local _, NS = ...

local function words(s)
    s = s:lower():gsub("[^%w]+", " "):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^the ", "")
    return " " .. s .. " "
end

-- place: from the data. name: a bind location or a taxi node ("Ratchet, The Barrens").
-- Either may be the longer one ("Grom'gol" / "Grom'gol Base Camp"), in whole words.
function NS.placeMatches(place, name)
    if type(place) ~= "string" or type(name) ~= "string" then return false end
    local want, got = words(place), words(name:match("^([^,]+)") or name)
    if want:match("^%s*$") or got:match("^%s*$") then return false end
    return want:find(got, 1, true) ~= nil or got:find(want, 1, true) ~= nil
end
