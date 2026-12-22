-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/button_cl.lua
local PANEL = {}

vg.accessor.create(PANEL, 'enabled', {
    set = function(self, bool)
        if bool then
            self:SetCursor('hand')
        end

        self.enabled = bool
    end,

    default = true
})

vg.accessor.create(PANEL, 'selected', {
    set = function(self, bool)
        self.selected = bool

        self:HandleAppearance(bool)
    end
})

vg.accessor.simple(PANEL, 'outlineWidth', 0)
vg.accessor.simple(PANEL, 'rounded', 6)
vg.accessor.simple(PANEL, 'blur')

function PANEL:Init()
    self:SetCursor('hand')

    self.lerps = {}
    self:SetLerped({
        default = vg.color('D9D9D9', 100),
        hovered = vg.color('D9D9D9', 50),
        selected = vg.color('D9D9D9', 8),
    })
end

function PANEL:SetLerped(values, id)
    local currentID = id or 'general'

    self.lerps[currentID] = values
    self[currentID] = values.default
end

function PANEL:GetLerp(id)
    return self.lerps[id]
end

function PANEL:GetLerps()
    return self.lerps
end

do
    local roundedBox = vg.roundedBox
    local drawOutline = vg.drawOutline
    local drawBlur = vg.drawBlur
    local mask = vg.mask

    function PANEL:Paint(w, h)
        local rounded = self:GetRounded()

        if self.blur then
            drawBlur(rounded, 0, 0, w, h)
        end

        roundedBox(rounded, 0, 0, w, h, self.general)

        local outlineWidth = self.outlineWidth
        if outlineWidth > 0 then
            drawOutline(rounded, 0, 0, w, h, self.outline, outlineWidth)
        end

        if self.PostPaint then
            mask(function()
                roundedBox(rounded, 0, 0, w, h, vg.color('FFFFFF', 1))
            end, function()
                self.PostPaint(self, w, h)
            end)
        end
    end
end

do
    local function updateChildrens(panel, funcName, newValue)
        newValue = newValue or color_white

        local childrens = panel:GetChildren()

        for i = 1, #childrens do
            local panel = childrens[i]
            local panelChildrens = panel:GetChildren()

            for j = 1, #panelChildrens do
                local child = panelChildrens[j]

                local callback = child[funcName]
                if callback then
                    local currentColor = child.GetColor and child:GetColor() or child.color
                    child.progress = 0

                    local color = currentColor
                    vg.anims.create(child, 0.2, {}, function(anim, self)
                        if not IsValid(panel) then return end

                        local progress = anim.progress
                        self.progress = progress

                        color = vg.colorLerp(currentColor, newValue, progress)
                        callback(child, color)
                    end)
                end
            end
        end
    end

    local function getCurrentColor(lerps, isHovered, isSelected, isEnabled, isClicked)
        if not lerps then return end

        local selectedState = lerps['selected'] and 'selected' or 'hovered'

        local state = (isSelected and selectedState)
            or (isClicked and 'clicked')
            or (isHovered and 'hovered')
            or 'default'

        return lerps[state]
    end

    function PANEL:HandleAppearance(isHovered, isClicked)
        local isEnabled = self:GetEnabled()
        local isSelected = self:GetSelected()

        local lerps = self:GetLerps()
        local target = {}

        for id, color in pairs(lerps) do
            local colorTarget = getCurrentColor(color, isHovered, isSelected, isEnabled, isClicked)

            target[id] = colorTarget
        end

        local info = self:GetLerp('info')
        if info then
            local infoTarget = getCurrentColor(info, isHovered, isSelected, isEnabled, isClicked)

            updateChildrens(self, 'SetColor', infoTarget)
        end

        local general = self:GetLerp('general')
        local hasClickAnimation = isClicked and general.clicked

        local func = hasClickAnimation and function()
            self:HandleAppearance(true)
        end

        local duration = hasClickAnimation and 0.1 or 0.2

        vg.anims.create(self, duration, target, func)
    end
end

function PANEL:OnMousePressed(key)
    if not self:GetEnabled() then return end

    if key == MOUSE_LEFT then
        if not self.DoClick then return end

        self:HandleAppearance(true, true)
        self:DoClick()
        return
    end
end

function PANEL:OnCursorEntered()
    if not self:GetEnabled() then
        self:SetCursor('arrow')
        return
    end

    self:HandleAppearance(true)
end

function PANEL:OnCursorExited()
    self:HandleAppearance(false)
end

vgui.Register('vg.button', PANEL, 'vg.panel')

