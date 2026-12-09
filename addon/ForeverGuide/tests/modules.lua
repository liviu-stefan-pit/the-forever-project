-- The files of ForeverGuide as its .toc lists them, and how the tests run them: as the client does at login, all of them
-- in order, before ADDON_LOADED.
--
--   local Modules = dofile("modules.lua")(root of ForeverGuide)

return function(ROOT)
    local M = {}

    -- Every file of the .toc, in order, with forward slashes.
    function M.files()
        local files = {}
        for line in io.lines(ROOT .. "/ForeverGuide.toc") do
            line = line:gsub("\r$", ""):match("^%s*(.-)%s*$")
            if line ~= "" and not line:match("^#") then files[#files + 1] = (line:gsub("\\", "/")) end
        end
        return files
    end

    -- Is it the file of a guide? (Data/Index.lua is not: it says which guides there are.)
    function M.guide(file)
        return file:match("^Data/") ~= nil and file ~= "Data/Index.lua"
    end

    -- Paths of the guides' files.
    function M.guides()
        local out = {}
        for _, file in ipairs(M.files()) do
            if M.guide(file) then out[#out + 1] = ROOT .. "/" .. file end
        end
        return out
    end

    -- Runs the addon's files into NS. opts (all optional):
    --   index(NS)  called in place of Data/Index.lua (a test with guides of its own); then no real guide is run either
    --   without    folders of the addon whose files are left out: { UI = true }
    --   each(i)    called after file i
    function M.run(NS, opts)
        opts = opts or {}
        for i, file in ipairs(M.files()) do
            if file == "Data/Index.lua" and opts.index then
                opts.index(NS)
            elseif not (opts.index and M.guide(file)) and not (opts.without and opts.without[file:match("^(%a+)/") or ""]) then
                assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS)
            end
            if opts.each then opts.each(i) end
        end
        return NS
    end

    -- Runs the files of one folder of the addon that M.run left out.
    function M.part(NS, folder)
        for _, file in ipairs(M.files()) do
            if file:match("^" .. folder .. "/") then assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS) end
        end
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
