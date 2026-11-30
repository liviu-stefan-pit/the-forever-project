-- ForeverGuide places: what proves a "set your hearthstone" / "get the flight path"
-- action (plan §7.5). Written by hand: the generated actions carry no place name.
-- English names, as the client reports them. On another language, or for a step that
-- is not listed (Zephras Isle's inn name is not known yet), the player ticks it.

local _, NS = ...

NS.places = {
    -- step id -> bind location (GetBindLocation)
    home = {
        ["barrens-12-20:005"] = { "The Crossroads", "Crossroads" },
        ["durotar-1-12:061"] = { "Razor Hill" },
        ["mulgore-1-12:031"] = { "Bloodhoof Village" },
        ["silverpine-11-15:w2-home-sepulcher"] = { "The Sepulcher" },
        ["tirisfal-1-12:044"] = { "Brill" },
    },
    -- step id -> taxi node name before the comma (C_TaxiMap.GetAllTaxiNodes)
    flight = {
        ["barrens-12-20:004"] = { "The Crossroads", "Crossroads" },
        ["barrens-12-20:034"] = { "Ratchet" },
        ["barrens-12-20:118"] = { "Camp Taurajo" },
        ["durotar-1-12:126"] = { "Orgrimmar" },
        ["mulgore-1-12:110"] = { "Thunder Bluff" },
        ["silverpine-11-15:002"] = { "The Sepulcher" },
        ["silverpine-11-15:sr02"] = { "The Sepulcher" },
        ["tirisfal-1-12:115"] = { "Undercity" },
    },
}

function NS.placeMatches(list, name)
    if not list or type(name) ~= "string" then return false end
    local short = (name:match("^([^,]+)") or name):lower()
    for _, want in ipairs(list) do
        if want:lower() == short then return true end
    end
    return false
end
