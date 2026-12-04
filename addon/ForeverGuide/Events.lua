-- ForeverGuide events: game changes -> one recompute after the burst settles
-- (plan §7.5, §9). The slash commands are in
-- ForeverGuide_Commands.

local _, NS = ...
local P = NS.Progress

local SETTLE = 0.2 -- seconds; several changes in a row are one update
local LOG_WAIT = 5 -- start anyway when the client never reports its quest log

local State, Loader = NS.State, NS.Loader
local after = State.after

local dirty = false
local poll = false -- the client lacks one of the events below: look at what it would tell each time
local function settle()
    dirty = false
    if poll then
        P.markEnv()
        P.markXP()
    end
    local ok, why = pcall(P.recompute) -- bare: a wrapper would cost a little every time
    if not ok then NS.safe(error, why) end -- (where the test recorder sees it)
end
local function schedule()
    if dirty then return end
    dirty = true
    after(SETTLE, settle)
end

-- Progress starts once the quest log is loaded: before that every quest looks untaken.
local inWorld = false
local function begin()
    if P.ready or not inWorld or not NS.char or not State.decide() then return end
    if not NS.Route.build then -- neither its text can be compiled nor the part that has the code loaded
        inWorld = false
        return NS.msg("ForeverGuide_Cold is not installed or switched off in the AddOns list.")
    end
    P.configure()
    P.ready = true
    schedule()
end
NS.beginRoute = begin
P.onChange(State.changed)

-- The window and the minimap button (ForeverGuide_UI), unless the player hides both. asked: the player wants it now.
local tried
function NS.openUI(asked)
    local c, UI = NS.char, NS.UI
    if not c or (UI and UI.began)
        or (asked ~= true and (tried or State.combat() or (c.tracker.hide == true and NS.db.minimap.hide == true))) then return end
    tried = true
    if not UI then Loader.part("UI") end
    if NS.UI then NS.UI.start() end
end
NS.on("PLAYER_REGEN_ENABLED", NS.openUI)

NS.on("PLAYER_ENTERING_WORLD", function()
    NS.openUI()
    if not inWorld then
        inWorld = true
        after(LOG_WAIT, begin)
    end
    P.markAll()
    schedule()
end)
NS.on("QUEST_LOG_UPDATE", function()
    begin()
    schedule()
end)
NS.on("QUEST_ACCEPTED", function(q)
    P.questAccepted(q)
    State.accepted(q)
    schedule()
end)
NS.on("QUEST_REMOVED", function(q)
    P.questRemoved(q)
    schedule()
end)
NS.on("QUEST_TURNED_IN", function(q)
    P.questTurnedIn(q)
    schedule()
end)
NS.on("UNIT_QUEST_LOG_CHANGED", function(unit)
    if unit == nil or unit == "player" then schedule() end
end)
NS.on("PLAYER_LEVEL_UP", function(level)
    P.markEnv(level)
    schedule()
end)
NS.on("PLAYER_XP_UPDATE", function()
    if P.markXP() then schedule() end
end)
local function envAgain()
    P.markEnv()
    schedule()
end
-- Money: a training waits for a purse with something in it.
NS.on("PLAYER_MONEY", envAgain)
NS.on("HEARTHSTONE_BOUND", function()
    envAgain()
    after(2, envAgain) -- the bind location may lag behind the event
end)
for _, event in ipairs({ "TAXIMAP_OPENED", "TAXIMAP_CLOSED" }) do
    NS.on(event, function()
        if State.ask("flights") then P.markFlights() end
        schedule()
    end)
end
for _, event in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE", "HEARTHSTONE_BOUND", "PLAYER_MONEY" }) do
    if not NS.eventAllowed(event) then poll = true end
end
-- The training list, not the talk (GOSSIP_SHOW): what it proves is in ForeverGuide_Train, kept as text.
NS.Trainer = NS.lazy("trainText", "Train", 2)
NS.on("TRAINER_SHOW", function()
    local show = NS.Trainer.show
    if show then show() end
end)
-- Not registered on purpose: GOSSIP_SHOW, QUEST_DETAIL, QUEST_PROGRESS, QUEST_COMPLETE.
-- Opening or closing a window proves nothing.
