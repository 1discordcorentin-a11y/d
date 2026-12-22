-- oink.industries
-- lua source: addons/donate_menu/lua/donate/frames/cl_payment.lua
local cfg = donate.config

local a = {}

function a:Init()
    self:DockMargin(0, hh(48), 0, 0)

    self.content = self:Add('donate.background')
    self:DockPadding(ww(572 + 96), 0, ww(572 + 96), 0)
    self:SetVisible(false)

    local content = self.content
    do
        content.bonuses = {
            { 500,   10 },
            { 1000,  20 },
            { 2500,  30 },
            { 5000,  40 },
            { 10000, 50 }

        }

        content.getActiveBonus = function()
            local bonuses = content.bonuses
            local sum = tonumber(content.inputs.left:GetValue()) or 0
            for i = #bonuses, 1, -1 do
                if sum / bonuses[i][1] >= 1 then
                    return bonuses[i][1], bonuses[i][2]
                end
            end
            return 0
        end

        content:Dock(TOP)
        content:DockPadding(ww(36), hh(36), ww(36), hh(36))
        content:SetTall(hh(571))

        content.banks = content:Add('Panel')
        content.banks:Dock(TOP)
        content.banks:SetTall(hh(160))


        local function CreateBank(id, icon, text)
            local btn = content.banks:Add('donate.button.bank')
            btn:Setup(id, icon, text)

            return btn
        end

        local tbank = CreateBank('tbank', cfg.mats.tbank, 'Банковские карты,\nT-Pay, SberPay и СБП')
        tbank:GetParent().active = tbank
        local gmdonate = CreateBank('igs', cfg.mats.gmdonate, 'Телефон, иностранные\nкарты, крипта, скины')

        content.text = content:Add('Panel')
        content.text:Dock(TOP)
        content.text:DockMargin(0, hh(31), 0, hh(10))
        content.text:SetTall(hh(20))
        function content.text:Paint(w, h)
            draw.SimpleText('Пополнишь', 'donate.regular.20', 0, h / 2, cfg.clrs.passive, TEXT_ALIGN_LEFT,
                TEXT_ALIGN_CENTER)
            draw.SimpleText('Получишь', 'donate.regular.20', ww(274), h / 2, cfg.clrs.passive, TEXT_ALIGN_LEFT,
                TEXT_ALIGN_CENTER)
        end

        content.inputs = content:Add('Panel')
        content.inputs:Dock(TOP)
        content.inputs:SetTall(hh(72))

        content.inputs.left = content.inputs:Add('donate.textentry')
        local left = content.inputs.left
        do
            left.show_icon = false
            left.custom_back = cfg.mats.input
            left:SetPlaceholderText('Сумма (от 50р)')
            left:Dock(LEFT)
            left:SetNumeric(true)
            left:SetWide(ww(238))
        end

        content.inputs.right = content.inputs:Add('Panel')
        local right = content.inputs.right
        do
            right:Dock(RIGHT)
            right:SetWide(ww(238))

            right.bonus = right:Add('donate.bonus')
            right.bonus:Dock(RIGHT)
            right.bonus:DockMargin(0, hh(18), ww(18), hh(18))

            function right:GetCF()
                /*
                    Тут надо вернуть бонус текущий при пополнении
                */

                return 2
            end

            function right:Paint(w, h)
                local add = 0
                local _, percent = content.getActiveBonus()

                local cur = left:GetValue()
                cur = tonumber(cur == '' and 0 or cur) or 0

                -- and LocalPlayer():GetNetVar('GmodRPPlus')
                if percent ~= nil then
                    add = cur * (percent / 100)
                end

                local final = math.Round((cur * self:GetCF()) + add)

                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(cfg.mats.input)
                surface.DrawTexturedRectUV(0, 0, w, h, 1, 0, 0, 1)

                draw.SimpleText('₽', 'donate.bold.20', ww(42), h / 2, cfg.clrs.passive, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
                draw.SimpleText(final, 'donate.bold.20', ww(76), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end


        function content.inputs:Paint(w, h)
            local _w, _h = ww(42), hh(42)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(cfg.mats.convert)
            surface.DrawTexturedRect(w / 2 - _w / 2, h / 2 - _h / 2, _w, _h)
        end

        content.replenish = content:Add('DButton')
        content.replenish:Dock(BOTTOM)
        content.replenish:SetTall(hh(72))
        content.replenish:DockMargin(0, hh(48), 0, 0)
        content.replenish:SetText('')

        function content.replenish.DoClick(_)
            if not IGS.IsConfigured() then
                Derma_Message('Донат/соцбонусы ещё не подключены', 'Пополнение недоступно', 'Хорошо')
                return
            end
            local active = content.banks.active
            if not IsValid(active) then
                return
            end

            local id = active.id
            if id == nil then
                return
            end

            local wantSum = content.inputs.left:GetValue() or 0
            if wantSum == nil then
                Derma_Message('Указана некорректная сумма пополнения', 'Ошибка', 'Хорошо')
                return
            end

            wantSum = tonumber(wantSum)
            if wantSum == nil then
                Derma_Message('Указана некорректная сумма пополнения', 'Ошибка', 'Хорошо')
                return
            end

            wantSum = math.Truncate(wantSum, 2)
            if wantSum == nil then
                Derma_Message('Указана некорректная сумма пополнения', 'Ошибка', 'Хорошо')
                return
            end

            local wantMoney = wantSum or 0
            if wantMoney <= 0 then
                Derma_Message('Указана некорректная сумма пополнения', 'Ошибка', 'Хорошо')
                return
            end

            if id == 'igs' then
                local minSum = IGS.GetMinCharge()

                if wantMoney == nil then
                    Derma_Message('Указана некорректная сумма пополнения', 'Ошибка', 'Хорошо')
                    return
                elseif wantMoney < minSum then
                    Derma_Message(string.format('Минимальная сумма пополнения - %s₽', minSum), 'Ошибка', 'Хорошо')
                    return
                end

                IGS.GetPaymentURL(wantMoney, function(url)
                    gui.OpenURL(url, 'Процедура пополнения счета')
                end)
            elseif id == 'tbank' then
                local email = string.Trim(content.email:GetValue())
                cookie.Set('tinkoff_email', email)

                net.Start('Tinkoff_Pay')
                net.WriteUInt(wantMoney, 20)
                net.WriteString(email)
                net.WriteBool(false)
                net.SendToServer()
            end
        end

        function content.replenish:Paint(w, h)
            self.clr = self.clr or cfg.clrs.donate
            self.clr = self.clr:Lerp(self:IsHovered() and HexToColor('A5FF31') or cfg.clrs.donate, FrameTime() * 8)

            surface.Mask(function()
                RNDX.Draw(h / 2, 0, 0, w, h, self.clr, RNDX.SHAPE_CIRCLE)
            end, function()
                RNDX.DrawShadows(h, w / 1.3, -w / 4, w, w, color_white:WithAlpha(0.5), 40, 200, RNDX
                    .SHAPE_CIRCLE)
            end)

            draw.SimpleText('Пополнить', 'donate.bold.24', w / 2, h / 2, color_black:WithAlpha(0.92), TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER)
        end

        content.email = content:Add('donate.textentry')
        content.email:SetPlaceholderText('Электронная почта')
        content.email:Dock(BOTTOM)
        content.email:SetTall(hh(72))
        content.email.icon = cfg.mats.email
        content.email.show_icon = true

        local saved = cookie.GetString('tinkoff_email')
        if saved ~= nil then
            content.email:SetValue(saved)
        end
    end

    self.info = self:Add('donate.background')

    local info = self.info
    do
        info:Dock(TOP)
        info:SetTall(hh(114))
        info:DockMargin(0, hh(20), 0, hh(20))

        info.content = info:Add('Panel')
        info.content:Dock(FILL)

        local dark_orange, orange = HexToColor('EAC159'), HexToColor('F6DF7E')

        function info.content:Paint(w, h)
            local _w, _h = hh(36), hh(36)
            paint.startPanel(self)
            paint.rects.drawRect(ww(47), h / 2 - _h / 2, _w, _h, { dark_orange, orange, dark_orange, dark_orange },
                cfg.mats.fire)
            paint.endPanel()

            draw.SimpleText('Огромный бонус при пополнении! Чем выше пополняешь -', 'donate.regular.16',
                ww(107), hh(29), cfg.clrs.passive, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText('тем больше получаешь! Ты можешь получить бесплатно', 'donate.regular.16',
                ww(107), hh(48), cfg.clrs.passive, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText('до 50% кэшбека за пополнение!', 'donate.regular.16', ww(107), hh(67), cfg.clrs.passive,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    self.bonus = self:Add('Panel')

    local bonus = self.bonus
    do
        bonus:Dock(TOP)
        bonus:SetTall(hh(128))

        local scroll = bonus:Add('donate.horizontal_scroller')

        function scroll:Paint(w, h)
            local x, y = self:LocalToScreen(0, 0)
            paint.startPanel(self, false, true)
        end

        function scroll:PaintOver()
            paint.endPanel(false, true)
        end

        scroll:Dock(FILL)
        scroll:SetOverlap(ww(13))

        local bonuses = content.bonuses
        for k, v in ipairs(bonuses) do
            local item = vgui.Create('DPanel')
            item:SetSize(ww(208), hh(128))

            function item:Paint(w, h)
                local active = content.getActiveBonus()

                local index = 0
                for i = 1, #bonuses do
                    if bonuses[i][1] == active then index = i end
                end

                if (scroll.index or 1) != index then
                    scroll.index = index
                    scroll:SetScroll(self:GetWide() * (index - 3))
                end

                local w_ = ww(186)
                local x, y = self:LocalToScreen(0, 0)
                -- paint.startPanel(self, false, true)

                -- paint.rects.drawRect(x, y, w_, h,
                --     k == index and { cfg.clrs.donate, HexColor('C9FF85'), HexColor('C9FF85'), cfg.clrs.donate } or
                --     cfg.clrs.tab_back, k == 1 and cfg.mats.first_bonus_back or cfg.mats.bonus_back)

                local backMat = k == 1 and cfg.mats.first_bonus_back or cfg.mats.bonus_back
                if k == index then
                    paint.rects.drawRect(x, y, w_, h,
                        { cfg.clrs.donate, HexToColor('C9FF85'), HexToColor('C9FF85'), cfg.clrs.donate }, backMat)
                else
                    RNDX.DrawMaterial(0, 0, 0, w_, h, cfg.clrs.tab_border,
                        backMat)
                    RNDX.DrawMaterial(0, 1, 1, w_ - 2, h - 2, cfg.clrs.tab_back,
                        backMat)
                end

                paint.circles.drawCircle(ww(190) + x, h / 2 + y, hh(18), hh(18),
                    index > k and { cfg.clrs.donate, HexToColor('C9FF85') } or cfg.clrs.tab_back)
                local _w, _h = hh(15), hh(12)


                local mat
                if index > k then
                    mat = cfg.mats.success
                else
                    _w, _h = ww(7), hh(12)
                    mat = cfg.mats.right
                end
                paint.rects.drawRect(ww(190) + x - _w / 2, h / 2 + y - _h / 2, _w, _h,
                    index > k and HexToColor('2F4119') or color_white, mat)

                -- paint.endPanel(false, true)
                draw.SimpleText('+' .. v[2] .. '%', 'donate.bold.50', w_, 0,
                    HexToColor(index == k and '2F4119' or 'AAEA59'):WithAlpha(index == k and 0.5 or 0.1),
                    TEXT_ALIGN_RIGHT,
                    TEXT_ALIGN_TOP)

                local x = draw.SimpleText('от ' .. v[1], 'donate.bold.18', ww(24), hh(94),
                    index == k and HexToColor('2F2200') or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText('RUB', 'donate.bold.18', ww(27) + x, hh(94),
                    index == k and HexToColor('2F2200'):WithAlpha(0.5) or cfg.clrs.passive, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_TOP)
            end

            scroll:AddPanel(item)
        end
    end
end

function a:Setup(name, class)

end

function a:CreateAnim()
    local a, b, c, d = self:GetDockMargin()
    local anim = self:NewAnimation(0.3, 0, 0.3, function()

    end)

    self:SetVisible(true)

    -- timer.Simple(0.1, function() self:SetVisible(true) end)
    anim.Think = function(_, _, frac)
        if ! self:IsVisible() then self:SetVisible(true) end
        self:DockMargin(a, b + hh(1080) * (1 - frac), c, d)
    end
end

function a:CloseAnim(func)
    self:Remove()
    func()
end

vgui.Register('donate.pages.payment', a, 'EditablePanel')


-- ===================================== PANELS =====================================


// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ BANKS ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


local bank = {}

function bank:Init()
    self:Dock(LEFT)
    self:DockMargin(0, 0, ww(10), 0)
    self:SetWide(ww(251))

    self.btn = self:Add('DButton')
    local btn = self.btn
    do
        btn:SetText('')
        btn:Dock(TOP)
        btn:SetTall(hh(162))

        function btn.Paint(_, w, h)
            surface.Mask(function()
                RNDX.Draw(hh(16), 0, 0, w, h, cfg.clrs.tab_back_hover)
                RNDX.DrawOutlined(hh(16), 0, 0, w, h, cfg.clrs.tab_border, 1)
            end, function()
                if self:GetParent().active == self then
                    local _w, _h = ww(8), hh(7)

                    local size = hh(18)
                    local x, y = w - size * 2, h - size * 2
                    RNDX.DrawShadows(size / 2, x, y, size, size, cfg.clrs.donate, 60, 220, RNDX.SHAPE_CIRCLE)

                    RNDX.Draw(size / 2, x, y, size, size, cfg.clrs.donate, RNDX.SHAPE_CIRCLE)
                    RNDX.DrawMaterial(
                        0, x + size / 4, y + size / 4, size / 2, size / 2,
                        HexToColor('2F4119'), cfg.mats.success
                    )
                end

                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(self.icon or Material(''))
                surface.DrawTexturedRect(0, -hh(32), w, h)
            end)
        end

        function btn.DoClick()
            if self.DoClick then self:DoClick() end
        end
    end


    self.info = self:Add('Panel')
    self.info:SetMouseInputEnabled(false)

    function self.info.Paint(_, w, h)
        if ! self.text then return end
        surface.SetFont('donate.regular.16')
        local x, y = w / 2, h / 2 - hh(8)
        for i = 1, #self.text do
            local f_w, f_h = surface.GetTextSize(self.text[i])
            draw.SimpleText(self.text[i], 'donate.regular.16', x, y, cfg.clrs.passive, TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER)
            y = f_h + y + hh(5)
        end
    end
end

function bank:PerformLayout(w, h)
    self.info:SetSize(w, hh(60))
    self.info:SetPos(0, h - hh(60))
    self:SetTall(hh(160))
end

function bank:DoClick()
    self:GetParent().active = self
    /*
        Дальше можно реализовать логику распознование способа оплаты
    */
end

function bank:Paint(w, h)
    -- draw.RoundedBox(0, 0, 0, w, h, color_white)
end

function bank:Setup(id, icon, text)
    self.id = id
    self.icon = icon
    self.text = string.Split(text, '\n')
end

vgui.Register('donate.button.bank', bank, 'Panel')


// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ BASE ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


local base = {}

function base:Init()

end

function base:Paint(w, h)
    paint.startPanel(self)
    paint.outlines.drawOutline(hh(16), 0, 0, w, h, cfg.clrs.tab_border, nil, 1)
    paint.roundedBoxes.roundedBox(hh(16), 0, 0, w, h, cfg.clrs.tab_back)
    paint.endPanel()
end

vgui.Register('donate.background', base, 'EditablePanel')

