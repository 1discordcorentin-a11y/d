-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/leaderboards/cl_data.lua
local cache = {}
local pending = {}
local next_request

function Leaderboard.GetData(id, cback)
    if (next_request and next_request > CurTime()) and cache[id] then return cback(cache[id]) end
    RunConsoleCommand("l_data", id)
    pending[id] = cback
end

net.Receive("Leaderboard.Data", function()
    local id = net.ReadString()
    local data = net.ReadTable()
    PrintTable(data)
    local func = pending[id]
    func(data)
    pending[type] = nil
    cache[id] = data
    next_request = CurTime() + 31
end)
