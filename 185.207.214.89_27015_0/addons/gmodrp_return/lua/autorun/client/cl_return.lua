-- oink.industries
-- lua source: addons/gmodrp_return/lua/autorun/client/cl_return.lua
local back_color = Color(0, 0, 0):WithAlpha(0.9)
local gold = HexColor('EAC159')
local dark = HexColor('2F2200')

local cfg = donate.config

--------------------------------------------------------------------------------

local card = {}

function card:Init()
    self.icon = Material('error')
end

function card:SetTable(tbl)
    self.tbl = tbl
    self.icon = WebMaterial(tbl.icon, 'smooth')
end

function card:Paint(w, h)
    local tbl = self.tbl
    if not tbl then return end

    draw.RoundedBox(12, 0, 0, w, h, color_white:WithAlpha(0.01))
    draw.RoundedBox(12, 0, 0, w, h, gold:WithAlpha(0.04))

    local size = hh(96)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(self.icon)
    surface.DrawTexturedRect(w / 2 - size / 2, hh(14), size, size)

    surface.SetFont('donate.bold.22')
    local tw = surface.GetTextSize(tbl.name[1] .. ' ' .. tbl.name[2])
    local x = w / 2 - tw / 2

    local x1 = draw.SimpleText(tbl.name[1], 'donate.bold.22', x, h - hh(20), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(tbl.name[2], 'donate.bold.22', x + x1 + ww(4), h - hh(20), HexColor('97CF6A'), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

vgui.Register('mreturn.card', card, 'Panel')

--------------------------------------------------------------------------------

local frame = {}

function frame:Init()
    self:SetSize(ww(560), hh(424))
    self:Center()
    self:MakePopup()
    self:DockPadding(ww(30), hh(24), ww(30), hh(30))

    self.days = 30

    self.header = self:Add('Panel')
    local header = self.header do
        header:Dock(TOP)
        header:SetTall(hh(30))

        header.title = header:Add('DLabel')
        header.title:Dock(LEFT)
        header.title:SetText('Возвращение')
        header.title:SetTextColor(color_white)
        header.title:SetFont('donate.bold.18')
        header.title:SizeToContentsX()

        header.close = header:Add('DButton')
        header.close:Dock(RIGHT)
        header.close:SetText('')

        function header.close:PerformLayout()
            self:SetWide(self:GetTall())
        end

        function header.close.DoClick(_)
            self:CloseAnim()
        end

        function header.close:Paint(w, h)
            self.clr = (self.clr or cfg.clrs.none):Lerp(self:IsHovered() and HexColor('FF3939'):WithAlpha(0.05) or color_black:WithAlpha(0), FrameTime() * 8)
            self.clr2 = (self.clr2 or cfg.clrs.none):Lerp(self:IsHovered() and HexColor('FF3939'):WithAlpha(0.15) or cfg.clrs.passive, FrameTime() * 8)

            surface.SetDrawColor(self.clr2)
            surface.SetMaterial(cfg.mats.close)
            local _w, _h = ww(18), hh(18)
            surface.DrawTexturedRect(w / 2 - _w / 2, h / 2 - _h / 2, _w, _h)

            paint.startPanel(self)
                paint.circles.drawCircle(w / 2, h / 2, w / 2, h / 2, self.clr)
            paint.endPanel()
        end
    end

    self.content = self:Add('Panel')
    local content = self.content do
        content:Dock(FILL)
        content:DockMargin(0, hh(12), 0, hh(18))

        content.cards = content:Add('Panel')
        content.cards:Dock(BOTTOM)
        content.cards:SetTall(hh(160))

        local awards = MRETURN.GetAwards(MRETURN.IS_GMODRP)
        local wide = (ww(500) - ww(20) * (#awards - 1)) / #awards

        for k, v in ipairs(awards) do
            local pnl = content.cards:Add('mreturn.card')
            pnl:Dock(LEFT)
            pnl:SetWide(wide)
            pnl:SetTable(v)

            if k != #awards then
                pnl:DockMargin(0, 0, ww(20), 0)
            end
        end

        function content.Paint(_, w, h)
            local _, th = draw.SimpleText('С возвращением!', 'donate.bold.32', w / 2, hh(6), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

            draw.SimpleText(('Тебя не было %s — вот твой подарок'):format(self:GetDaysText()), 'donate.regular.20', w / 2, hh(6) + th + hh(8), cfg.clrs.passive, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    self.claim = self:Add('DButton')
    local claim = self.claim do
        claim:Dock(BOTTOM)
        claim:SetTall(hh(58))
        claim:SetText('')

        function claim:Anim()
            local anim = self:NewAnimation(2, 0, 1, function()
                self:Anim()
            end)

            anim.Think = function(_, _, frac)
                self.glow = 0.5 + 0.5 * math.sin(math.rad(frac * 360))
            end
        end
        claim:Anim()

        function claim.DoClick(_)
            net.Start('mreturn.take')
            net.SendToServer()
            self:CloseAnim()
        end

        function claim.Paint(_, w, h)
            _.clr = (_.clr or gold):Lerp(_:IsHovered() and HexColor('FFE79A') or gold, FrameTime() * 8)

            draw.RoundedBox(8, 0, 0, w, h, _.clr)
            draw.RoundedBox(8, 0, 0, w, h, color_white:WithAlpha(0.08 * (_.glow or 0)))

            draw.SimpleText('Забрать награду', 'donate.bold.20', w / 2, h / 2, dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    self:startAnim()
end

function frame:SetDays(days)
    self.days = days
end

function frame:GetDaysText()
    local days = self.days or 30
    local tail = 'дней'
    local last, two = days % 10, days % 100

    if (last == 1) and (two != 11) then
        tail = 'день'
    elseif (last >= 2) and (last <= 4) and ((two < 12) or (two > 14)) then
        tail = 'дня'
    end

    return ('%s %s'):format(days, tail)
end

function frame:startAnim()
    local x, y = self:GetPos()
    self:SetPos(x, y * 5)
    self:MoveTo(x, y, 0.3, 0, 1)

    local anim = self:NewAnimation(0.3, 0, 1, function() end)

    anim.Think = function(_, _, frac)
        self:SetAlpha(255 * frac)
    end
end

function frame:CloseAnim()
    local x, y = self:GetPos()
    self:SetKeyboardInputEnabled(false)
    self:SetMouseInputEnabled(false)

    self:MoveTo(x, y * 5, 0.3, 0, 1, function()
        self:Remove()
    end)
end

function frame:Paint(w, h)
    draw.RoundedBox(12, 0, 0, w, h, back_color)
end

vgui.Register('mreturn.frame', frame, 'EditablePanel')

--------------------------------------------------------------------------------

net.Receive('mreturn.open', function()
    local days = net.ReadUInt(16)
    MRETURN.IS_GMODRP = net.ReadBool()

    if IsValid(_G.MRETURN_FRAME) then
        _G.MRETURN_FRAME:Remove()
    end

    _G.MRETURN_FRAME = vgui.Create('mreturn.frame')
    _G.MRETURN_FRAME:SetDays(days)
end)

