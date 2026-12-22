-- oink.industries
-- lua source: addons/donate_menu/lua/donate/frames/cl_wheelpage.lua
local cfg = donate.config
local coinMat = WebMaterial('donate/wheel/coin.png', 'smooth')


---@class Panel
local a = {}

function a:Init()
    self:Dock(FILL)
    self:DockPadding(ww(239), hh(35), ww(238), 0)

    self.wheel = self:Add('donate.wheel')
    local wheel = self.wheel

    self.panels = self:Add('Panel')
    local panels = self.panels
    do
        panels:DockMargin(0, hh(130), 0, 0)
        panels:Dock(RIGHT)
        panels:SetWide(ww(377))

        function panels:SetSpin(tbl)
            if wheel.isSpinning then return end
            self.tbl = tbl
            wheel:BuildAwards(tbl)
        end

        self.types = {}
        for name, tbl in pairs(IGS.SPINS) do
            local select = panels:Add('donate.wheel.select')
            select:DockMargin(0, hh(20), 0, 0)
            select.tbl = tbl
            select.tbl.name = name

            self.types[#self.types + 1] = select
        end

        timer.Simple(0, function()
            self.types[1]:DoClick() // по умолчанию обычный
        end)

        panels.spins = panels:Add('Panel')
        local spins = panels.spins
        do
            spins:DockMargin(0, hh(60), 0, 0)
            spins:SetTall(hh(66))
            spins:Dock(TOP)
            spins.donateBonus = 1
            function spins:SetActive(pnl, count)
                if wheel.isSpinning then return end
                if self.active == pnl then
                    self.donateBonus = 1
                    self.active = nil
                    return
                end
                self.active = pnl
                self.donateBonus = count
            end

            local function createSpin(count)
                local a = spins:Add('donate.wheel.spinCount')
                a.count = count
                return a
            end

            local m = (377 - 102 * 3) / 2
            createSpin(2)
            createSpin(5):DockMargin(ww(m), 0, 0, 0)
            createSpin(10):DockMargin(ww(m), 0, 0, 0)
        end

        panels.buyPanel = panels:Add('Panel')
        local buyPanel = panels.buyPanel

        do
            buyPanel:Dock(TOP)
            buyPanel:DockMargin(0, hh(32), 0, 0)
            buyPanel:SetTall(hh(84))
            buyPanel:DockPadding(ww(14), hh(14), ww(14), hh(14))

            function buyPanel.Paint(_, w, h)
                local tbl = panels.tbl or {}
                local price = tbl.price or 0
                local x, _ = draw.SimpleText(price * spins.donateBonus, 'donate.bold.20', ww(40), h / 2,
                    color_white,
                    TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
                draw.SimpleText('₽', 'donate.bold.20', ww(40 + x + 7), h / 2, HexToColor('EAC159'), TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(cfg.mats.border)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            buyPanel.spin = buyPanel:Add('DButton')
            local spin = buyPanel.spin
            do
                spin:Dock(RIGHT)
                spin:SetText('')
                spin:SetWide(ww(180))

                function spin.Paint(_, w, h)
                    RNDX.Draw(h / 2, 0, 0, w, h, HexToColor('EAC159'):WithAlpha(1))
                    paint.startPanel(_)
                    surface.Mask(function()
                        paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, cfg.clrs.none)
                    end, function()
                        paint.circles.drawCircle(w * 1.2 * 2, -h, w * 2, w * 2, { color_white, color_white:WithAlpha(0) })
                    end)

                    paint.endPanel()

                    draw.SimpleText('Крутить', 'donate.bold.24', w / 2, h / 2, HexToColor('#413619'), TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER)
                end
            end

            function spin.DoClick()
                -- wheel:SpinTo(math.random(1, 10))
                if wheel.isSpinning then return end

                IGS.BoolRequest('Покупка', 'Вы уверены что хотите купить игру в колесо?', function(bool)
                    if not bool then
                        return
                    end

                    local count = spins.donateBonus

                    net.Start('donate.wheel')
                    net.WriteUInt(count, 4)
                    net.WriteString(panels.tbl.name)
                    net.SendToServer()
                end)
            end

            net.Receive('donate.wheel', function()
                local items = net.ReadTable()
                wheel:SpinMany(items)
            end)
        end
    end
end

function a:CloseAnim()
    self:Remove()
end

vgui.Register('donate.pages.wheelpage', a, 'Panel')


---@class Panel
local b = {}

function b:Init()
    self:Dock(TOP)
    self:SetText('')
    self:SetTall(hh(128))
end

function b:DoClick()
    local parent = self:GetParent()
    parent:SetSpin(self.tbl)
end

function b:Paint(w, h)
    local tbl = self.tbl or {}
    RNDX.Draw(15, 0, 0, w, h, tbl.color:WithAlpha(0.05) or color_white)
    surface.SetDrawColor(255, 255, 255, 2)
    surface.SetMaterial(coinMat)
    surface.DrawTexturedRect(ww(215), hh(8), ww(174), hh(174))

    if self:GetParent().tbl == self.tbl then
        paint.startPanel(self)
        paint.circles.drawCircle(ww(343) + hh(9), hh(94 + 9), hh(9), hh(9), HexToColor('AAEA59'))
        paint.endPanel()
        surface.SetMaterial(cfg.mats.success)
        surface.SetDrawColor(HexToColor('2F4119'))
        surface.DrawTexturedRect(ww(348), hh(99), hh(9), hh(8))
    end
    draw.SimpleText(tbl.name, 'donate.bold.32', ww(16), hh(30), tbl.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local x, _ = draw.SimpleText('прокрут ' .. tbl.price, 'donate.bold.16', ww(16), hh(92), color_white, TEXT_ALIGN_LEFT,
        TEXT_ALIGN_TOP)
    draw.SimpleText('RUB', 'donate.bold.16', x + ww(20), hh(92), color_white:WithAlpha(0.5), TEXT_ALIGN_LEFT,
        TEXT_ALIGN_TOP)
end

vgui.Register('donate.wheel.select', b, 'DButton')


---@class Panel
local c = {}

function c:Init()
    self:SetText('')
    self:Dock(LEFT)
    self:SetWide(ww(102))
end

function c:DoClick()
    local parent = self:GetParent()
    parent:SetActive(self, self.count)
end

function c:Paint(w, h)
    local isActive = self:GetParent().active == self
    local x, y = self:LocalToScreen(0, 0)
    paint.startPanel(self, false, true)

    RNDX.Draw(h / 2, 0, 0, w, h, cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
    RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)

    paint.roundedBoxes.roundedBox(h / 2, x, y, w, h, isActive and HexToColor('EAC159') or cfg.clrs.none)

    paint.endPanel(false, true)

    self.count = self.count or 1
    surface.SetDrawColor(isActive and HexToColor('413619') or color_white:WithAlpha(0.2))

    local c_w = hh(18)
    surface.SetMaterial(coinMat)
    surface.DrawTexturedRect(ww(28), h / 2 - c_w / 2, c_w, c_w)
    draw.SimpleText('X' .. self.count, 'donate.bold.16', ww(53), h / 2,
        isActive and HexToColor('413619') or color_white:WithAlpha(0.2), TEXT_ALIGN_LEFT,
        TEXT_ALIGN_CENTER)
end

vgui.Register('donate.wheel.spinCount', c, 'DButton')

---@class Panel
local d = {}

function d:Init()

end

