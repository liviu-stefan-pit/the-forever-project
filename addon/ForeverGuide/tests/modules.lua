-- The load-on-demand modules of ForeverGuide (addon/ForeverGuide_*/), as the tests load them.
--
--   local Modules = dofile("modules.lua")(root of ForeverGuide, NS.data)

return function(ROOT, data)
    local M = { names = {}, of = {} } -- ui = true: the window can be loaded
    local seen = {}
    for _, id in ipairs(data.order) do
        local name = data.packs[id][6]
        M.of[id] = name
        if not seen[name] then
            seen[name] = true
            M.names[#M.names + 1] = name
        end
    end

    -- Paths of the data files a module's .toc lists.
    function M.files(name)
        local dir, out = ROOT .. "/../ForeverGuide_" .. name, {}
        for line in io.lines(dir .. "/ForeverGuide_" .. name .. ".toc") do
            local file = line:gsub("\r$", ""):match("^(%w[^#]*%.lua)$")
            if file then out[#out + 1] = dir .. "/" .. file:gsub("\\", "/") end
        end
        return out
    end

    -- What C_AddOns.LoadAddOn does with one of them.
    function M.load(addon)
        local name = addon:match("^ForeverGuide_(.+)$")
        if name == "Commands" or name == "Suggest" or name == "Perf" or name == "Nav" or name == "Cold" or name == "Planner" or name == "Train" or name == "Marks" or (name == "UI" and M.ui) then return M.part(name) end
        if not name or not seen[name] then return nil, "MISSING" end
        for _, path in ipairs(M.files(name)) do assert(loadfile(path))(addon, {}) end
        return true
    end

    function M.part(name)
        for _, path in ipairs(M.files(name)) do assert(loadfile(path))("ForeverGuide_" .. name, {}) end
        return true
    end
    function M.commands()
        M.part("Cold")
        M.part("Suggest")
        M.part("Perf")
        M.part("Nav")
        M.part("Planner")
        M.part("Train")
        M.part("Marks")
        if M.ui then M.part("UI") end
        return M.part("Commands")
    end

    -- What ForeverGuide_All does at login.
    function M.loadAll()
        M.commands()
        for _, name in ipairs(M.names) do M.load("ForeverGuide_" .. name) end
    end

    -- The quest meta of every guide in one table, for the reference Progress and data checks.
    function M.quests(packs)
        local out = {}
        for _, builder in pairs(packs) do
            for q, m in pairs(builder().quests) do out[q] = m end
        end
        return out
    end
    return M
end
