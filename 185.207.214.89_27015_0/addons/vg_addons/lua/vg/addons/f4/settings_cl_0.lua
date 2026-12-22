-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/settings_cl.lua
local PANEL = {}

function PANEL:Init()
    local scroll = self:Add('DScrollPanel')
    scroll:Dock(FILL)
    scroll:DockMargin(16, 16, 16, 16)

    local style = scroll:Add('DComboBox')
    style:Dock(TOP)
    style:SetTall(32)
    style:SetValue('Стиль прицела')
    for _, entry in ipairs({
        {'Точка', 'circle'}, {'Круг', 'circle_empty'}, {'Круг с крестом', 'circle_empty_cross'},
        {'Квадрат', 'rect_empty'}, {'Заполненный квадрат', 'rect'}, {'Крест', 'cross'}, {'Выключен', 'none'},
    }) do
        style:AddChoice(entry[1], entry[2], GetConVar('gmodrp_crosshair'):GetString() == entry[2])
    end
    function style:OnSelect(index, value, data)
        RunConsoleCommand('gmodrp_crosshair', data)
    end

    local size = scroll:Add('DNumSlider')
    size:Dock(TOP)
    size:SetTall(42)
    size:SetText('Размер прицела')
    size:SetMinMax(1, 32)
    size:SetDecimals(0)
    size:SetConVar('gmodrp_crosshair_size')

    local color = scroll:Add('DColorMixer')
    color:Dock(TOP)
    color:SetTall(180)
    color:SetAlphaBar(false)
    color:SetPalette(false)
    color:SetConVarR('gmodrp_crosshair_r')
    color:SetConVarG('gmodrp_crosshair_g')
    color:SetConVarB('gmodrp_crosshair_b')
    color:SetColor(Color(GetConVar('gmodrp_crosshair_r'):GetInt(), GetConVar('gmodrp_crosshair_g'):GetInt(),
        GetConVar('gmodrp_crosshair_b'):GetInt()))

    for _, entry in ipairs({{'Тени и освещение фонариком', 'gmodrp_shadows'}}) do
        local toggle = scroll:Add('DCheckBoxLabel')
        toggle:Dock(TOP)
        toggle:DockMargin(0, 16, 0, 0)
        toggle:SetText(entry[1])
        toggle:SetConVar(entry[2])
        toggle:SetTall(24)
    end
end

vgui.Register('rp_settings', PANEL, 'Panel')

