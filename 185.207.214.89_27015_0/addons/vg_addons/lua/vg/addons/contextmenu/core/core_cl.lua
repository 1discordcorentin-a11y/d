-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/contextmenu/core/core_cl.lua
local contextmenu = vg.addons.contextmenu

local sh = vg.screenScale

function contextmenu.addOption(name, icon, func, check)
    local items = contextmenu.items
    local item = {name = name, icon = icon, func = func, check = check}

    items[#items + 1] = item

    return item
end

function contextmenu.addSubMenu(name, icon, build, check)
    local items = contextmenu.items
    local item = {name = name, icon = icon, build = build, check = check}

    items[#items + 1] = item

    return item
end

function contextmenu.addSpacer(check)
    local items = contextmenu.items
    items[#items + 1] = {check = check}
end

function contextmenu.request(title, text, func)
    return function()
        ui.StringRequest(title, text, nil, func)
    end
end

function contextmenu.locked(text, onLocked)
    return function()
        rp.Notify(NOTIFY_ERROR, text)

        if onLocked then
            onLocked()
        end
    end
end

function contextmenu.open()
    local ply = LocalPlayer()
    if ply:IsBanned() or ply:IsJailed() then return end

    if IsValid(contextmenu.frame) then
        contextmenu.frame:Remove()
    end

    local menu = vgui.Create('vg.contextmenu.menu')

    for _, v in ipairs(contextmenu.items) do
        if v.check and not v.check() then continue end

        if v.locked and v.locked() then
            menu:AddOption(v.name, contextmenu.locked(v.lockedText, v.onLocked), v.icon)
        elseif v.build then
            menu:AddSubMenu(v.name, v.icon, v.build)
        elseif v.func then
            menu:AddOption(v.name, v.func, v.icon)
        else
            menu:AddSpacer()
        end
    end

    menu:Open(sh(8))
    menu:SetX(-menu:GetWide())
    menu:MoveTo(sh(8), menu:GetY(), 0.1)

    timer.Simple(0, function()
        if not IsValid(menu) then return end

        menu:MoveToFront()
    end)

    contextmenu.frame = menu
    hook.Run('CMenuOnContextMenuOpen')
end

contextmenu:Hook('OnContextMenuOpen', function()
    contextmenu.open()
end)

contextmenu:Hook('OnContextMenuClose', function()
    if not IsValid(contextmenu.frame) then return end

    contextmenu.frame:Remove()
end)

