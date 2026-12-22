-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/escape/config/buttons_cl.lua
local escape = vg.addons.escape

local buttons = {}

local function createNew(name, icon, callback, style)
    buttons[#buttons + 1] = {
        name = name,
        icon = icon,
        callback = callback,
        style = style
    }
end

function escape.getButtons()
    return buttons
end

createNew('Вернуться в игру', vg.material('escape/akar-icons_arrow-back-thick-fill'), function()
    escape.frame:Close()
end)

createNew('Открыть старое меню', vg.material('escape/ep_menu'), function()
    escape.frame:Remove()
    gui.ActivateGameUI()
end)

createNew('Настройки', vg.material('escape/famicons_settings-sharp'), function()
    escape.frame:Remove()
    gui.ActivateGameUI()
    RunConsoleCommand('gamemenucommand', 'OpenOptionsDialog')
end)

createNew('Донат', vg.material('escape/ant-design_star-filled'), function()
    escape.frame:Close()
    RunConsoleCommand('say', '/donate')
end, {
    default = vg.color('FAC567', 8),
    hovered = vg.color('FAC567'),

    newInfo = vg.color('FAC567'),
    line = vg.color('FFFFFF', 10)
})

createNew('Выйти с сервера', vg.material('escape/uis_signout'), function()
    RunConsoleCommand('disconnect')
end, {
    default = vg.color('7C3A3A', 8),
    hovered = vg.color('EF6666'),

    newInfo = vg.color('EF6666')
})

