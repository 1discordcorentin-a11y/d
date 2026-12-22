-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/menu_cl.lua
local gangs = vg.addons.gangs

function gangs.open(synced)
    if not synced then
        RunConsoleCommand('gangs')
        return
    end

    if IsValid(gangs.frame) then
        gangs.frame:Remove()
    end

    gangs.frame = vgui.Create('vg.gangs.frame')
    gangs.frame:MakePopup()
    gangs.frame:RunAnimation()

    return gangs.frame
end

function gangs.close()
    if IsValid(gangs.frame) then
        gangs.frame:Close()
    end
end

net.Receive('vg.gangs.open', function()
    gangs.open(true)
end)

