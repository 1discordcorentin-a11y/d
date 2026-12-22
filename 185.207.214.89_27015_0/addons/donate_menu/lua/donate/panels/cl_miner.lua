-- oink.industries
-- lua source: addons/donate_menu/lua/donate/panels/cl_miner.lua
local cfg = donate.config
local mats = cfg.mats
local yellow, darkYellow = HexToColor('F8E383'), HexToColor('AF9041')
local calcCf = donate.miner.CalcCf

---@class Panel
local a = {}

function a:Init()
    self:Dock(RIGHT)
    self:SetWide(ww(958))
    self:DockMargin(0, 0, ww(96), hh(87))

    self.left = self:Add('DButton')
    local left = self.left
    left:Dock(LEFT)
    left:SetWide(ww(144))
    left:SetText('')
    left:DockMargin(0, hh(273), 0, hh(273))

    function left.Paint(_, w, h)
        surface.SetDrawColor(HexToColor('55CAF6'):WithAlpha(0.3))
        surface.SetMaterial(mats.miner_back)
        surface.DrawTexturedRect(0, 0, w, h)

        surface.SetDrawColor(255, 255, 255, 200)
        surface.SetMaterial(mats.pretty_diamond)

        local m_w, m_h = ww(50), ww(50)
        surface.DrawTexturedRect(ww(30), h / 2 - m_h / 2, m_w, m_h)

        local left = self:GetParent().left
        draw.SimpleText(25 - left.bombs.bombsCount - (left.streak or 0), 'donate.bold.22', w - ww(45), h / 2, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.right = self:Add('DButton')
    local right = self.right
    right:Dock(RIGHT)
    right:SetWide(ww(144))
    right:DockMargin(0, hh(273), 0, hh(273))
    right:SetText('')

    function right.Paint(_, w, h)
        surface.SetDrawColor(HexToColor('FF3A1C'):WithAlpha(0.3))
        surface.SetMaterial(mats.miner_back)
        surface.DrawTexturedRect(0, 0, w, h)

        surface.SetDrawColor(255, 255, 255, 200)
        surface.SetMaterial(mats.pretty_bomb)

        local m_w, m_h = ww(50), ww(50)
        surface.DrawTexturedRect(ww(30), h / 2 - m_h / 2, m_w, m_h)

        draw.SimpleText(self:GetParent().left.bombs.bombsCount or 0, 'donate.bold.22', w - ww(45), h / 2, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self:BuildField()
end

function a:ShowMessage(isWin, cf, bet)
    cf = math.OldRound(cf, 2)
    local clr = isWin and HexToColor('AAEA59') or HexToColor('FF3A1C')
    local text = isWin and 'Вы выиграли' or 'Вы проиграли'
    local num = math.ceil(isWin and cf * bet or bet)
    local field = self.field
    do
        field.message = field:Add('Panel')
        field.message:Dock(FILL)

        local dark = HexToColor('#121212')
        function field.message:Paint(w, h)
            self.alpha = Lerp(FrameTime() * 1, self.alpha or 0, 70)

            paint.startPanel(self)
            paint.circles.drawCircle(w / 2, h / 2, w / 2, h / 2, { dark, dark:WithAlpha(0.1) })
            paint.endPanel()
            if isWin then
                surface.SetDrawColor(120, 120, 120, self.alpha)
                surface.SetMaterial(mats.win_back)
                surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, RealTime() * 10)
            end

            local _, y = draw.SimpleText('x' .. cf, 'donate.bold.88', w / 2, hh(253), clr, TEXT_ALIGN_CENTER,
                TEXT_ALIGN_TOP)
            draw.SimpleText(text .. ' - ' .. num .. ' ₽', 'donate.bold.32', w / 2, hh(253) + y, color_white,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_TOP)
        end
    end
end

function a:BuildField()
    if IsValid(self.field) then
        self.field:Remove()
    end

    self.field = self:Add('DIconLayout')
    local field = self.field
    local cards = {}
    do
        local sf = ww(1) > hh(1) and hh or ww
        field:Dock(FILL)

        local cardSize = sf(110)
        local gap = sf(20)

        field:SetSpaceX(gap)
        field:SetSpaceY(gap)

        local m = hh(630) - cardSize * 5 - gap * 4
        m = m > 0 and m or 0
        m = m / 2

        field:DockMargin(ww(20), m, 0, m)

        for i = 1, 25 do
            local elem = field:Add('donate.miner.card')
            elem:SetSize(cardSize, cardSize)
            elem.index = i
            cards[i] = elem
        end
    end

    net.Receive('donate.miner.open', function()
        local index, bool, streak = net.ReadUInt(5), net.ReadBool(), net.ReadUInt(5)
        if not IsValid(field) or not IsValid(cards[index]) then return end
        cards[index]:Reveal(bool, streak)
    end)
end

vgui.Register('donate.miner.field', a, 'Panel')

--[[
    ==========================
                Карточка
    ==========================
]]

---@class Panel
local card = {}

function card:Init()
    local size = ww(110)
    self:SetSize(size, size)
    self:SetText('')

    self.rotation = 0
    self.face = true
end

function card:DoClick()
    local clickedCards = self:GetParent():GetParent():GetParent().clickedCards
    if self.isAnim then return end
    if ! clickedCards or table.HasValue(clickedCards, self.index) then return end
    clickedCards[#clickedCards + 1] = self.index

    net.Start('donate.miner.open')
    net.WriteUInt(self.index, 5)
    net.SendToServer()
end

function card:Reveal(bool, streak)
    local parent = self:GetParent():GetParent():GetParent()
    if bool then
        parent.left.streak = streak
        parent.streak:SetScroll(streak)
    end

    self.mat = bool and mats.card_diamond or mats.card_bomb
    self.face = ! self.face
    self.isAnim = true
    surface.PlaySound(cfg.sounds.card_swap)
    local anim = self:NewAnimation(0.5, 0, 0.6)
    anim.Think = function(_, _, frac)
        self.progress = self.face and (1 - frac) or frac
    end
end

local function isGmodRP()
    return tobool(string.find(GetHostName():lower(), 'gmodrp'))
end

function card:Paint(w, h)
    local card_icon = isGmodRP() and mats.gmodrp_card_back or mats.infinity_card_back
    local mat = self.mat or card_icon

    local progress = self.progress or 0
    local x, y = self:LocalToScreen(0, 0)

    local scale = math.abs(math.cos(progress * math.pi))
    cam.Start2D()

    local m = Matrix()

    m:Translate(Vector(x + w / 2, y + h / 2, 0))
    m:Scale(Vector(scale, 1, 1))
    m:Translate(Vector(-w / 2, -h / 2, 0))


    cam.PushModelMatrix(m, true)

    local isBack = progress >= 0.5
    surface.SetDrawColor(255, 255, 255, 150)
    surface.SetMaterial(isBack and mat or card_icon)
    surface.DrawTexturedRect(0, 0, w, h)

    cam.PopModelMatrix()

    cam.End2D()
end

vgui.Register('donate.miner.card', card, 'DButton')


--[[
    ==========================
            Ставка
    ==========================
]]

---@class Panel
local bet = {}

function bet:Init()
    self:Dock(TOP)
    self:SetTall(hh(122))
    self.header = self:Add('DLabel')
    local header = self.header
    do
        header:SetFont('donate.bold.32')
        header:SetText('Сумма ставки')
        header:Dock(TOP)
        header:SizeToContentsY()
    end

    self.footer = self:Add('Panel')
    local footer = self.footer
    do
        footer:Dock(BOTTOM)
        footer:SetTall(hh(66))
        footer.input = footer:Add('donate.textentry')
        local input = footer.input
        do
            input:SetPlaceholderText('Сумма ставки')
            input:Dock(LEFT)
            input:SetWide(ww(318))
            input:SetNumeric(true)
            input.icon = mats.inventory
            input.value = 50
            input:SetValue(input.value)

            function input.entry:OnLoseFocus(str)
                local val = tonumber(self:GetValue())
                input.value = val or 0
                footer.countGames.active = nil
            end
        end

        footer.countGames = footer:Add('Panel')
        local countGames = footer.countGames
        do
            countGames:Dock(FILL)

            for _, count in ipairs({ 2, 5, 10 }) do
                local btn = countGames:Add('DButton')
                btn:Dock(LEFT)
                btn:SetText('')
                btn:SetWide(hh(66))
                btn:DockMargin(ww(10), 0, 0, 0)

                function btn:DoClick()
                    local value = input.value
                    if countGames.active == self then
                        input:SetValue(value)
                        countGames.active = nil
                        return
                    end
                    countGames.active = self
                    input:SetValue(value * count)
                end

                function btn.Paint(_, w, h)
                    local isActive = countGames.active == _

                    RNDX.Draw(h / 2, 0, 0, w, h, isActive and darkYellow or cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
                    RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)
                    paint.startPanel(_)

                    surface.Mask(function()
                        paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, cfg.clrs.none)
                    end, function()
                        if isActive then
                            paint.rects.drawRect(0, 0, w, h,
                                { yellow:WithAlpha(0), yellow, yellow, yellow:WithAlpha(0) })
                        end
                    end)

                    paint.endPanel()
                    draw.SimpleText('X' .. count, 'donate.bold.16', w / 2, h / 2,
                        isActive and HexToColor('413619') or color_white:WithAlpha(0.2),
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
end

function bet:GetBet()
    return tonumber(self.footer.input:GetValue())
end

vgui.Register('donate.miner.bet', bet, 'Panel')

--[[
    ==========================
            Бомбочки
    ==========================
]]

---@class Panel
local bombs = {}

function bombs:Init()
    self:Dock(TOP)
    self:DockMargin(0, hh(50), 0, 0)
    self:SetTall(hh(122))
    self.index = 1
    self.bombsCount = donate.miner.BOMBS[self.index]

    self.header = self:Add('DLabel')
    local header = self.header
    do
        header:Dock(TOP)
        header:SetFont('donate.bold.32')
        header:SetText('Количество бомб')
        header:SizeToContentsY()
    end

    self.btns = self:Add('Panel')
    local btns = self.btns
    do
        btns:Dock(BOTTOM)
        btns:SetTall(hh(66))
        local parent = self:GetParent():GetParent()
        for i, text in ipairs({ 3, 5, 10, 24 }) do
            if i == 1 then
                parent.streak:BuildScroll(text)
            end
            local btn = btns:Add('DButton')
            btn:Dock(LEFT)
            btn:SetText('')
            btn:DockMargin(0, 0, ww(10), 0)
            btn:SetWide(ww(91))

            function btn.DoClick(_)
                if self:GetParent().isGame then return end
                self.index = i
                self.bombsCount = text
                parent.streak:BuildScroll(text)
            end

            local passive, active = color_white:WithAlpha(0.2), HexToColor('413619')

            function btn.Paint(_, w, h)
                local x, y = _:LocalToScreen(0, 0)
                local isActive = i == self.index
                paint.startPanel(_, false, true)



                RNDX.Draw(h / 2, 0, 0, w, h, isActive and darkYellow or cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
                RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)

                surface.Mask(function()
                    paint.roundedBoxes.roundedBox(h / 2, x, y, w, h, cfg.clrs.none)
                end, function()
                    if isActive then
                        paint.rects.drawRect(x, y, w, h, { yellow:WithAlpha(0), yellow, yellow, yellow:WithAlpha(0) })
                    end
                end)
                surface.SetDrawColor(isActive and active or passive)
                surface.SetMaterial(mats.bomb)
                surface.DrawTexturedRect(ww(23), hh(24), hh(18), hh(18))

                draw.SimpleText(text, 'donate.bold.18', w - ww(33), h / 2,
                    isActive and active or passive, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                paint.endPanel(false, true)
            end
        end
    end
end

vgui.Register('donate.miner.bombs', bombs, 'Panel')


--[[
    ==========================
            Футер
    ==========================
]]

---@class Panel
local footer = {}

function footer:Init()
    self:Dock(TOP)
    self:Reset()
    local parent = self:GetParent()

    net.Receive('donate.miner.start', function()
        if not IsValid(self) then return end
        self:StartGame()
        parent.streak = nil
        parent:GetParent().clickedCards = {}
        parent:GetParent().streak:SetScroll(nil)
    end)

    net.Receive('donate.miner.lose', function()
        if not IsValid(self) then return end
        self:Reset()
        local cf, bet = net.ReadFloat(), net.ReadUInt(15)
        parent:GetParent().field:ShowMessage(false, cf, bet)
        surface.PlaySound(cfg.sounds.boom)
    end)

    net.Receive('donate.miner.claim', function()
        if not IsValid(self) then return end
        self:Reset()
        local cf, bet = net.ReadFloat(), net.ReadUInt(15)
        parent:GetParent().field:ShowMessage(true, cf, bet)
        surface.PlaySound(cfg.sounds.win)
    end)
end

function footer:StartGame()
    if IsValid(self.content) then
        self.content:Remove()
    end

    -- self:DockMargin(0, hh(74), 0, 0)
    self:DockMargin(0, hh(50), 0, 0)
    self:SetTall(hh(242))

    self.content = self:Add('Panel')
    local content = self.content
    content:Dock(FILL)

    content.needed = content:Add('Panel')
    local needed = content.needed
    do
        needed:Dock(TOP)
        needed:SetTall(hh(35))

        function needed.Paint(_, w, h)
            local bombs = self:GetParent().bombs.bombsCount
            local should = donate.miner.SHOUD_OPEN[self:GetParent().bombs.index]
            local streak = self:GetParent().streak or 0

            if should - streak <= 0 then
                return
            end

            local x, _ = draw.SimpleText('Осталось открыть: ' .. (should - streak), 'donate.bold.32', 0, h / 2,
                color_white:WithAlpha(0.5),
                TEXT_ALIGN_LEFT,
                TEXT_ALIGN_CENTER)
        end
    end

    content.top = content:Add('Panel')
    local top = content.top
    do
        top:Dock(TOP)
        top:SetTall(hh(81))
        top:DockMargin(0, hh(20), 0, hh(20))
        top.autoChoice = top:Add('DButton')
        local autoChoice = top.autoChoice
        do
            autoChoice:SetText('')
            autoChoice:Dock(LEFT)
            autoChoice:SetWide(hh(211))

            function autoChoice:DoClick()
                IGS.ShowNotify(
                    'Всё очень просто!\nОткрывай клетки и увеличвай выигрыш, главное помни, что если наткнешься на бомбу - потеряешь ВСЕ',
                    'Как играть в минера?')
            end

            function autoChoice:Paint(w, h)
                local x, y = self:LocalToScreen(0, 0)
                paint.startPanel(self, false, true)

                RNDX.Draw(h / 2, 0, 0, w, h, cfg.clrs.tab_back, RNDX.SHAPE_CIRCLE)
                RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)

                surface.Mask(function()
                    paint.roundedBoxes.roundedBox(h / 2, x, y, w, h, cfg.clrs.none)
                end, function()

                end)

                draw.SimpleText('Как играть?', 'donate.bold.22', hh(119), h / 2, color_white:WithAlpha(0.2),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                surface.SetDrawColor(color_white:WithAlpha(0.2))
                surface.SetMaterial(mats.cube)
                surface.DrawTexturedRect(ww(28), hh(30), hh(22), hh(22))
                paint.endPanel(false, true)
            end
        end
        local text = top:Add('DLabel')
        text:SetFont('donate.bold.18')
        text:SetText('Не знаешь правила?\nЖми кнопку!')
        text:SizeToContents()
        text:Dock(LEFT)
        text:SetTextColor(color_white:WithAlpha(0.2))
        text:DockMargin(ww(20), 0, 0, 0)
    end

    content.stopGame = content:Add('DButton')
    local stopGame = content.stopGame
    do
        stopGame:Dock(TOP)
        stopGame:SetTall(hh(82))
        stopGame:DockMargin(0, 0, 0, 0)
        stopGame:SetTextColor(color_white)
        stopGame:SetFont('donate.bold.32')
        stopGame:SetText('Забрать выигрыш')

        function stopGame:DoClick()
            net.Start('donate.miner.claim')
            net.SendToServer()
        end

        local transYellow = HexToColor('EAC159'):WithAlpha(0.03)
        local trans = Color(0, 0, 0, 0)
        function stopGame:Paint(w, h)
            local x, y = self:LocalToScreen(0, 0)

            paint.startPanel(self, false, true)
            surface.Mask(function()
                paint.roundedBoxes.roundedBox(h / 2, x, y, w, h, cfg.clrs.none)
            end, function()
                paint.rects.drawRect(x, y, w, h, { trans, transYellow, transYellow, trans })
            end)
            paint.endPanel(false, true)
            RNDX.DrawOutlined(h / 2, 0, 0, w, h, HexToColor('EAC159'), 1)
        end
    end
end

function footer:Reset()
    self:GetParent().isGame = false

    if IsValid(self.content) then
        self.content:Remove()
    end
    self:SetTall(81)
    self:DockMargin(0, hh(205), 0, 0)

    self.content = self:Add('Panel')
    local content = self.content
    do
        content:Dock(FILL)
        content.play = content:Add('DButton')
        local play = content.play
        do
            play:Dock(LEFT)
            play:SetWide(ww(254))
            play:SetFont('donate.bold.32')
            play:SetTextColor(HexToColor('413619'))
            play:SetText('Играть')

            function play.DoClick()
                local parent = self:GetParent()
                local bet = parent.bet:GetBet()
                if ! bet then return end
                local index = parent.bombs.index
                parent.isGame = true

                parent:GetParent().field:BuildField()

                net.Start('donate.miner.start')
                net.WriteUInt(bet, 15)
                net.WriteUInt(index, 3)
                net.SendToServer()
            end

            function play:Paint(w, h)
                RNDX.Draw(h / 2, 0, 0, w, h, darkYellow)
                paint.startPanel(self)
                surface.Mask(function()
                    paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, cfg.clrs.none)
                end, function()
                    paint.rects.drawRect(0, 0, w, h, { yellow:WithAlpha(0), yellow, yellow, yellow:WithAlpha(0) })
                end)
                paint.endPanel()
            end
        end
    end
end

vgui.Register('donate.miner.footer', footer, 'Panel')


--[[
    ==========================
            Стрик
    ==========================
]]

---@class Panel
local streak = {}

function streak:Init()
    self:Dock(BOTTOM)
    self:SetTall(hh(161))
end

function streak:BuildScroll(bombs)
    local parent = self:GetParent()

    if IsValid(self.scroll) then
        self.scroll:Remove()
    end
    self.scroll = self:Add('donate.horizontal_scroller')
    local scroll = self.scroll
    do
        scroll:Dock(FILL)
        scroll:DockMargin(ww(225), hh(47.5), ww(225), hh(47.5))

        function scroll:Paint()
            local x, y = self:LocalToScreen(0, 0)
            paint.startPanel(self, false, true)
        end

        function scroll.Think(_)
            -- local w = ww(163)
            -- local streak = parent.left.streak
            -- if streak then
            --     print(streak)
            --     _:SetScroll(w * (streak - 1))
            -- else
            --     _:SetScroll(0)
            -- end
        end

        function scroll:PaintOver()
            paint.endPanel(false, true)
        end

        for i = 1, 25 - bombs do
            local panel = scroll:Add('Panel')
            local cf = calcCf(bombs, i)
            panel:Dock(LEFT)
            panel:SetWide(hh(163))

            local activeText = HexToColor('000000'):WithAlpha(1)
            function panel.Paint(_, w, h)
                local isActive = self:GetParent().left.streak == i
                local out = hh(143)

                RNDX.DrawOutlined(h / 2, 0, 0, out, h, color_white:WithAlpha(0.2), 1)
                if isActive then
                    RNDX.Draw(h / 2, 0, 0, out, h, HexToColor('AAEA59'))
                end

                draw.SimpleText('X ' .. cf, 'donate.bold.18', ww(28), hh(25),
                    isActive and activeText or color_white:WithAlpha(0.2), TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)

                draw.SimpleText(i .. ' Попадание', 'donate.bold.14', ww(28), hh(43),
                    isActive and activeText or color_white:WithAlpha(0.05),
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                if i != 25 - bombs then
                    surface.SetDrawColor(color_white:WithAlpha(0.1))
                    surface.DrawLine(out, h / 2, w, h / 2)
                end
            end

            scroll:AddPanel(panel)
        end
    end
end

function streak:SetScroll(streak)
    local scroll = self.scroll
    local w = ww(163)
    if streak then
        scroll:SetScroll(w * (streak - 1))
    else
        scroll:SetScroll(0)
    end
end

function streak:Paint(w, h)
    surface.SetDrawColor(255, 255, 255, 3)
    surface.DrawLine(0, 0, w, 0)
    surface.SetDrawColor(150, 150, 150, 1)
    surface.DrawRect(0, 0, w, h)
end

vgui.Register('donate.miner.streak', streak, 'Panel')

