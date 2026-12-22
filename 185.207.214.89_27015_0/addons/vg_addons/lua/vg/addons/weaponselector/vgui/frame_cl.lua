-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/weaponselector/vgui/frame_cl.lua
local weaponselector = vg.addons.weaponselector

local sh = vg.screenScale

local PANEL = {}

function PANEL:Init()
    self:SetAlpha(0)
    self:AlphaTo(255, 0.1)
end

function PANEL:Build()
    local categories = weaponselector.categories
    local byCategory = weaponselector.byCategory

    self.count = #weaponselector.byOrder
    self.weapons = table.Copy(weaponselector.byOrder)

    local max = 0

    for slot, name in ipairs(categories) do
        local column = self:Add('Panel')
        column:Dock(LEFT)
        column:SetGap(sh(3))
        column:SetWide(sh(185))

        self:AddHeader(column, slot, name)

        local weapons = byCategory[slot]
        for _, wep in ipairs(weapons) do
            self:AddWeapon(column, wep)
        end

        max = math.max(max, #weapons)
    end

    self:SetSize(#categories * sh(188) - sh(3), (max + 1) * sh(38) - sh(3))
    self:CenterHorizontal()
    self:SetY(sh(35))
end

function PANEL:AddHeader(parent, slot, name)
    local header = parent:Add('Panel')
    header:Dock(TOP)
    header:SetGap(sh(3))
    header:SetTall(sh(35))

    local number = header:Add('vg.label')
    number:SetInfo(tostring(slot), vg.font('Montserrat', 'Bold', 12))
    number:SetColor(vg.color('FAC567'))
    number:SetX(sh(22) - number:GetWide() / 2)
    number:CenterVertical()

    local title = header:Add('vg.label')
    title:Dock(FILL)
    title:SetInfo(name, vg.font('Montserrat', 'Bold', 16))
    title:SetContentAlignment(5)

    function header:Paint(w, h)
        local x, y = self:LocalToScreen(0, 0)

        vg.mask(function()
            vg.roundedBox(8, 0, 0, w, h, vg.color('1D1C1A', 86))
        end, function()
            vg.drawCircle(x + sh(22), y - sh(86), sh(41), sh(121), {vg.color('FAC567', 24), vg.color('FAC567', 0)})
        end)

        vg.mask(function()
            vg.drawOutline(8, 0, 0, w, h, vg.color('1D1C1A', 1))
        end, function()
            vg.drawCircle(x + sh(22), y, sh(11), sh(70), {vg.color('FAC567', 60), vg.color('FAC567', 0)})
        end)
    end
end

function PANEL:AddWeapon(parent, wep)
    local panel = parent:Add('Panel')
    panel:Dock(TOP)
    panel:SetGap(sh(3))
    panel:SetTall(sh(35))

    local name = panel:Add('vg.label')
    name:SetInfo(weaponselector.getName(wep), vg.font('Montserrat', 'Bold', 14))
    name:SetX(sh(10))
    name:CenterVertical()

    local font = vg.font('Montserrat', 'Bold', 12)

    function panel:Paint(w, h)
        vg.roundedBox(8, 0, 0, w, h, vg.color('1D1C1A', 86))

        if weaponselector.selected == wep then
            vg.roundedBox(8, 0, 0, w, h, vg.color('FAC567', 24))
        end

        if not IsValid(wep) then return end

        local clip, maxClip = wep:Clip1(), wep:GetMaxClip1()
        local unlimited = maxClip < 1 and clip < 1 or not wep.DrawAmmo
        local color = not unlimited and clip == 0 and vg.color('EB0A0A') or vg.color('FAC567')

        draw.SimpleText(unlimited and '∞' or clip .. '/' .. maxClip, font, w - sh(10), h / 2, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

function PANEL:Open()
    if self.closing then
        self.closing = nil

        self:Stop()
        self:SetAlpha(255)
    end

    self.closeTime = SysTime() + 2
end

function PANEL:Think()
    if not LocalPlayer():Alive() then
        self:Remove()
        return
    end

    if self.closing or SysTime() < self.closeTime then return end

    self.closing = true

    self:AlphaTo(0, 0.1, 0, function()
        self:Remove()
    end)
end

vgui.Register('vg.weaponselector.frame', PANEL, 'Panel')

