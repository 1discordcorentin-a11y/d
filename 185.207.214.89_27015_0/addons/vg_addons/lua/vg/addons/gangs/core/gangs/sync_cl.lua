-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/gangs/sync_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

gangs.list = gangs.list or {}

net.Receive('vg.gangs.sync', function()
    local full = net.ReadBool()
    local data = vg.net.readTable()

    if full then
        gangs.list = {}
    end

    for id, gang in pairs(data) do
        gang.id = id
        gangs.list[id] = gangs.new(gang)
    end

    gangs.reindex()

    hook.Run('vg.gangs.refresh')
end)

net.Receive('vg.gangs.update', function()
    local gang = gangs.list[net.ReadUInt(11)]
    local field = config.syncFields[net.ReadUInt(4)]
    local value
    if field == 'points' then
        value = net.ReadDouble()
    else
        value = net.ReadUInt(30)
    end

    if not gang then return end

    gang[field] = value

    hook.Run('vg.gangs.refresh')
end)

net.Receive('vg.gangs.remove', function()
    gangs.list[net.ReadUInt(11)] = nil

    gangs.reindex()

    hook.Run('vg.gangs.refresh')
end)

