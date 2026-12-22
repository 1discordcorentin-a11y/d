-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/territory/sync_cl.lua
local gangs = vg.addons.gangs

gangs.territory = gangs.territory or {}
gangs.territory.list = gangs.territory.list or {}

net.Receive('vg.gangs.territory.sync', function()
    local full = net.ReadBool()
    local data = vg.net.readTable()

    if full then
        gangs.territory.list = {}
    end

    for id, territory in pairs(data) do
        territory.id = id
        gangs.territory.list[id] = gangs.territory.new(territory)
    end

    hook.Run('vg.gangs.territory.refresh')
end)

gangs.territory.timers = gangs.territory.timers or { income = 0, capture = {} }

net.Receive('vg.gangs.territory.timers', function()
    local now = CurTime()
    local income = net.ReadUInt(32)
    local capture = {}

    for i = 1, net.ReadUInt(11) do
        local id = net.ReadUInt(11)
        capture[id] = now + net.ReadUInt(32)
    end

    gangs.territory.timers = { income = now + income, capture = capture }
end)

net.Receive('vg.gangs.territory.remove', function()
    gangs.territory.list[net.ReadUInt(11)] = nil

    hook.Run('vg.gangs.territory.refresh')
end)

