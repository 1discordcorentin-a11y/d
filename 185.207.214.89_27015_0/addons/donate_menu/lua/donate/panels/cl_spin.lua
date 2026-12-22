-- oink.industries
-- lua source: addons/donate_menu/lua/donate/panels/cl_spin.lua
local cfg                      = donate.config
local mats                     = cfg.mats

---@class donate.spin.wheel:Panel
local wheel                    = {}

local BASE_ITEM_W, BASE_ITEM_H = 243, 215

function wheel:Init()
    self.preview   = true
    self.mode      = 'rare'
    self.segments  = 24
    self.baseAngle = 0
    self.itemMat   = WebMaterial("donate/spin/item.png", "smooth")

    local size     = math.min(ww(1728), hh(1728))
    self:SetSize(size, size)

    self.angle = -15
    self.section = 1
end

function wheel:PerformLayout(w, h)
    self:CenterHorizontal()
    -- self:SetY(self:GetParent():GetTall() - h)
    -- self:GetParent():GetTall() - h
end

local function toNormal(angle)
    local i = math.floor(angle / 360)
    if i >= 1 then
        angle = angle - 360 * i
    end
    return angle == 0 and 359 or angle
end

local function toNormalIndex(index)
    return index > 23 and index - 24 or index
end

local easeFunclist = {
    math.ease.OutBounce,
    math.ease.InOutBounce,
    math.ease.InOutBack,
    math.ease.InOutQuad,
    math.ease.OutBack,
    math.ease.InOutCubic,
    math.ease.InQuad
}

function wheel:SpinTo(index)
    self.correction = self.correction or 0
    self.isSpinning = true

    local N = self.segments
    local baseAngle = self.angle or 0
    local section = self.section
    local sec = 360 / N

    local isFast = false
    local length = isFast and 1 or 6
    local scaleTurnover = isFast and 1 or 0.6
    scaleTurnover = 1

    local easeFunc = easeFunclist[math.random(1, #easeFunclist)]
    local ease = isFast and 0.5 or 0.5

    local function func()
        self.preview = false
        local anim = self:NewAnimation(length, 0, ease, function()
            self.isSpinning = false
            timer.Simple(2, function()
                if not IsValid(self) then return end
                self:GetParent().play:PrepareSpin()
            end)
        end)

        local needSpinSections = N - section + index
        local turnover = math.random(4, 6) * scaleTurnover

        local needSpinAngles = -needSpinSections * sec + math.Round(turnover) * 360 - self.correction

        self.correction = math.Round(math.random(-sec / 2 + 4, sec / 2 - 4))
        needSpinAngles = needSpinAngles + self.correction

        self.section = index

        anim.Think = function(_, _, frac)
            self.angle = baseAngle + needSpinAngles * easeFunc(frac)
        end

        surface.PlaySound('donate/spin-music.wav')
    end
    if self.preview then
        self.preview = false

        local needSpinSections = N - section + 1
        local needSpinAngles = -needSpinSections * sec

        self.correction = 0

        local anim = self:NewAnimation(2, 0, 0.5, function()
            func()
        end)
        anim.Think = function(_, _, frac)
            self.angle = baseAngle + needSpinAngles * math.ease.OutCirc(frac)
        end
        return
    end
    func()
end

function wheel:Paint(w, h)
    local angle = self.angle

    local N = self.segments or 24
    if N <= 0 then return end

    local W, H = BASE_ITEM_W, BASE_ITEM_H
    local cx = w / 4
    local cy = h / 3.7

    local stepRad = (2 * math.pi) / N
    local margin = 0

    local Rout = math.min(cx, w - cx, cy, h - cy)
    if Rout <= 0 then return end

    local s_radial = (2 * (Rout - margin)) / H
    local s_tangential = (Rout * stepRad) / (W + (H * stepRad * 0.5))
    local s = math.max(0, math.min(s_radial, s_tangential))

    local drawW = W * s
    local drawH = H * s
    local R = Rout - drawH * 0.5

    local baseAngle = (self.baseAngle or 0) + (360 / N) * 0.5 - 90

    local m = Matrix()
    local itemMat = self.itemMat

    local tm = Matrix()

    for i = 1, N do
        local item = donate.spins.chances[self.mode][i]
        local clr = donate.spins.colors[item] or color_white

        local aDeg = baseAngle + (360 / N) * (i - 1)
        if self.preview then
            aDeg = aDeg + RealTime() * 10 // прокрут
        end

        aDeg = aDeg + angle

        local aRad = math.rad(aDeg)
        local x = cx + math.cos(aRad) * R
        local y = cy + math.sin(aRad) * R
        local faceRot = aDeg + 90

        local sc = 2.2
        local drawW = drawW * sc
        local drawH = drawH * sc
        m:Identity()
        m:Translate(Vector(x * sc, y * sc, 0))
        m:Rotate(Angle(0, faceRot, 0))

        m:Translate(Vector(-drawW * 0.5, -drawH * 0.5, 0))

        cam.PushModelMatrix(m)

        RNDX.DrawMaterial(0, 0, 0, drawW, drawH, clr, itemMat)

        cam.PopModelMatrix()

        tm:Identity()
        tm:Translate(Vector(x * sc, y * sc, 0))
        tm:Rotate(Angle(0, faceRot, 0))
        tm:Translate(Vector(-drawW * 0.5, -drawH * 0.5, 0))
        tm:Rotate(Angle(0, 6, 0))
        cam.PushModelMatrix(tm)
        local text = item == 0 and '' or 'X' .. item
        -- .. ' ' .. i
        draw.SimpleText(text, 'donate.bold.36',
            drawW / 1.75, drawH / 2.65, color_white:WithAlpha(0.5),
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
    end
end

vgui.Register('donate.spin.wheel', wheel, 'Panel')

local CONFIG_TABLE = donate.spins.mods

---@class donate.spin.mod:Panel
local mod = {}

function mod:Init()
    self:Dock(LEFT)
    self:SetWide(ww(377))
    self:DockMargin(0, 0, ww(30), 0)
    self:SetText('')

    self.wheel = self:GetParent():GetParent().wheel
end

function mod:SetRarity(rarity)
    self.rarity = rarity
    self.tbl = CONFIG_TABLE[rarity]
end

function mod:DoClick()
    if self.wheel.isSpinning then return end
    local price = self.tbl.price
    self:GetParent():GetParent().wheel.mode = self.rarity or 'rare'
    local input = self:GetParent():GetParent().play.dep.input
    input:SetValue(price)
    input.minBet = price
end

local backColor = HexToColor('121212')
local coinMat = WebMaterial('donate/wheel/coin.png', 'smooth')

function mod:Paint(w, h)
    self:SetCursor(self.wheel.isSpinning and 'no' or 'hand')

    local tbl = self.tbl or {}
    local clr = tbl.clr
    local clr2 = clr:WithAlpha(0)
    local shape = RNDX.SHAPE_FIGMA + RNDX.NO_BL + RNDX.NO_BR
    local radius = hh(16)

    local isActive = self:GetParent():GetParent().wheel.mode == self.rarity

    surface.Mask(function()
        RNDX.Draw(radius, 0, 0, w, h, backColor, shape)
    end, function()
        local x, y = 0, 0

        x = x + ww(16)
        y = y + hh(20)
        local tw, th = draw.SimpleText(tbl.text, 'donate.bold.32', x, y, clr,
            TEXT_ALIGN_LEFT,
            TEXT_ALIGN_TOP)
        local size = hh(174)
        RNDX.DrawMaterial(0, ww(215), hh(8), size, size, color_white:WithAlpha(0.03), coinMat)
        local gradColor = clr:WithAlpha(0.2)
        RNDX.DrawGradient(self, 0, 0, 0, w, h, { gradColor:WithAlpha(0.4), clr2, clr2, gradColor })
        RNDX.DrawGradient(self, 0, 0, 0, w, h, { clr2, gradColor, gradColor:WithAlpha(0.1), clr2 })

        if isActive then
            local size = hh(18)
            local x, y = ww(343), hh(94)
            RNDX.DrawShadows(size / 2, x, y, size, size, cfg.clrs.donate, 60, 220, RNDX.SHAPE_CIRCLE)

            RNDX.Draw(size / 2, x, y, size, size, cfg.clrs.donate, RNDX.SHAPE_CIRCLE)
            RNDX.DrawMaterial(
                0, x + size / 4 + 1, y + size / 4, size / 2, size / 2,
                HexToColor('2F4119'), cfg.mats.success
            )
        end

        tw = draw.SimpleText('прокрут от ' .. tbl.price, 'donate.bold.16', ww(16), hh(92), color_white, TEXT_ALIGN_LEFT,
            TEXT_ALIGN_TOP)
        draw.SimpleText('RUB', 'donate.bold.16', ww(22) + tw, hh(92), color_white:WithAlpha(0.25), TEXT_ALIGN_LEFT,
            TEXT_ALIGN_TOP)
        RNDX.DrawOutlined(radius, 0, 0, w, h, color_white:WithAlpha(0.05), 1, shape)
    end)
end

vgui.Register('donate.spin.mod', mod, 'DButton')

local golden = HexToColor('EAC159')

---@class donate.spin.play:Panel
local play = {}

function play:Init()
    local wheel = self:GetParent().wheel
    self.wheel = wheel

    self:SetWide(ww(622))

    local top = self:Add('Panel')
    do
        top:SetTall(hh(114))
        top:Dock(TOP)
        self.top = top
    end

    local info = self:Add('DPanel')
    do
        info:Dock(TOP)
        info:DockMargin(0, hh(30), 0, hh(30))

        function info:Paint(w, h)
            local _, h = draw.SimpleText('Сумма ставки', 'donate.bold.18', w / 2, h / 2, color_white:WithAlpha(0.5),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            self:SetTall(h)
        end

        self.info = info
    end
    local dep = self:Add('Panel')
    do
        dep:SetTall(hh(66))
        dep:Dock(TOP)
        local input = dep:Add('donate.textentry')
        do
            input.minBet = CONFIG_TABLE.rare.price
            input:SetSize(ww(318), hh(66))
            input:SetValue(50)
            input:SetPlaceholderText('Сумма ставки')
            input:SetNumeric(true)
            input.show_icon = false
            input:DockMargin(ww(10), 0, ww(10), 0)
            input.entry.OnLoseFocus = function(s)
                local p = s:GetParent()
                if tonumber(s:GetText()) < p.minBet then
                    s:SetText(p.minBet)
                end
            end
            dep.input = input
            function input:PerformLayout()
                input:Center()
            end
        end

        self.dep = dep
    end


    local controlPanel = self:Add('Panel')
    do
        controlPanel:SetTall(hh(81))
        controlPanel:Dock(TOP)

        function controlPanel.PerformLayout(s)
            local margin = (self:GetWide() - ww(320)) / 2
            s:DockMargin(margin, hh(40), margin, 0)
        end

        function controlPanel:Paint(w, h)
            draw.SimpleText('Автоспин', 'donate.bold.18', w - ww(50), hh(5), color_white:WithAlpha(0.5),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        local play = controlPanel:Add('DButton')
        do
            play:Dock(LEFT)
            play:SetText('')
            play:SetWide(ww(200))

            local textColor = HexToColor('171313')
            local backColor = HexToColor('1F1D18')
            function play.Paint(s, w, h)
                local frac = FrameTime() * 12
                local isSpinning = wheel.isSpinning
                local autoSpin = self.autoSpin
                local blocked = isSpinning or autoSpin
                local text = autoSpin and 'Автоспин' or 'Играть'
                text = isSpinning and 'Крутим...' or text

                s.backColor = (s.backColor or golden):Lerp(blocked and backColor or golden, frac)
                s.textColor = (s.textColor or HexToColor('413619')):Lerp(
                    blocked and textColor or HexToColor('413619'),
                    frac)

                s:SetCursor(blocked and 'no' or 'hand')
                RNDX.Draw(h / 2, 0, 0, w, h, s.backColor, RNDX.SHAPE_CIRCLE)
                draw.SimpleText(text, 'donate.bold.32', w / 2, h / 2, s.textColor,
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_CENTER)
            end

            function play.DoClick()
                local val = self.dep.input:GetValue()
                if val == '' or wheel.isSpinning or self.isSpinning then return end
                wheel.isSpinning = true
                self.prize = nil
                net.Start('donate.spin')

                net.WriteUInt(tonumber(val), 16)
                net.WriteString(wheel.mode)
                net.SendToServer()
            end

            controlPanel.play = play
        end

        local switcher = controlPanel:Add('donate.inventory.switcher')
        do
            local pw = ww(320)
            function switcher:PerformLayout(w, h)
                print(pw, p)
                self:SetPos(pw - w * 1.22, self:GetParent():GetTall() - h - hh(5))
            end

            function switcher.OnSwitch(s)
                if self.wheel.isSpinning and s.enable then
                    print('123')
                    return s:Switch()
                end
                local isEnable = s.enable
                self.autoSpin = isEnable

                if self.autoSpin then
                    self:PrepareSpin()
                end
            end

            self.switcher = switcher
            controlPanel.switcher = switcher
        end

        self.controlPanel = controlPanel
    end

    net.Receive('donate.spin', function()
        if not IsValid(self) or not IsValid(wheel) then return end
        local index = net.ReadUInt(5)
        local bet = net.ReadUInt(18)
        local spinType = net.ReadString()

        self.winCf = donate.spins.chances[spinType][index]
        self.prize = bet * self.winCf
        self.bet = bet

        wheel:SpinTo(index)
    end)
end

function play:PerformLayout()
    self:SizeToChildren(false, true)
    self:CenterHorizontal()
    self:SetY(hh(396))
end

function play:PrepareSpin()
    if not self.autoSpin then return end

    for i = 1, 4 do
        print(i)
        timer.Simple(1 * (i - 1), function()
            if IsValid(self) and self.autoSpin then
                if i == 4 then
                    self.toSpin = nil
                    self.controlPanel.play:DoClick()
                else
                    self.toSpin = 4 - i
                end
            end
        end)
    end
end

local clrsTable = {
    [3] = cfg.clrs.donate,
    [2] = HexToColor('EAC159'),
    [1] = cfg.clrs.red
}

function play:Paint(w, h)
    local isSpinning = self.wheel.isSpinning
    local prize = self.prize
    local bet = self.bet
    local winCf = self.winCf


    if self.autoSpin and self.toSpin and self.toSpin != 0 and not isSpinning then
        draw.SimpleText(self.toSpin, 'donate.bold.88', w / 2, 0, clrsTable[self.toSpin], TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
        return
    end

    self.alpha = Lerp(FrameTime() * 8, self.alpha or 0, (isSpinning or (not isSpinning and prize)) and 1 or 0)

    local alpha = self.alpha
    if self.prize and not isSpinning then
        -- local message = prize == 0 and 'Вы проиграли ' or 'Вы выиграли '
        local message = winCf == 1 and 'Вы сохранили ' or winCf < 1 and 'Вы проиграли ' or 'Вы выиграли '

        message = message .. (prize == 0 and self.bet or winCf < 1 and ((1 - winCf) * bet) or prize)


        local _, th = draw.SimpleText('x' .. winCf, 'donate.bold.88', w / 2, 0, donate.spins.colors[winCf] or color_white,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
        draw.SimpleText(message .. '₽', 'donate.bold.28', w / 2, th + hh(8),
            color_white:WithAlpha(alpha),
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
    elseif isSpinning then
        local _, th = draw.SimpleText('...', 'donate.bold.88', w / 2, 0, color_white:WithAlpha(alpha), TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
    end
end

vgui.Register('donate.spin.play', play, 'Panel')

