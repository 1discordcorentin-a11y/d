-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/vgui/cl_rewards.lua
local config = LEVELS.config
local colors, materials = config.colors, config.materials

---@class Levels.ui.awards:DHorizontalScroller
local awards_scroll = {}

function awards_scroll:Init()
    self:Dock(TOP)
    self:SetTall(hh(612))
    self:DockMargin(0, hh(48), 0, 0)
    self:SetOverlap(-hh(26))

    self.children = {}

    for i = 1, 5 do
        local p = vgui.Create('Panel')
        p:SetSize(hh(352))
        self:AddPanel(p)
    end

    local awards = LEVELS:GetAwards()
    local awards_lenth = table.Count(awards)
    local iterator = 1
    for i, value in SortedPairsByMemberValue(awards, 'index') do
        local obj = awards[i]
        local p = vgui.Create('levels.awards.award')
        p:SetIndex(i, iterator)
        p:SetAward(awards[i])
        self:AddPanel(p)
        self.children[i] = p
        iterator = iterator + 1
    end

    for i = 1, 5 - (awards_lenth % 5) + 5 do
        local p = vgui.Create('Panel')
        p:SetSize(hh(352))
        self:AddPanel(p)
    end
end

function awards_scroll:Think()
    local scroll = self:GetParent().list.scroll
    local index = (scroll.active_index + 2)
    local await_time = self.AwaitTime or 0
    local x = scroll.OffsetX
    local frac = FrameTime() * 8

    -- if scroll.is_dragging then return end
    if self:IsChildHovered() and input.IsMouseDown(MOUSE_LEFT) then
        local c_x = self:LocalCursorPos()
        if self.is_dragging then
            scroll.smooth = x
            scroll.smooth = scroll.OffsetX
            scroll:SetScroll(self.start_drag + (self.start_pos - c_x))
            return
        else
            self.is_dragging = true
            self.start_drag = x
            self.start_pos = c_x
            return
        end
        return
    elseif self.is_dragging then
        self.is_dragging = false
    end
end

function awards_scroll:OnMouseWheeled(dlta)
    local scroll = self:GetParent().list.scroll
    scroll.AwaitTime = CurTime()
    scroll.smooth = nil

    scroll.OffsetX = scroll.OffsetX + dlta * scroll:GetTall()

    scroll:InvalidateLayout(true)
    return true
end

vgui.Register('levels.awards', awards_scroll, 'DHorizontalScroller')


---@class Levels.ui.awards.item:Panel
local award = {}

function award:Init()
    self:SetSize(hh(352), hh(532))
end

function award:SetIndex(index, fake_index)
    self.index = index
    self.fake_index = fake_index
end

function award:SetAward(tbl)
    if not tbl then return end
    self.tbl = tbl

    self.content = self:Add('Panel')
    local content = self.content
    do
        content:SetSize(hh(288), hh(352))
        content:CenterHorizontal()

        if tbl.main_award then
            content:SetSize(hh(304), hh(352))
            content:CenterHorizontal()
            local main_award = tbl.main_award
            local mat = WebMaterial(main_award.icon, 'smooth')
            local size = hh(304)
            function content:Paint(w, h)
                local _, y = draw.SimpleText(main_award.text, 'donate.regular.20', w / 2, 0, color_white,
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_TOP)
                RNDX.DrawMaterial(0, 0, y + hh(11), size, size, color_white, mat)
            end

            local show = content:Add('DButton')
            show:SetY(hh(306))

            local count = #(tbl.awards or {})
            local text, font = 'Показать еще ' .. count .. ' награды', 'donate.regular.15'
            show:SetText(text)
            show:SetFont(font)

            show:SizeToContentsX(hh(24))
            show:SizeToContentsY(hh(24))
            show:SetText('')
            show:CenterHorizontal()
            local clr = HexToColor('2b2a28')
            function show:Paint(w, h)
                RNDX.Draw(h / 2, 0, 0, w, h, clr, RNDX.SHAPE_CIRCLE)
                local x = draw.SimpleText('Показать', font, hh(10), h / 2, color_white, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
                draw.SimpleText('еще ' .. count .. ' награды', font, hh(18) + x, h / 2, colors.accent, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
            end
        else
            ---@class DScrollPanel
            content.scroll = content:Add('DScrollPanel')
            local scroll = content.scroll
            do
                scroll:Dock(FILL)
                for index, value in ipairs(tbl.awards or {}) do
                    ---@class Panel
                    local item = scroll:Add('Panel')
                    item:Dock(TOP)
                    item:SetTall(hh(43))
                    item:DockMargin(0, 0, 0, hh(24))

                    if value.model then
                        local mdl = value.model
                        local model_panel = item:Add('DModelPanel')
                        model_panel:SetWide(hh(90))
                        model_panel:Dock(RIGHT)
                        model_panel:SetModel(mdl)
                        timer.Simple(0, function()
                            if not IsValid(model_panel) or not IsValid(model_panel.Entity) then return end
                            local ent = model_panel.Entity

                            function model_panel:LayoutEntity(_) end

                            ent:SetAngles(Angle(0, 225, 0))
                            local mn, mx = ent:GetModelBounds()
                            local center = (mn + mx) * 0.5
                            local extents = mx - mn
                            local radius = extents:Length() * 0.5

                            local fov = 45
                            model_panel:SetFOV(fov)

                            local dist = radius / math.tan(math.rad(fov) * 0.5)

                            local camDir = Vector(1, 1, 0.6):GetNormalized()
                            local camPos = center + camDir * dist

                            model_panel:SetLookAt(center)
                            model_panel:SetCamPos(camPos)

                            model_panel:SetAmbientLight(color_white)
                            model_panel:SetDirectionalLight(BOX_FRONT, color_white)
                            model_panel:SetDirectionalLight(BOX_BACK, color_white)
                            model_panel:SetDirectionalLight(BOX_TOP, color_white)
                        end)
                    end

                    local mat = WebMaterial(value.icon or '', 'smooth')

                    local size = hh(28)
                    function item:Paint(w, h)
                        draw.SimpleText(value.text, 'donate.regular.18', 0, h / 2, color_white, TEXT_ALIGN_LEFT,
                            TEXT_ALIGN_CENTER)

                        if value.model then return end
                        local gap = 0
                        if value.icon then
                            RNDX.DrawMaterial(0, w - size, h / 2 - size / 2, size, size, value.color or color_white, mat)
                            gap = gap + size + hh(12)
                        end
                        draw.SimpleText(value.count, 'donate.bold.22', w - gap, h / 2, color_white, TEXT_ALIGN_RIGHT,
                            TEXT_ALIGN_CENTER)
                    end
                end
            end
        end
    end
end

function award:Think()
    if IsValid(self.content) then
        self.content:SetY((self.margin_top or 0) + hh(115))
    end
end

local mlt = hh(40)

function award:Paint(w, h)
    local scroll = self:GetParent():GetParent():GetParent().list.scroll
    local scroll_index = scroll.active_fake_index
    local player_level = LocalPlayer():GetLevel()
    local data = LocalPlayer():GetLevelData()
    local index = self.fake_index

    self.global_alpha = Lerp(FrameTime() * 8, (self.global_alpha or 1), player_level <= self.index and 1 or 0.32)

    self:SetAlpha(255 * self.global_alpha)

    self.margin_top = Lerp(FrameTime() * 8, self.margin_top or 0,
        mlt * (math.max(index, scroll_index) - math.min(index, scroll_index)))

    local margin_top = self.margin_top

    RNDX.DrawMaterial(0, 0, margin_top, w, h, color_white:WithAlpha(1), materials.card_back)
    if self.index == 5 then
        --print(self.index, player_level, scroll_index, index, index == scroll_index)
    end
    self.back_alpha = Lerp(FrameTime() * 12, (self.back_alpha or 0),
        self.index == player_level and (index == scroll_index and 1 or 0.5) or 0)

    RNDX.DrawMaterial(0, 0, margin_top, w, h, color_white:WithAlpha(self.back_alpha), materials.active_back)


    // #TODO Сделать is_claimed
    self.is_claimed = self.index <= (data.claimed or 1)
    local is_claimed = self.is_claimed

    do
        local mat = is_claimed and materials.claimed or materials.lock
        local clr = is_claimed and colors.accent or colors.passive
        local size = hh(18)

        RNDX.DrawMaterial(0, w - hh(32) - size, hh(32) + margin_top, size, size, clr, mat)

        draw.SimpleText(is_claimed and 'Получено' or 'В процессе', 'donate.regular.14', w - hh(32 + 6) - size,
            hh(32) + size / 2 + margin_top, clr, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    // header
    draw.SimpleText('Уровень ' .. self.index, 'donate.bold.24', ww(32), hh(34) + margin_top,
        color_white:WithAlpha(1),
        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    RNDX.Draw(0, hh(32), hh(82) + margin_top, hh(288), 1, color_white:WithAlpha(0.1 * 1))
end

vgui.Register('levels.awards.award', award, 'Panel')

