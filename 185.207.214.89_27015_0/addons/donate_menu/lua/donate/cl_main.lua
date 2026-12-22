-- oink.industries
-- lua source: addons/donate_menu/lua/donate/cl_main.lua
local a = {}

local cfg = donate.config

function a:Init()
    self:SetSize(ScrW(), ScrH())
    self:Center()
    self:MakePopup()

    self.header = self:Add('Panel')

    local header = self.header
    do
        header:DockMargin(ww(96), 0, ww(96), 0)
        header:Dock(TOP)
        header:SetTall(hh(66))

        header.closeTab = header:Add('donate.base')
        header.closeTab:Dock(LEFT)
        header.closeTab:SetWide(ww(119))

        header.closeTab.close = header.closeTab:Add('DButton')
        local close = header.closeTab.close
        do
            close:SetText('')
            close:Dock(LEFT)
            close:SetWide(ww(38))

            close.DoClick = function()
                donate.frame:Remove()
            end
            local clr = HexToColor('FF3939')
            function close:Paint(w, h)
                local frac = FrameTime() * 8
                local isHovered = self:IsHovered()

                self.alpha = Lerp(frac, (self.alpha or 0), isHovered and 0.125 or 0)

                self.clr2 = (self.clr2 or cfg.clrs.none):Lerp(
                    isHovered and HexToColor('c67d7d') or cfg.clrs.passive, frac)
                RNDX.Draw(h / 2, 0, 0, w, h, color_white:WithAlpha(self.alpha), RNDX.SHAPE_CIRCLE)

                surface.SetDrawColor(self.clr2)
                surface.SetMaterial(cfg.mats.close)
                local _w, _h = ww(18), hh(18)

                surface.DrawTexturedRect(w / 2 - _w / 2, h / 2 - _h / 2, _w, _h)


                -- paint.startPanel(self)
                -- paint.circles.drawCircle(w / 2, h / 2, w / 2, h / 2, self.clr)
                -- paint.endPanel()
                RNDX.Draw(h / 2, 0, 0, w, h, clr:WithAlpha(self.alpha), RNDX.SHAPE_CIRCLE)
            end
        end

        header.closeTab.inventory = header.closeTab:Add('DButton')
        local inventory = header.closeTab.inventory
        do
            inventory:SetText('')
            inventory:Dock(RIGHT)
            inventory:SetWide(ww(38))

            inventory.DoClick = function()
                // смена вкладки на инвентарь
                if IsValid(self.content) then self.content:Remove() end
                net.Start('donate.request.gos')
                net.SendToServer()
                if not file.Exists("first_join", "DATA") then
                    file.CreateDir("first_join")
                end
                local serverID = donate.miner.GetServerID()
                local filePath = "first_join/" .. serverID .. ".txt"
                local isfirst = false
                if not file.Exists(filePath, "DATA") then
                    isfirst = true
                end
                header.active = inventory

                IGS.GetInventory(function(data)
                    local builded_data = {}
                    --PrintTable(data)
                    for i = 1, #data do
                        v = data[i]
                        builded_data[v.id] = v
                    end
                    --PrintTable(IGS.PlayerPurchases(LocalPlayer()))
                    local allow_db = LocalPlayer():GetNetVar('igs_gos') or {}
                    for k, v in pairs(IGS:GetItems()) do
                        local is_activated = LocalPlayer():HasPurchase(v.uid)
                        --print(is_activated)
                        if is_activated and v.swep then
                            --v.activated = LocalPlayer():GetNWBool("igs.gos." .. v.id)
                            v.activated = allow_db[v.uid] and true or false
                            if isfirst and not v.activated then
                                net.Start("IGS.GiveOnSpawnWep")
                                net.WriteIGSItem(v)
                                net.WriteBool(true)
                                net.SendToServer()
                                v.activated = true
                                file.Write(filePath, v.uid .. "\n")
                            end
                            print(v.uid, v.id, v.activated)
                            data[#data + 1] = {
                                id = v.id,
                                item = v
                            }
                        end
                    end
                    --PrintTable(builded_data)
                    if not IsValid(header) or not IsValid(header.tabs) then return end
                    local f = header.tabs:SetTab('inventory', 'donate.pages.inventory')
                    f:UpdateList(builded_data)
                end)
            end

            function inventory:Paint(w, h)
                self.clr = (self.clr or cfg.clrs.none):Lerp(
                    header.active == self and color_white:WithAlpha(0.05) or
                    self:IsHovered() and color_white:WithAlpha(0.02) or
                    cfg.clrs.none, FrameTime() * 8)
                local clr = header.active == self and cfg.clrs.active_hover or cfg.clrs.passive

                paint.startPanel(self)
                paint.circles.drawCircle(w / 2, h / 2, w / 2, h / 2, self.clr)
                paint.endPanel()

                surface.SetDrawColor(clr)
                surface.SetMaterial(cfg.mats.inventory)
                local _w, _h = ww(18), hh(18)
                surface.DrawTexturedRect(w / 2 - _w / 2, h / 2 - _h / 2, _w, _h)
            end
        end

        header.minigames = header:Add('donate.minigames.switcher')
        header.minigames:SetVisible(GetGlobalBool('gmodrp_minigames_enabled', false))

        header.tabs = header:Add('donate.tabs')
        header.tabs:SetWide(ww(469))


        local btn = header.tabs:CreatePage('Привилегии', 'star', 'donate.page', true)
        header.tabs:GetParent().active = btn
        self.privileges = btn
        header.tabs:SetTab('Привилегии')
        local sale = self:Add('Panel')
        -- sale:SetMaterial(cfg.mats.active_back)
        sale:SetSize(ww(122), hh(122))
        sale:SetPos(ww(290), hh(27))
        sale:SetMouseInputEnabled(false)
        -- sale:SetRotation(-5)
        function sale:Paint(w, h)
            local clipping = DisableClipping(true)
            local angle = math.sin(RealTime() * 2.5) * 5
            local x, y = self:LocalToScreen(w / 2, hh(25))
            local center = Vector(x, y, 0)
            local m = Matrix()

            m:Translate(center)
            m:Rotate(Angle(0, angle, 0))
            m:Translate(-center)
            cam.PushModelMatrix(m)
                RNDX.Draw(hh(13), w / 2 - ww(59), hh(25) - hh(13), ww(118), hh(26), cfg.clrs.red, RNDX.SHAPE_CIRCLE)
                draw.SimpleText('-50% на всё', 'donate.bold.16', w / 2, hh(25), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.PopModelMatrix()
            DisableClipping(clipping)
        end

        header.tabs
            :CreatePage('Оружие', 'scope', 'donate.page')
            :CreatePage('Остальное', 'other', 'donate.page')

        header.tabs:DockMargin(ww(20), 0, 0, 0)

        header.linkTabs = header:Add('donate.tabs')
            :CreatePage('Кейсы', 'case', 'donate.page', nil, function()
                cmd.Run('case')
            end)
            :CreatePage('Крафт', 'craft', 'donate.page', nil, function()
                cmd.Run('crafts')
            end)
            :CreatePage('GMod Pass', 'gmodrp_pass', 'donate.page', nil, function()
                RunConsoleCommand('battlepass')
            end)

        if GetGlobalBool('gmodrp_minigames_enabled', false) then
            header.linkTabs:CreatePage('Мини-игры', 'minigames', 'donate.minigames.panel', nil, nil, Color(250, 194, 9))
        end

        header.linkTabs:SetWide(ww(556))

        header.balance = header:Add('donate.base')

        local balance = header.balance
        do
            balance:Dock(RIGHT)
            balance:DockPadding(ww(28), hh(12), ww(12), hh(12))


            function balance:UpdatePaint(w, h)
                local clr1 = cfg.clrs.donate:WithAlpha(0.2)
                local clr2 = clr1:WithAlpha(0)
                RNDX.DrawGradient(self, h / 2, 0, 0, w, h, { clr2, clr1, clr1, clr2 }, RNDX.SHAPE_CIRCLE)
            end

            balance.wallet = balance:Add('Panel')
            local wallet = balance.wallet
            do
                wallet:Dock(LEFT)

                wallet.num = wallet:Add('DButton')
                wallet.num:Dock(LEFT)
                wallet.num:SetTextColor(color_white)
                wallet.num:SetFont('donate.bold.24')

                wallet.num:SetText(math.Round(LocalPlayer():IGSFunds() or 0, 1))
                wallet.num:SizeToContentsX()

                function wallet.num:Think()
                    self:SetText(math.Round(LocalPlayer():IGSFunds() or 0, 1))
                    self:SizeToContentsX()
                end

                function wallet.num:Paint() end

                wallet.r = wallet:Add('DButton')
                wallet.r:Dock(LEFT)
                wallet.r:SetText('₽')
                wallet.r:SetFont('donate.bold.24')
                wallet.r:SizeToContentsX()
                wallet.r:DockMargin(ww(14), 0, 0, 0)
                wallet.r:SetTextColor(cfg.clrs.donate)
                function wallet.r:Paint() end
            end


            balance.buy = balance:Add('DButton')
            balance.buy:SetText('Пополнить')
            balance.buy:Dock(LEFT)
            balance.buy:SetFont('donate.bold.18')
            balance.buy:SizeToContentsX()
            balance.buy:SetColor(Color(0, 0, 0, 255))
            balance.buy:DockMargin(ww(24), 0, 0, 0)
            balance.buy:SetWide(ww(121))

            balance.buy.DoClick = function()
                header.tabs:SetTab('Пополнить', 'donate.pages.payment')
            end

            function balance.buy:Paint(w, h)
                surface.Mask(function()
                        RNDX.Draw(h / 2, 0, 0, w, h, cfg.clrs.donate, RNDX.SHAPE_CIRCLE)
                    end,
                    function()
                        RNDX.DrawShadows(h, w / 1.3, -w / 4, w, w, color_white:WithAlpha(0.5), 40, 100, RNDX
                            .SHAPE_CIRCLE)
                    end)
            end
        end

        header.bonus = header:Add('donate.bonus')
        header.bonus:Dock(RIGHT)
        header.bonus:DockMargin(0, hh(11), ww(22), hh(11))
    end
    self:DockPadding(0, hh(48), 0, 0)
end

function a:PerformLayout()
    self.header:SizeToChildren(true, false)
    self.header.balance.wallet:SizeToChildren(true, false)
    self.header.balance:SizeToChildren(true, false)
end

function a:Paint(w, h)
    paint.startPanel(self)
    local mat = paint.blur.getBlurMaterial()
    paint.rects.drawRect(0, 0, w, h, color_white, mat)
    paint.endPanel()

    RNDX.Draw(0, 0, 0, w, h, cfg.clrs.back)
    RNDX.DrawMaterial(0, 0, 0, w, h, color_white:WithAlpha(0.02), cfg.mats.back_img)
end

vgui.Register('donate.frame', a, 'EditablePanel')

hook.Add('Think', 'donate.replace', function()
    if (IGS == nil) or (IGS.UI == nil) then
        return
    end

    IGS.ShowUI = function()
        if IsValid(donate.frame) then
            donate.frame:Remove()
        end

        net.Start('donate.request.gos')
        net.SendToServer()
        IGS_RequestPurchases()

        donate.frame = vgui.Create('donate.frame')
    end

    IGS.HideUI = function()
        if IsValid(donate.frame) then
            donate.frame:Remove()
        end
    end

    IGS.UI = function()
        IGS.ShowUI()
    end

    IGS.CloseUI = IGS.HideUI

    IGS.GetUI = function()
        return nil
    end

    IGS.WIN.Deposit = function()
        IGS.ShowUI()
        timer.Simple(0, function()
            if IsValid(donate.frame) and IsValid(donate.frame.header) and IsValid(donate.frame.header.tabs) then
                donate.frame.header.tabs:SetTab('Пополнить', 'donate.pages.payment')
            end
        end)
    end
end)

-- if IsValid(donate.frame) then
--     donate.frame:Remove()
-- end
-- if IGS then
--     IGS.ShowUI()
-- end

hook.Add('PreRender', 'MD_Bind', function()
    if not input.IsKeyDown(KEY_ESCAPE) then
        return
    end

    local fr = donate.frame
    if IsValid(fr) then
        donate.frame:Remove()
        timer.Simple(0, function()
            gui.HideGameUI()
        end)
    end
end)

