-- The recorder's window: one check at a time. Costs nothing while closed.

local _, T = ...
local safe = T.safe

local WIDTH = 440
local RESULT = {
    pass = "|cff7fd67fworked|r", fail = "|cffff7766did not work|r", info = "|cff7fd67frecorded|r",
    skip = "skipped", error = "|cffff7766the check broke (recorded, go on)|r",
}

local win
local shownNote -- id of the check the note box belongs to

local function solid(tex, r, g, b, a)
    if type(tex.SetColorTexture) == "function" then tex:SetColorTexture(r, g, b, a) end
end

local function label(parent, font, width)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    local object = _G[font] or _G.GameFontHighlight
    if object then fs:SetFontObject(object) end
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    if width then fs:SetWidth(width) end
    return fs
end

local function button(parent, text, width, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 28)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    solid(bg, 0.28, 0.21, 0.11, 0.95)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    solid(hl, 0.88, 0.72, 0.35, 0.25)
    b.label = label(b, "GameFontHighlight")
    b.label:SetPoint("CENTER")
    b.label:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

local function shown(widget, yes)
    if yes then widget:Show() else widget:Hide() end
end

function T.keepNote()
    if win and T.current and shownNote == T.current.id then T.note(shownNote, win.note:GetText()) end
end

local function answered(fn)
    return function()
        T.keepNote()
        win.note:ClearFocus()
        fn()
    end
end

local function update(self, elapsed)
    self.acc = (self.acc or 0) + elapsed
    if self.acc < 0.5 then return end
    self.acc = 0
    T.keepNote() -- a check that answers itself must not lose what was typed
    T.tick()
end

local function create()
    local f = CreateFrame("Frame", "ForeverGuideTestFrame", UIParent)
    f:Hide()
    f:SetSize(WIDTH, 400)
    local pos = T.account.pos
    if type(pos) ~= "table" or type(pos[1]) ~= "string" or not pcall(f.SetPoint, f, pos[1], UIParent, pos[2], pos[3], pos[4]) then
        f:SetPoint("RIGHT", UIParent, "RIGHT", -40, 0)
    end
    f:SetFrameStrata("HIGH")
    safe(f.SetClampedToScreen, f, true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, rel, x, y = self:GetPoint(1)
        if point then T.account.pos = { point, rel, x, y } end
    end)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    solid(bg, 0.07, 0.05, 0.04, 0.94)

    local wide = WIDTH - 32
    f.progress = label(f, "GameFontNormal", wide - 40)
    f.progress:SetPoint("TOPLEFT", 16, -14)
    f.title = label(f, "GameFontNormalLarge", wide)
    f.title:SetPoint("TOPLEFT", 16, -40)
    f.body = label(f, "GameFontHighlight", wide)
    f.body:SetPoint("TOPLEFT", 16, -66)
    f.body:SetHeight(110)
    f.ask = label(f, "GameFontNormal", wide)
    f.ask:SetPoint("TOPLEFT", 16, -178)
    f.ask:SetHeight(28)
    f.hint = label(f, "GameFontHighlight", wide)
    f.hint:SetPoint("TOPLEFT", 16, -208)
    f.hint:SetHeight(28)

    f.yes = button(f, "Yes", 128, function()
        if T.current then answered(T.yes)() else T.repeatAll() end
    end)
    f.yes:SetPoint("TOPLEFT", 16, -240)
    f.no = button(f, "No", 128, answered(T.no))
    f.no:SetPoint("TOPLEFT", 156, -240)
    f.skip = button(f, "Skip for now", 128, answered(T.skip))
    f.skip:SetPoint("TOPLEFT", 296, -240)

    f.noteLabel = label(f, "GameFontHighlightSmall", wide)
    f.noteLabel:SetPoint("TOPLEFT", 16, -276)
    f.noteLabel:SetText("Note, only if something is odd (click, type, Enter):")
    local note = CreateFrame("EditBox", nil, f)
    note:SetPoint("TOPLEFT", 16, -292)
    note:SetSize(wide, 24)
    note:SetAutoFocus(false)
    note:SetMaxLetters(T.CAP.note)
    if _G.ChatFontNormal then note:SetFontObject(_G.ChatFontNormal) end
    local nbg = note:CreateTexture(nil, "BACKGROUND")
    nbg:SetAllPoints()
    solid(nbg, 0, 0, 0, 0.6)
    local function done(self)
        T.keepNote()
        self:ClearFocus()
    end
    note:SetScript("OnEnterPressed", done)
    note:SetScript("OnEscapePressed", done)
    f.note = note

    f.last = label(f, "GameFontHighlightSmall", wide)
    f.last:SetPoint("TOPLEFT", 16, -326)
    f.back = button(f, "Previous check", 128, answered(T.previous))
    f.back:SetPoint("BOTTOMLEFT", 16, 14)
    f.save = button(f, "Save", 268, answered(T.save))
    f.save:SetPoint("BOTTOMLEFT", 156, 14)

    f.close = button(f, "X", 28, function()
        T.keepNote()
        T.db.closed = true
        f:Hide()
        T.msg("closed. Type /fgtest to go on where you stopped.")
    end)
    f.close:SetPoint("TOPRIGHT", -8, -8)

    f:SetScript("OnUpdate", update) -- runs only while the window is on screen
    -- Also when the whole interface is hidden (Alt+Z, a cutscene).
    f:SetScript("OnHide", function()
        T.keepNote()
        T.leaveCurrent()
    end)
    f:SetScript("OnShow", function()
        shownNote = nil
        if T.ready and not T.current then T.advance() end
        T.refresh()
    end)
    win = f
end

local function finalText()
    local lines = { "All checks for this character are answered. Thank you!", "", "Now click Save below." }
    local others = T.otherSessions and T.otherSessions() or T.otherCharacters()
    if #others > 0 then
        lines[#lines + 1] = "Next: log out and play " .. table.concat(others, "; ") .. "."
    end
    lines[#lines + 1] = "When you are finished, log out and tell Claude: tests done"
    return table.concat(lines, "\n")
end

function T.refresh()
    if not win or not win:IsShown() then return end
    local c = T.current
    local done, total = T.progress()
    if c then
        local s = T.session and T.sessions[T.session]
        win.progress:SetText(s and ("Session " .. T.session .. ", step " .. T.stepNo .. " of " .. #s.steps)
            or ("Check " .. math.min(done + 1, total) .. " of " .. total .. " for this character"))
        win.title:SetText(c.title)
        win.body:SetText(T.step and T.plain(T.step.Do) or c.text)
        win.ask:SetText(T.step and T.plain(T.step.See) or c.ask or "The addon sees by itself when it is done.")
        local hint = T.hint or (c.measure and not T.measured and "Waiting...") or ""
        win.hint:SetText("|cffe0b85a" .. hint .. "|r")
        win.yes.label:SetText("Yes")
        win.no.label:SetText(c.ask and "No" or "Does not work")
        shown(win.yes, T.canSayYes())
        shown(win.no, T.isHere(c))
    else
        local again = T.ready and #T.repeatable() or 0
        win.progress:SetText(done .. " of " .. total .. " checks answered for this character")
        win.title:SetText(T.ready and "Finished" or "Getting ready")
        win.body:SetText(T.ready and finalText() or "A moment, please. In a fight this waits until it is over.")
        win.ask:SetText("")
        win.hint:SetText(again > 0 and (again .. " skipped or did not work.") or "")
        win.yes.label:SetText("Do those again")
        shown(win.yes, again > 0)
        win.no:Hide()
    end
    shown(win.skip, c ~= nil)
    shown(win.note, c ~= nil)
    shown(win.noteLabel, c ~= nil)
    if shownNote ~= (c and c.id) then
        shownNote = c and c.id
        win.note:SetText(c and T.db.notes[c.id] or "")
    end
    local r = T.last and T.db.results[T.last.id]
    win.last:SetText(r and ("Last check, " .. T.last.title .. ": " .. (RESULT[r.s] or r.s)) or "")
    shown(win.back, #T.history > 0)
    win.save.label:SetText(T.unsaved > 0 and ("Save " .. T.unsaved .. " changes (screen reloads)") or "Save (screen reloads)")
end

function T.showWindow()
    if not T.db then return end
    if not win then create() end
    T.db.closed = nil
    win:Show()
    T.refresh()
end

SLASH_FOREVERGUIDETEST1 = "/fgtest"
if type(SlashCmdList) == "table" then
    SlashCmdList.FOREVERGUIDETEST = function() T.showWindow() end
end
