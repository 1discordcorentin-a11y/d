-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/vgui/cl_claim.lua
local config = LEVELS.config
local colors, materials = config.colors, config.materials


---@class levels.claim:Panel
local claim = {}

function claim:Init()
    self:SetSize(hh(352), hh(541))
    self:DockPadding(hh(32), hh(32), hh(32), hh(32))
    self.level = 1

    self.header = self:Add('Panel')
    local header = self.header
    do
        header:Dock(TOP)
        header:SetTall(hh(47))
        local font = 'donate.bold.22'
        function header.Paint(_, w, h)
            draw.SimpleText('Награды', font, 0, 0, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(self.level .. '  LVL', font, w, 0, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

            RNDX.Draw(0, 0, h - 1, w, 1, colors.border)
        end
    end

    self.btn = self:Add('DButton')
    local btn = self.btn
    do
        btn:Dock(BOTTOM)
        btn:SetText('Получить награды')
        btn:SetTextColor(color_black:WithAlpha(0.85))
        btn:SetFont('donate.bold.16')
        btn:SizeToContentsX()
        btn:SetTall(hh(42))

        function btn:Paint(w, h)
            RNDX.Draw(h / 2, 0, 0, w, h, colors.accent, RNDX.SHAPE_CIRCLE)
        end

        function btn.DoClick()
            net.Start("levels.claim")
            net.WriteUInt(self.level, 8)
            net.SendToServer()
            
            self:GetParent():CloseAnim()
        end

    end

    self.content = self:Add('Panel')
    local content = self.content
    do
        content:Dock(FILL)
        content:DockMargin(0, hh(32), 0, hh(32))
        ---@class Panel
        content.scroll = content:Add('DScrollPanel')
        local scroll = content.scroll
        do
            scroll:Dock(FILL)
        end
    end
end

function claim:SetLevel(level)
    self.level = level
    local t = LEVELS:GetAwards()[level] or {}

    local function AddPanel(main_award, text, icon, count, color, model)
        local p = self.content.scroll:Add('Panel')
        p:Dock(TOP)
        p:SetTall(hh(main_award and 75 or 43))
        p:DockMargin(0, 0, 0, hh(24))

        local mat

        if icon then
            mat = WebMaterial(icon, 'smooth')
        end

        if model then
            local model_panel = p:Add('DModelPanel')
            model_panel:SetWide(hh(90))
            model_panel:Dock(RIGHT)
            model_panel:SetModel(model)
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

        function p:Paint(w, h)
            draw.SimpleText(text, 'donate.regular.18', 0, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if main_award and mat then
                RNDX.DrawMaterial(0, w - h, 0, h, h, color_white, mat)
            else
                local size = hh(28)
                local gap = 0
                if mat then
                    gap = size + hh(10)
                    RNDX.DrawMaterial(0, w - size, h / 2 - size / 2, size, size, color or color_white, mat)
                end
                if count then
                    draw.SimpleText(count, 'donate.bold.22', w - gap, h / 2, color_white, TEXT_ALIGN_RIGHT,
                        TEXT_ALIGN_CENTER)
                end
            end
        end
    end

    if t.main_award then
        AddPanel(true, t.main_award.text, t.main_award.icon)
    end

    for k, value in ipairs(t.awards or {}) do
        AddPanel(false, value.text, value.icon, value.count, value.color, value.model)
    end
end

function claim:Paint(w, h)
    RNDX.Draw(12, 0, 0, w, h, colors.background, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(12, 0, 0, w, h, colors.border, 1, RNDX.SHAPE_FIGMA)
end

vgui.Register('levels.claim', claim, 'Panel')

