-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/notify.lua
VG_NOTIFY_SUCCESS = 1
VG_NOTIFY_ERROR = 2

if SERVER then
    util.AddNetworkString('vg.addon.notify')
end

function vg.notify(type, id, ply, ...)
    if CLIENT then
        local phrase = vg.languages.get(id, ...)
        vg.showNotify(type, phrase)

        return
    end

    net.Start('vg.addon.notify')
    net.WriteUInt(type, 2)
    net.WriteString(id)
    vg.net.writeTable({ ... })
    net.Send(ply)
end

if CLIENT then
    net.Receive('vg.addon.notify', function()
        if not IsValid(LocalPlayer()) then return end

        local type = net.ReadUInt(2)
        local id = net.ReadString()
        local args = vg.net.readTable()

        local phrase = vg.languages.get(id, unpack(args))
        vg.showNotify(type, phrase)
    end)
end

