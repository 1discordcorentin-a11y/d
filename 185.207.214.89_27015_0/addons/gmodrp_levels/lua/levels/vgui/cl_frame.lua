-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/vgui/cl_frame.lua
local config = LEVELS.config
local colors, materials = config.colors, config.materials

---@class Levels.ui.frame:Panel
local frame = {}

function frame:Init()
    self:SetSize(ww(1920), hh(1080))
    self:Center()
    self:MakePopup()

    self.header = self:Add('levels.header')

    self.list = self:Add('levels.list')

    self.awards = self:Add('levels.awards')

    self.claim = self:Add('DButton')
    local claim = self.claim
    do
        claim:SetTextColor(color_black:WithAlpha(1))
        claim:SetFont('donate.bold.16')
        claim:SetText('Получить награды')
        claim:SizeToContentsX(hh(32))
        claim:SizeToContentsY(hh(50))
        claim:CenterHorizontal()
        claim:SetY(hh(1080 - 42) - claim:GetTall())

        function claim:Paint(w, h)
            local clr = self:IsEnabled() and colors.accent or colors.border
            RNDX.Draw(h / 2, 0, 0, w, h, clr, RNDX.SHAPE_CIRCLE)
        end

        function claim.DoClick()
            local lvl = self.list.scroll.active_index
            local data = LocalPlayer():GetLevelData()
            local current = data.level or 0
            local claimed = data.claimed or 0

            if current < lvl then return end
            if claimed >= lvl then return end

            self:ShowPanel('levels.claim'):SetLevel(self.list.scroll.active_index)
        end

        function claim:Think()
            local list = self:GetParent().list
            if not IsValid(list) then return end

            local lvl = list.scroll.active_index
            local data = LocalPlayer():GetLevelData()
            local current = data.level or 0
            local claimed = data.claimed or 0
            --print(lvl)
            if current < lvl then
                self:SetText("В процессе")
                self:SetEnabled(false)
                self:SetTextColor(color_white:WithAlpha(0.7))
            else
                if claimed >= lvl then
                    self:SetText("Уже получено")
                    self:SetEnabled(false)
                    self:SetTextColor(color_white:WithAlpha(0.7))
                else
                    self:SetText("Получить награды")
                    self:SetEnabled(true)
                    self:SetTextColor(color_black:WithAlpha(1))
                end

                self:SizeToContentsX(hh(32))
            end
        end
    end
end

function frame:Paint(w, h)
    RNDX.Draw(0, 0, 0, w, h, nil, RNDX.BLUR)
    RNDX.Draw(0, 0, 0, w, h, color_black:WithAlpha(0.92))
end

function frame:Think()
    if input.IsKeyDown(KEY_ESCAPE) then
        self:Remove()
        timer.Simple(0, function()
            if IsValid(escapeVGUI) then
                closeESC()
            end
        end)
    end
end

function frame:ShowPanel(class)
    if IsValid(self.popup) then
        self.popup:Remove()
    end
    self.popup = self:Add('Panel')

    local popup = self.popup
    do
        popup:SetSize(ww(1920), hh(1080))

        local grad1, grad2 = colors.accent:WithAlpha(0.125), colors.accent:WithAlpha(0)
        function popup:Paint(w, h)
            RNDX.Draw(0, 0, 0, w, h, HexToColor('0A0A0A'):WithAlpha(0.9))
            local size = hh(h / 3.5)
            RNDX.DrawShadows(0, w / 2 - size / 2, -size / 2, size, size, colors.accent, size * 1.2, size * 5)
        end

        popup:SetAlpha(0)
        popup:AlphaTo(255, 0.3, 0)

        popup.close = popup:Add('DButton')
        local close = popup.close
        do
            close:SetText('')
            close:SetSize(hh(66), hh(66))
            close:SetPos(ww(1920 - 60) - hh(66), hh(48))
            local size = hh(18)
            function close:Paint(w, h)
                self.clr = (self.clr or colors.passive):Lerp(self:IsHovered() and color_white or colors.passive,
                    FrameTime() * 8)
                RNDX.Draw(h / 2, 0, 0, w, h, colors.background, RNDX.SHAPE_CIRCLE)
                RNDX.DrawOutlined(h / 2, 0, 0, w, h, colors.border, 1, RNDX.SHAPE_CIRCLE)
                RNDX.DrawMaterial(0, w / 2 - size / 2, w / 2 - size / 2, size, size, self.clr, materials.close)
            end

            function close:DoClick()
                popup:CloseAnim()
            end
        end

        function popup:CloseAnim()
            self:AlphaTo(0, 0.3, 0, function()
                self:Remove()
            end)
        end

        if not class then return end
        popup.pnl = popup:Add(class)
        popup.pnl:Center()
        popup.pnl.root = popup
    end
    return popup.pnl
end

vgui.Register('levels.frame', frame, 'EditablePanel')


---@class Levels.ui.header:Panel
local header = {}

function header:Init()
    local root = self:GetParent()
    self:Dock(TOP)
    self:SetTall(hh(66))
    self:DockMargin(ww(60), hh(48), ww(60), hh(72))

    self.info = self:Add('levels.header.info')

    self.buy_levels = self:Add('DButton')

    local buy = self.buy_levels
    do
        buy:Dock(LEFT)
        buy:DockMargin(ww(24), hh(12), 0, hh(12))
        buy:SetText('Купить уровень')
        buy:SetFont('donate.bold.16')
        buy:SetTextColor(color_black:WithAlpha(0.90))
        buy:SizeToContentsX(ww(32))

        local grad1, grad2 = color_white:WithAlpha(0.2), color_white:WithAlpha(0)
        function buy:Paint(w, h)
            surface.Mask(function()
                RNDX.Draw(h / 2, 0, 0, w, h, colors.accent, RNDX.SHAPE_CIRCLE)
            end, function()
                paint.startPanel(self)
                paint.circles.drawCircle(w, 0, w, w, { grad1, grad2, grad1, grad2 }, 128)
                paint.endPanel()
            end)
        end

        function buy.DoClick(_)
            root:ShowPanel('levels.buy')
        end
    end
    self.switcher = self:Add('donate.inventory.switcher')
    local switcher = self.switcher
    do
        switcher:Dock(LEFT)
        switcher:DockMargin(ww(24), hh(12), 0, hh(12))
        switcher.enable = GetConVar("gmodrp_hud_levels"):GetBool()


        function switcher:OnSwitch()
            local bool = self.enable
            RunConsoleCommand("gmodrp_hud_levels", bool and "1" or "0")
        end
    end
    self.switcher_label = self:Add('DLabel')
    local switcher_label = self.switcher_label
    do
        switcher_label:Dock(LEFT)
        switcher_label:SetText('Отображение в худе')
        switcher_label:SetFont('donate.regular.16')
        switcher_label:SizeToContentsX()
        switcher_label:DockMargin(ww(12), 0, ww(24), 0)
    end


    self.close_panel = self:Add('levels.back')
    local close_panel = self.close_panel
    do
        close_panel:Dock(RIGHT)
        close_panel:SetWide(hh(119))
        close_panel:DockPadding(hh(14), hh(14), hh(14), hh(14))

        close_panel.info = close_panel:Add('DButton')
        close_panel.info:Dock(LEFT)
        close_panel.info:SetText('')
        close_panel.info:SetWide(hh(38))
        close_panel.info.DoClick = function()
            IGS.ShowNotify(
                'Играя на сервере, вы получаете по 100 опыта каждые 10 минут (в ночное время начисляется х2 опыт). Опыт используется для повышения уровня, чем выше уровень - тем больше опыта нужно. За каждые 5 уровней даются уникальные ценные награды, дойди до 100 уровня и стань самым крутым на проекте!',
                'Как повышать уровень?')
        end
        close_panel.info.Paint = function(self, w, h)
            local is_hovered = self:IsHovered()
            self.text_color = (self.text_color or colors.passive):Lerp(is_hovered and color_white or colors.passive,
                FrameTime() * 8)
            draw.SimpleText('?', 'donate.bold.20', w / 2, h / 2, self.text_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            self.circle_color = (self.circle_color or colors.passive):Lerp(is_hovered and colors.border or colors.none,
                FrameTime() * 8)
            RNDX.DrawCircle(w / 2, h / 2, h, self.circle_color)
        end


        close_panel.close = close_panel:Add('DButton')
        close_panel.close:Dock(RIGHT)
        close_panel.close:SetText('')
        close_panel.close:SetWide(hh(38))
        close_panel.close.DoClick = function()
            self:GetParent():Remove()
        end

        local size = hh(18)
        function close_panel.close:Paint(w, h)
            self.clr = (self.clr or colors.passive):Lerp(self:IsHovered() and color_white or colors.passive,
                FrameTime() * 8)
            surface.SetDrawColor(self.clr)
            surface.SetMaterial(materials.close)
            surface.DrawTexturedRect(w / 2 - size / 2, h / 2 - size / 2, size, size)
        end
    end

    self.info_text = self:Add('Panel')
    local info_text = self.info_text
    do
        info_text:Dock(RIGHT)
        info_text:SetWide(ww(250))
        info_text:DockMargin(0, 0, ww(24), 0)

        function info_text:Paint(w, h)
            local is_hovered = close_panel.info:IsHovered()
            self.clr = (self.clr or colors.none):Lerp(is_hovered and colors.passive or colors.none, FrameTime() * 8)
            draw.SimpleText('Как повысить уровень?', 'donate.regular.16', w, h / 2, self.clr, TEXT_ALIGN_RIGHT,
                TEXT_ALIGN_CENTER)
        end
    end
end

function header:Paint(w, h)
    local hasMult = LocalPlayer():GetNWBool("MB_XP")
    
    local nightx = hasMult and 3 or 2
    if LEVELS:IsNightTime() then
        local _, y = draw.SimpleText('АКТИВЕН X'..nightx..' ОПЫТ', 'donate.bold.20', w / 2, hh(3), colors.accent, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
        draw.SimpleText('ночное время', 'donate.regular.20', w / 2, hh(3) + y, colors.passive, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
        draw.SimpleText('с 22:00 до 7:00', 'donate.regular.20', w / 2, hh(3) + y * 2, colors.passive, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
    else
        local _, y = draw.SimpleText('НОЧЬЮ БУДЕТ АКТИВЕН X'..nightx..' ОПЫТ', 'donate.bold.20', w / 2, hh(3), colors.accent,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
        draw.SimpleText('ночное время', 'donate.regular.20', w / 2, hh(3) + y, colors.passive, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
        draw.SimpleText('с 22:00 до 7:00', 'donate.regular.20', w / 2, hh(3) + y * 2, colors.passive, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
    end
end

vgui.Register('levels.header', header, 'EditablePanel')


---@class Levels.ui.header.info:Panel
local header_info = {}

function header_info:Init()
    local lp = LocalPlayer()
    local data = lp:GetLevelData()

    self:Dock(LEFT)
    self:SetWide(ww(188))

    self.level = self:Add('Panel')
    local level = self.level
    do
        level:Dock(LEFT)
        level:SetWide(hh(42))
        level:DockMargin(ww(12), hh(12), ww(12), hh(12))

        function level:Paint(w, h)
            RNDX.DrawCircleOutlined(w / 2, h / 2, hh(42), colors.border, hh(4))
            draw.SimpleText(data.level, 'donate.bold.16', w / 2, h / 2, color_white, TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER)
        end
    end

    self.info = self:Add('Panel')
    local info = self.info
    do
        info:Dock(FILL)

        function info:Paint(w, h)
            draw.SimpleText(LEVELS:GetNeededExp(data.level + 1) - data.exp .. ' EXP', 'donate.bold.16', 0, hh(18),
                colors.accent,
                TEXT_ALIGN_LEFT,
                TEXT_ALIGN_TOP)

            draw.SimpleText('до след. уровня', 'donate.regular.14', 0, h - hh(18), colors.passive,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
    end
end

vgui.Register('levels.header.info', header_info, 'levels.back')

