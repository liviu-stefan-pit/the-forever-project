-- A command asked for the current task while its guide was still loading.
local NS = ForeverGuideNS
NS.Progress.onChange(function()
    if not NS.State.showTask or NS.Progress.loading() then return end
    NS.State.showTask = nil
    NS.Commands.status()
end)
