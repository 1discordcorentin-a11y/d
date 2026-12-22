-- oink.industries
-- lua source: addons/donate_menu/lua/donate/panels/cl_panel.lua
local cfg = donate.config


local base = {}

function base:Init()
    self:DockPadding(ww(14), hh(14), ww(14), hh(14))
end

function base:Paint(w, h)
    RNDX.Draw(h / 2, 0, 0, w, h, cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
    RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)
    self:UpdatePaint(w, h)
end

function base:UpdatePaint(w, h)

end

vgui.Register('donate.base', base, 'EditablePanel')


local textentry = {}

function textentry:Init()
    self.icon = cfg.mats.search
    self.show_icon = true

    self.left = self:Add('Panel')
    self.left:Dock(LEFT)
    self.left:SetWide(ww(72))

    self.entry = self:Add('DTextEntry')
    self.entry:Dock(FILL)
    self.entry:SetFont('donate.bold.20')
    self.entry:SetDrawLanguageID(false)

    self:SetPlaceholderText('Поиск')
    self:SetPlaceholderColor(color_white)

    self.clear = self:Add('DButton')
    self.clear:SetSize(hh(18), hh(18))
    self.clear:SetText('')
    self.clear:SetZPos(10000)

    function self.clear.DoClick()
        self.entry:SetValue('')
    end

    function self.clear.PerformLayout(s)
        local w, h = self:GetSize()
        s:SetPos(w - ww(46), h / 2 - hh(18) / 2)
    end

    function self.clear:Paint(w, h)
        surface.SetDrawColor(cfg.clrs.passive)
        surface.SetMaterial(cfg.mats.close)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    function self.entry:Paint(w, h)
        self:DrawTextEntryText(color_white, cfg.clrs.passive, color_white)
    end
end

function textentry:PerformLayout(w, h)
    self.clear:SetPos(w - ww(46), h / 2 - hh(18) / 2)
end

function textentry:GetPlaceholderText()
    return self.entry:GetPlaceholderText()
end

function textentry:SetPlaceholderText(text)
    self.entry:SetPlaceholderText(text)
end

function textentry:SetPlaceholderColor(clr)
    self.entry:SetPlaceholderColor(clr)
end

function textentry:GetValue()
    return self.entry:GetValue()
end

function textentry:SetValue(val)
    self.entry:SetValue(val)
end

function textentry:IsEditing()
    return self.entry and self.entry:IsEditing()
end

function textentry:SetNumeric(bool)
    return self.entry:SetNumeric(bool)
end

function textentry:SetDrawLanguageID(bool)
    self.entry:SetDrawLanguageID(bool)
end

function textentry:SetCentered(bool)
    self.centered = bool
    if not bool then return end
    local entry = self.entry
    local w, h = entry:GetSize()
    entry:Dock(NODOCK)
    entry:CenterHorizontal()
end

function textentry:Paint(w, h)
    self.clr = self.clr or cfg.clrs.tab_back
    self.clr = self.clr:Lerp(self:IsEditing() and HexToColor('202020') or cfg.clrs.tab_back, FrameTime() * 8)
    local is_clear = self:GetValue() == ''
    local text = is_clear and (self:GetPlaceholderText()) or self:GetValue()
    local centered = self.centered

    if ! self.custom_back then
        RNDX.Draw(h / 2, 0, 0, w, h, self.clr or cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
        RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)
    else
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(self.custom_back)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    if self:GetValue() == '' and ! self.entry:HasFocus() then
        draw.SimpleText(self:GetPlaceholderText(), 'donate.bold.18', centered and w / 2 or ww(72), h / 2,
            cfg.clrs.passive, TEXT_ALIGN_LEFT,
            TEXT_ALIGN_CENTER)
    end

    if self.show_icon then
        surface.SetDrawColor(self.icon_color or cfg.clrs.passive)
        surface.SetMaterial(self.icon)
        surface.DrawTexturedRect(ww(28), h / 2 - hh(16) / 2, hh(16), hh(16))
        surface.SetFont('donate.bold.18')
    else
        if not self.centered then
            draw.SimpleText('₽', 'donate.bold.18', ww(28), h / 2, cfg.clrs.passive, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end

vgui.Register('donate.textentry', textentry, 'Panel')


local dmodel = {}

function dmodel:Init()
    self:Dock(FILL)
    self._SetModel = self.SetModel

    function self:SetModel(path)
        self:_SetModel(path)
        local ent = self.Entity
        -- self:SetFOV(90)

        local originalAngles = ent:GetAngles()

        local newAngles = Angle(0, originalAngles.y - 45, 0)
        ent:SetAngles(newAngles)

        local mn, mx = ent:GetRenderBounds()
        local center = (mn + mx) * 0.5
        local size = mx - mn
        local diagonal = size:Length()

        self:SetLookAt(center)

        self:SetCamPos(center + Vector(diagonal * .6, diagonal * .6, diagonal * 0.3))
    end
end

function dmodel:LayoutEntity()
    return
end

vgui.Register('donate.model', dmodel, 'DModelPanel')


local switcher = {}

function switcher:Init()
    self.enable = false
    self:SetWide(ww(76))
    self:SetTall(hh(48))
end

function switcher:Choise(func1, func2)
    self.enable = ! self.enable
    if self.enable then
        func1(self)
    else
        func2(self)
    end
end

vgui.Register('donate.switcher', switcher, 'DButton')


local bonus = {}

function bonus:Init()
    self:SetTall(hh(44))
    self:SetText('X2') // Сюда вернуть бы текущий бонус
    self:SetFont('donate.bold.18')
    self:SetTextColor(color_white)
end

function bonus:PerformLayout()
    self:SetWide(self:GetTall())
end

function bonus:Paint(w, h)
    self.angle = self.angle or 0
    local angle = self.angle
    local m = Matrix()

    local x, y = self:LocalToScreen(w / 2, h / 2)
    local center = Vector(x, y, 0)

    m:Translate(center)
    m:Rotate(Angle(0, angle, 0))
    m:Translate(-center)

    self.angle = angle + FrameTime() * 25

    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)

    cam.PushModelMatrix(m)
    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(cfg.mats.bonus)
    surface.DrawTexturedRect(0, 0, w, h)
    cam.PopModelMatrix()

    render.PopFilterMag()
    render.PopFilterMin()
end

vgui.Register('donate.bonus', bonus, 'DButton')


local horizontal_scroller = {}

function horizontal_scroller:Init()
    self.btnRight.Paint = function() end
    self.btnLeft.Paint = function() end
end

vgui.Register('donate.horizontal_scroller', horizontal_scroller, 'DHorizontalScroller')

