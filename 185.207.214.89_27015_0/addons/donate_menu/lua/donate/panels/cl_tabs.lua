-- oink.industries
-- lua source: addons/donate_menu/lua/donate/panels/cl_tabs.lua
local cfg = donate.config

local a = {}


function a:Init()
    self.content = self:Add('donate.horizontal_scroller')
    self.content:Dock(FILL)
    self.content:SetOverlap(ww(-17))
    self:Dock(LEFT)
    self:DockMargin(ww(20), 0, 0, 0)

    function self.content:Paint(w, h)

    end
end

function a:CreatePage(text, icon, class, need_btn, doClick, color)
    local btn = vgui.Create('donate.tabs.btn')

    self.content:AddPanel(btn)
    btn:SetText(text)
    btn:SetIcon(cfg.mats[icon])
    btn.class = class
    btn.color = color

    btn.DoClick = function()
        if doClick then
            doClick(self)
            self:GetParent():GetParent():Remove()
        end
        self:GetParent().active = btn
        self:GetParent().minigames.enable = false
        self:SetTab(text, class)
        if IsValid(self:GetParent().home) then
            self:GetParent().home:Remove()
        end
    end
    return need_btn and btn or self
end

function a:PerformLayout()
    self:SizeToChildren(true, false)
end

function a:GetContentSize()
    local w = 0
    for k, v in ipairs(self:GetChildren()) do
        w = w + v:GetWide() + ww(15)
    end
    return w
end

function a:SetTab(text, class)
    local frame = self:GetParent():GetParent()

    local function create()
        frame.content = frame:Add(class or 'donate.page')
        frame.content:Dock(FILL)
        if frame.content.Setup then frame.content:Setup(text, class) end
        if frame.content.CreateAnim then frame.content:CreateAnim() end
    end
    -- print(frame)
    if IsValid(frame.content) then
        if frame.content.CloseAnim then
            frame.content:CloseAnim(function() end)
        else
            frame.content:Remove()
        end
    end
    create()


    return frame.content
end

vgui.Register('donate.tabs', a, 'donate.base')


local tab_btn = {}

function tab_btn:Init()
    self:SetText('')
    self:Dock(LEFT)
    self:DockPadding(ww(14), 0, ww(14), 0)

    self.icon = self:Add('Panel')
    self.icon:Dock(LEFT)
    self.icon:SetWide(hh(18))

    function self:IsActive()
        -- print('active:', self:GetParent():GetParent():GetParent():GetParent().active)
        return self:GetParent():GetParent():GetParent():GetParent().active == self
    end

    function self.icon:Paint(w, h)
        local parent = self:GetParent()
        local passive, active, active_hover = cfg.clrs.passive, cfg.clrs.active, cfg.clrs.active_hover

        self.clr = self.clr and self.clr:Lerp(
            parent:IsActive() and active or parent:IsHovered() and active_hover or passive,
            FrameTime() * 8
        ) or passive

        parent.text:SetTextColor(parent.color or self.clr)

        surface.SetDrawColor(parent.color or self.clr)
        surface.SetMaterial(self.mat or Material(''))
        surface.DrawTexturedRect(0, h / 2 - hh(9), hh(18), hh(18))
    end

    self.text = self:Add('DLabel')
    self.text:SetText('')
    self.text:DockMargin(ww(7), 0, 0, 0)
    self.text:Dock(LEFT)
    self.text:SetFont('donate.bold.18')

    self:DockMargin(0, 0, ww(15), 0) -- хз, может надо будет

    self.oldSetText = self.SetText

    function self:SetText(text)
        self.text:SetText(text)
        self.text:SizeToContentsX()
    end
end

function tab_btn:PerformLayout()
    self:SizeToChildren(true, false)
end

function tab_btn:SetIcon(icon)
    self.icon.mat = icon
end

function tab_btn:Paint(w, h)
    local back, border, back_hover, none = HexToColor('372D18'), cfg.clrs.active, cfg.clrs.back_hover, cfg.clrs.none

    self.back = self.back and self.back:Lerp(
        self:IsActive() and back or self:IsHovered() and back_hover or color_black:WithAlpha(0),
        FrameTime() * 8
    ) or none

    self.border = self.border and Lerp(FrameTime() * 8, self.border, self:IsActive() and 1 or 0) or 0

    RNDX.Draw(h / 2, 0, 0, w, h, self.back, RNDX.SHAPE_CIRCLE)
    RNDX.DrawOutlined(h / 2, 0, 0, w, h, border:WithAlpha(self.border), 1, RNDX.SHAPE_CIRCLE)
end

vgui.Register('donate.tabs.btn', tab_btn, 'DButton')

