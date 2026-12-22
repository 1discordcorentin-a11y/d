-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/vgui/cl_buy.lua
local config = LEVELS.config
local colors, materials = config.colors, config.materials


---@class levels.buy:Panel
local buy = {}

function buy:Init()
    self:SetSize(hh(417), hh(437))
    self:DockPadding(hh(32), hh(32), hh(32), hh(32))
    self.header = self:Add('Panel')
    local header = self.header
    do
        header:Dock(TOP)
        header:SetTall(hh(81))
        function header:Paint(w, h)
            draw.SimpleText('Покупка уровня', 'donate.bold.22', 0, 0, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText('У вас есть возможность купить сразу все уровни', 'donate.regular.16', 0, hh(38),
                colors.passive, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            RNDX.Draw(0, 0, h - 1, w, 1, colors.passive)
        end
    end

    self.input = self:Add('levels.text_entry')
    self.input:SetTall(hh(72))
    self.input:Dock(TOP)
    self.input:DockMargin(0, hh(32), 0, 0)

    self.preview = self:Add('Panel')
    local preview = self.preview
    do
        preview:Dock(TOP)
        preview:SetTall(hh(72))
        preview:DockMargin(0, hh(16), 0, 0)

        local level = LocalPlayer():GetLevel()

        local pl_icon = LEVELS:GetLevelIcon(level)
        function preview.Paint(_, w, h)
            local target_level = level + self.input:GetValue()
            local target_mat = LEVELS:GetLevelIcon(target_level)
            local a_w, a_h = hh(48), hh(16)
            local x = hh(16)
            RNDX.DrawMaterial(0, x, 0, h, h, color_white, pl_icon)
            draw.SimpleText(level, 'donate.bold.14', x + h / 2, h / 2, color_white, TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER)

            RNDX.DrawMaterial(0, x + h + hh(14), h / 2 - a_h / 2, a_w, a_h, color_white, materials.arrow)

            -- #TODO сделать подсчет наград
            draw.SimpleText('+X наград', 'donate.bold.16', x + h + hh(14) + a_w + hh(16), h / 2, colors.donate,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            RNDX.DrawMaterial(0, w - x - h, 0, h, h, color_white, target_mat)
            draw.SimpleText(target_level, 'donate.bold.14', w - x - h / 2, h / 2, color_white, TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER)
        end
    end

    self.buy = self:Add('Panel')
    local buy_panel = self:Add('Panel')

    local buy_panel = self.buy
    do
        buy_panel:Dock(BOTTOM)
        buy_panel:SetTall(hh(84))
        buy_panel:DockPadding(ww(30), hh(14), ww(14), hh(14))

        function buy_panel.Paint(_, w, h)
            surface.Mask(function()
                RNDX.Draw(h / 2, 0, 0, w, h, colors.background, RNDX.SHAPE_CIRCLE)
            end, function()
                RNDX.DrawShadows(0, w / 2, 0, w, h, colors.donate, hh(100), w)
            end)

            RNDX.DrawOutlined(h / 2, 0, 0, w, h, colors.donate, 1, RNDX.SHAPE_CIRCLE)
            local currentLevel = LocalPlayer():GetLevel()
            local x = draw.SimpleText(LEVELS:GetLevelBuyCost(currentLevel, self.input:GetValue()), 'donate.bold.22', ww(30), h / 2,
                color_white,
                TEXT_ALIGN_LEFT,
                TEXT_ALIGN_CENTER)
            draw.SimpleText('₽', 'donate.bold.22', ww(37) + x, h / 2, colors.donate, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local btn = buy_panel:Add('DButton')
        btn:Dock(RIGHT)
        btn:SetText('')
        btn:SetWide(ww(166))

        function btn:Paint(w, h)
            surface.Mask(function()
                RNDX.Draw(h / 2, 0, 0, w, h, colors.donate, RNDX.SHAPE_CIRCLE)
            end, function()
                RNDX.DrawShadows(0, w / 2, 0, w, h, color_white, w / 5, w)
            end)
            draw.SimpleText('Купить', 'donate.bold.24', w / 2, h / 2, HexColor('#413619'), TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER)
        end

        function btn.DoClick()
            local count = self.input:GetValue()
            if count <= 0 then return end

            net.Start("levels.buy")
            net.WriteUInt(count, 8)
            net.SendToServer()
            self:GetParent():CloseAnim()
        end
    end
end

function buy:Paint(w, h)
    RNDX.Draw(12, 0, 0, w, h, colors.background, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(12, 0, 0, w, h, colors.border, 2, RNDX.SHAPE_FIGMA)
end

vgui.Register('levels.buy', buy, 'Panel')


---@class levels.text_entry:Panel
local text_entry = {}

function text_entry:Init()
    self:DockPadding(hh(30), hh(20), hh(20), hh(20))
    self.label = self:Add('DLabel')
    local label = self.label
    do
        label:Dock(LEFT)
        label:DockMargin(0, 0, hh(14), 0)
        label:SetFont('donate.bold.18')
        label:SetText('1')
        label:SizeToContentsX()
    end

    self.lvl = self:Add('DLabel')
    local lvl = self.lvl
    do
        lvl:Dock(LEFT)
        lvl:SetFont('donate.bold.18')
        lvl:SetText('LVL')
        lvl:SetTextColor(colors.accent)
        lvl:SizeToContentsX()
    end


    self.max = self:Add('DButton')
    local max = self.max
    do
        max:SetText('MAX')
        max:SetFont('donate.bold.14')
        max:Dock(RIGHT)
        max:SetTextColor(color_white)
        max:SizeToContentsX(hh(24))
        function max:Paint(w, h)
            RNDX.Draw(9, 0, 0, w, h, colors.border, RNDX.SHAPE_FIGMA)
        end

        function max.DoClick()
            local balance = LocalPlayer():IGSFunds()
            local currentLevel = LocalPlayer():GetLevel()
            local maxLevel = 100
            local maxBuy = 0
            local totalCost = 0

            for i = 1, maxLevel - currentLevel do
                local price = LEVELS:GetLevelBuyCost(currentLevel, i) - totalCost

                if totalCost + price > balance then
                    break
                end

                totalCost = totalCost + price
                maxBuy = i
            end

            self:SetValue(maxBuy)
        end

    end
    local size = hh(32)
    local clr = HexToColor('D9D9D9')

    self.plus = self:Add('DButton')
    local plus = self.plus
    do
        plus:DockMargin(0, 0, hh(10), 0)
        plus:Dock(RIGHT)
        plus:SetWide(size)
        plus:SetText('+')
        plus:SetTextColor(clr)
        plus:SetFont('donate.bold.22')

        function plus:Paint(w, h)
            RNDX.Draw(9, 0, 0, w, h, colors.border, RNDX.SHAPE_FIGMA + RNDX.NO_TL + RNDX.NO_BL)
        end

        function plus.DoClick()
            self:AddValue(1)
        end
    end
    self.minus = self:Add('DButton')
    local minus = self.minus
    do
        minus:Dock(RIGHT)
        minus:SetWide(size)
        minus:SetText('-')
        minus:SetTextColor(clr)
        minus:SetFont('donate.bold.22')

        function minus:Paint(w, h)
            RNDX.Draw(9, 0, 0, w, h, HexToColor('292929'), RNDX.SHAPE_FIGMA + RNDX.NO_TR + RNDX.NO_BR)
        end

        function minus.DoClick()
            self:AddValue(-1)
        end
    end
end

function text_entry:AddValue(number)
    local val = self:GetValue()
    local level = LocalPlayer():GetLevel()
    val = val + number
    --print(val, level)
    if val <= 100 - level and val >= 1 then
        self:SetValue(val)
    end
end

function text_entry:SetValue(val)
    self.label:SetText(val)
    self.label:SizeToContentsX()
end

function text_entry:GetValue()
    return tonumber(self.label:GetText())
end

function text_entry:Paint(w, h)
    RNDX.Draw(h / 2, 0, 0, w, h, color_white:WithAlpha(0.05), RNDX.SHAPE_CIRCLE)
    RNDX.DrawOutlined(h / 2, 0, 0, w, h, colors.border, 1, RNDX.SHAPE_CIRCLE)
end

vgui.Register('levels.text_entry', text_entry, 'Panel')

