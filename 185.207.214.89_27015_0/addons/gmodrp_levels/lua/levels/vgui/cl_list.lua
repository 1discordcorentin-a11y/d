-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/vgui/cl_list.lua
local config = LEVELS.config
local colors, materials = config.colors, config.materials

---@class Levels.ui.list:DHorizontalScroller
local level_list = {}

function level_list:Init()
    self:Dock(TOP)
    self:DockMargin(ww(60), 0, ww(60), 0)
    self:SetTall(hh(266))

    self.scroll = self:Add('DHorizontalScroller')
    ---@class DHorizontalScroller
    local scroll = self.scroll
    do
        local level = LocalPlayer():GetLevel()
        local active_index = 1
        local iter = 1
        for k in SortedPairsByMemberValue(LEVELS:GetAwards(), 'index') do
            if level >= k then
                active_index = iter
            end

            iter = iter + 1
        end
        scroll.active_index = active_index
        scroll.active_fake_index = scroll.active_index

        scroll:DockMargin(0, hh(30), 0, 0)
        scroll:Dock(TOP)
        -- scroll:SetOverlap(-hh(48))
        scroll:SetTall(hh(192))
        scroll.btnLeft.Paint = function() end
        scroll.btnRight.Paint = function() end

        local awards = LEVELS:GetAwards()
        local awards_lenth = table.Count(awards)

        for i = 1, 5 do
            local p = vgui.Create('Panel')
            p:SetSize(hh(192))

            scroll:AddPanel(p)
        end

        -- for i = 1, 100 do
        --     if not awards[i] then continue end
        -- end
        local iterator = 1
        for i, value in SortedPairsByMemberValue(awards, 'index') do
            local obj = awards[i]
            local p = vgui.Create('levels.list.level')
            p:SetIndex(i, iterator)

            scroll:AddPanel(p)
            iterator = iterator + 1
        end

        for i = 1, 5 - (awards_lenth % 5) + 5 do
            local p = vgui.Create('Panel')
            p:SetSize(hh(192))
            scroll:AddPanel(p)
        end

        // FIXME убрать -5, для этого добавить несколько панелей пустых

        local size = hh(192)
        local PAD = 5 

        local function hexTarget(fake_index)
            local w = scroll:GetWide()
            if w <= 0 then w = ScrW() end
            return (PAD - 1 + fake_index) * size + size * 0.5 - w * 0.5
        end

        local card_w = hh(352)
        local card_spacing = card_w + hh(26) 
        local function awardsTarget(awards_pnl, fake_index)
            local w = awards_pnl:GetWide()
            if w <= 0 then w = ScrW() end
            return (PAD - 1 + fake_index) * card_spacing + card_w * 0.5 - w * 0.5
        end

        scroll.want_index = scroll.active_fake_index

        function scroll.Think(_)
            local parent = self:GetParent().awards
            if not _.inited then
                if _:GetWide() <= 0 then return end

                _.active_fake_index = _.want_index
                _.smooth = hexTarget(_.want_index)
                _:SetScroll(_.smooth)
                _.scroll = awardsTarget(parent, _.want_index)
                parent:SetScroll(_.scroll)
                _.inited = true
                return
            end

            local fake_index = _.active_fake_index
            local await_time = _.AwaitTime or 0
            local x = _.OffsetX
            local frac = FrameTime() * 8

            if _:IsChildHovered() and input.IsMouseDown(MOUSE_LEFT) then
                local c_x = _:LocalCursorPos()
                if _.is_dragging then
                    _.scroll = Lerp(frac, _.scroll or 0, awardsTarget(parent, fake_index))
                    _.smooth = _.OffsetX
                    _:SetScroll(_.start_drag + (_.start_pos - c_x))
                    parent:SetScroll(_.scroll)
                    return
                else
                    _.is_dragging = true
                    _.start_drag = x
                    _.start_pos = c_x
                    return
                end
            elseif _.is_dragging then
                _.is_dragging = false
            end

            if not parent.is_dragging then
                if CurTime() - await_time > 0.2 then
                    _.smooth = Lerp(frac, _.smooth or x, hexTarget(fake_index))
                    _:SetScroll(_.smooth)
                end
            end

            _.scroll = Lerp(frac, _.scroll or 0, awardsTarget(parent, fake_index))
            parent:SetScroll(_.scroll)
        end

        function scroll:OnMouseWheeled(dlta)
            self.AwaitTime = CurTime()
            self.smooth = nil

            self.OffsetX = self.OffsetX + dlta * self:GetTall()

            self:InvalidateLayout(true)
            return true
        end
    end
end

local font = 'donate.regular.16'

function level_list:Paint(w, h)
    local data = LocalPlayer():GetLevelData()
    local exp = LEVELS:GetNeededExp(data.level + 1) - data.exp
    local pl_level = LocalPlayer():GetLevel()
    local active_index = self.scroll.active_index
    local text = ''
    local y = hh(233)

    if pl_level == active_index then
        text = 'Текущий уровень'
        surface.SetFont(font)
        local tw, _ = surface.GetTextSize('Требуется ' .. exp .. ' EXP до')
        local x = w / 2 - tw / 2
        local _x, _y = draw.SimpleText('Требуется ', font, x, y, colors.passive, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        x = x + _x
        _x, _ = draw.SimpleText(exp .. ' EXP', font, x, y, colors.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        x = x + _x
        draw.SimpleText(' до', font, x, y, colors.passive, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText('следующего уровня', font, w / 2, y + _y + 5, colors.passive, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    elseif pl_level < active_index then
        text = 'В процессе'

        -- draw.SimpleText('Получайте EXP,\nчтобы повысить свой уровень', font, w / 2, y, colors.passive, TEXT_ALIGN_CENTER,
        -- TEXT_ALIGN_TOP)
        surface.SetTextColor(255, 255, 255, 255)
        draw.DrawText('Получайте EXP,\nчтобы повысить свой уровень', font, w / 2, y, colors.passive, TEXT_ALIGN_CENTER)
    else
        text = 'Пройдено'
        draw.DrawText('Вы уже прошли данный этап\nпродолжайте дальше', font, w / 2, y, colors.passive, TEXT_ALIGN_CENTER)
    end
    draw.DrawText(text, 'donate.regular.16'--[['donate.bold.26']], w / 2, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    -- draw.RoundedBox(12, 0, 0, w, h, color_white)
end

vgui.Register('levels.list', level_list, 'Panel')

/*
    Внутри скролла с уровнями
*/

---@class Levels.ui.list.level:Panel
local level = {}

function level:Init()
    self:SetWide(hh(192))
    self:SetText('')

    self.index = 1
end

function level:GetIndex()
    return self.index
end

function level:SetIndex(index, fake_index)
    self.index = index
    self.fake_index = fake_index
    self.mat = LEVELS:GetLevelIcon(self.index)

    --print(self.tbl)
end

local to_opacity = color_white:WithAlpha(0.32)

function level:Paint(w, h)
    local parent = self:GetParent():GetParent()
    local pw = parent:GetWide()
    local frac = FrameTime() * 8
    local size = hh(192) // погрешность

    local local_screen_x, local_screen_y = self:LocalToScreen(w / 2, h / 2)
    local parent_screen_x, parent_screen_y = parent:LocalToScreen(pw / 2, parent:GetTall() / 2)

    local mat = self.mat

    local is_active = false
    if parent_screen_x - size / 2 < local_screen_x and parent_screen_x + size / 2 > local_screen_x then
        is_active = true
        parent.active_index = self.index
        parent.active_fake_index = self.fake_index
    end

    self.scale = Lerp(frac, (self.scale or 0.67), is_active and 1 or 0.67)

    self.opacity = (self.opacity or to_opacity):Lerp(
        self.index >= LocalPlayer():GetLevel() and color_white or to_opacity, frac)
    local scale = self.scale
    local mw, mh = w * scale, h * scale
    local mx, my = w / 2 - mw / 2, h / 2 - mh / 2


    surface.SetDrawColor(self.opacity)
    surface.SetMaterial(mat)
    -- surface.DrawRect(0, 0, w, h)
    surface.DrawTexturedRect(mx, my, mw, mh)

    draw.SimpleText(self.index, 'donate.bold.' .. (is_active and 32 or 24), w / 2 - 2, h / 2, self.opacity,
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER)
end

vgui.Register('levels.list.level', level, 'DButton')

