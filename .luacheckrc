-- Only one thing is checked: a write to a global that is not in this list, which is how a
-- forgotten `local` leaks into the client's shared namespace. Reads of globals are the game's API.
std = "lua51"
only = { "111", "112" }
exclude_files = {
    "addon/**/Data/*.lua",   -- generated from research/routes
    "addon/**/*Text.lua",    -- generated: the packed copy of a hand-written file
    "addon/**/tests/**",
    "addon/tests/**",
}
globals = {
    -- Saved variables and what the client reads by name.
    "AdventureLog", "AdventureLogDB", "GuideWebExportDB",
    "ForeverGuideNS", "ForeverGuideDB", "ForeverGuideCharDB", "ForeverGuide_OnAddonCompartmentClick",
    "ForeverGuideTestDB", "ForeverGuideTestAccount", "ForeverGuideTestLoad",
    "SlashCmdList", "UISpecialFrames",
    "SLASH_ADVENTURELOG1", "SLASH_GUIDEWEBEXPORT1", "SLASH_GUIDEWEBEXPORT2",
    "SLASH_FOREVERGUIDE1", "SLASH_FOREVERGUIDE2", "SLASH_FOREVERGUIDETEST1",
}
