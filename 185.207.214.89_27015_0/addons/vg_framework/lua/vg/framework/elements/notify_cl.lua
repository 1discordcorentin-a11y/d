-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/notify_cl.lua
---@type { title : fun() : string, icon : string, color : Color }[]
local NOTIFY_DATA = {
    [VG_NOTIFY_SUCCESS] = {
        title = function()
            return vg.languages.get("notify_success")
        end,
        icon = "accept",
        color = vg.color("78CA30"),
    },
    [VG_NOTIFY_ERROR] = {
        title = function()
            return vg.languages.get("notify_error")
        end,
        icon = "cross",
        color = vg.color("DB1B25"),
    },
}

local PANEL = {}

local NOTIFY_DURATION = 3
local PADDING = { 20, 16 }

function PANEL:Init()
    self:SetWide(vg.size(440))
    self:Padding(vg.size(unpack(PADDING)))
end

function PANEL:SetType(type)
    self.type = NOTIFY_DATA[type]
end

local ICON_SIZE = 28
local TEXT_MAX_WIDE = 220

function PANEL:SetData(text)
    local titlelayout = self:Add("vg.panel")
    titlelayout:Dock(TOP)
    titlelayout:SetTall(vg.size(ICON_SIZE))

    local icon = titlelayout:Add("vg.panel")
    icon:Dock(LEFT)

    icon:SetInfo(
        vg.material("framework/" .. self.type.icon),
        vg.size(ICON_SIZE),
        vg.size(14),
        vg.font("Gilroy", "SemiBold", 20),
        self.type.title()
    )
    icon:SizeToContentsX()

    local font = vg.font("Gilroy", "Medium", 14)
    local lines = vg.wrap(font, text, TEXT_MAX_WIDE)

    if #lines > 1 then
        titlelayout:SetGap(vg.size(14))

        local textLines = vg.wrap(font, text, self:GetWide())

        for i = 1, #textLines do
            local description = self:Add("vg.panel")
            description:Dock(TOP)
            description:SetAlpha(255 * 0.6)
            description:SetInfo(font, textLines[i])
        end
    else
        local description = titlelayout:Add("vg.label")
        description:Dock(RIGHT)
        description:SetAlpha(255 * 0.6)
        description:SetInfo(text, font)
    end

    self.time = NOTIFY_DURATION + CurTime()
end

function PANEL:PerformLayout()
    self:SizeToChildren(false, true)
end

function PANEL:Paint(w, h)
    if not self.type then
        return
    end

    local color = self.type.color

    vg.roundedBox(14, 0, 0, w, h, color)

    vg.mask(function()
        vg.roundedBox(14, 0, 0, w, h, ColorAlpha(color, 1))
    end, function()
        local lineH = vg.size(4)
        local fraction = math.Clamp((self.time - CurTime()) / NOTIFY_DURATION, 0, 1)

        vg.roundedBox(0, 0, h - lineH, w, lineH, vg.color("FFFFFF", 50))
        vg.roundedBox(0, 0, h - lineH, w * fraction, lineH, vg.color("FFFFFF"))
    end)
end

vgui.Register("vg.notify", PANEL)

local activeNotify = nil
local scrW, scrH = ScrW, ScrH

function vg.showNotify(type, text)
    if IsValid(activeNotify) then
        local old = activeNotify
        activeNotify = nil

        if not old then
            return
        end

        old:AlphaTo(0, 0.2, 0, function()
            if IsValid(old) then
                old:Remove()
            end
        end)
    end

    local notify = vgui.Create("vg.notify")
    notify:SetType(type)
    notify:SetData(text, NOTIFY_DURATION)
    notify:SetAlpha(0)
    notify:SetDrawOnTop(true)

    local w, h = notify:GetSize()

    notify:SetPos((scrW() - w) / 2, scrH())
    notify:AlphaTo(255, 0.2)

    activeNotify = notify

    timer.Simple(0.05, function()
        if not IsValid(notify) then
            return
        end

        notify:MoveTo((scrW() - w) / 2, scrH() - notify:GetTall() - vg.size(25), 0.2, 0, -1)
    end)

    timer.Simple(NOTIFY_DURATION, function()
        if not IsValid(notify) then
            return
        end

        notify:AlphaTo(0, 0.2, 0, function()
            if IsValid(notify) then
                notify:Remove()
            end

            if activeNotify ~= notify then
                return
            end

            activeNotify = nil
        end)
    end)
end

