-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/panel_cl.lua
local PANEL = {}

vg.ALIGN_PANEL_LEFT = 0
vg.ALIGN_PANEL_CENTER = 1
vg.ALIGN_PANEL_RIGHT = 2
vg.ALIGN_PANEL_TOP = 3
vg.ALIGN_PANEL_BOTTOM = 4

vg.accessor.simple(PANEL, 'color', color_white)
vg.accessor.simple(PANEL, 'font', vg.font('Roboto', 'Regular', 14))

function PANEL:Init()
    self.alignX = vg.ALIGN_PANEL_LEFT
    self.alignY = vg.ALIGN_PANEL_CENTER

    self.offsetX = 0
    self.offsetY = 0

    self.panels = {}
    self.layoutReady = false
end

function PANEL:SetAlignment(alignX, alignY)
    self.alignX = alignX and alignX or vg.ALIGN_PANEL_LEFT
    self.alignY = alignY and alignY or vg.ALIGN_PANEL_CENTER
end

function PANEL:SetPadding(offsetX, offsetY)
    self.offsetX = offsetX and offsetX or 0
    self.offsetY = offsetY and offsetY or 0
end

function PANEL:GetPadding()
    return self.offsetX, self.offsetY
end

local TypeID = TypeID
local TYPE_MATERIAL = TYPE_MATERIAL
local function typeOf(v)
    local valueType = type(v)
    if valueType == 'IMaterial' then return valueType end
    if TypeID(v) == TYPE_MATERIAL then return 'IMaterial' end

    return valueType
end

local parseArgs
do
    local explode = string.Explode
    local trim = string.Trim

    local function insertSplit(out, parts)
        for i = 1, #parts do
            out[#out + 1] = trim(parts[i])

            if i == #parts then continue end
            out[#out + 1] = ''
        end
    end

    local CURRENT_TYPES = {
        ['number'] = true,
        ['table'] = true,
        ['IMaterial'] = true
    }

    function parseArgs(args)
        local out = {}

        for i = 1, #args do
            local v = args[i]

            local valueType = typeOf(v)
            if CURRENT_TYPES[valueType] then
                out[#out + 1] = v
                continue
            end

            local parts = explode(v, ' ')
            if #parts > 1 then
                insertSplit(out, parts)
                continue
            end

            out[#out + 1] = v
        end

        return out
    end
end

local startsWith = string.StartsWith
local function isFont(str)
    return isstring(str) and startsWith(str, 'vg.font.')
end

local handlers = {
    table = function(v)
        return true, 'color', v
    end,

    number = function(v) return true, 'offset', v end,

    string = function(v)
        if isFont(v) then
            return true, 'font', v
        end
    end,

    IMaterial = function(_, i, list)
        local _, nextValue = next(list, i)

        return false, 'sizeMat', (istable(nextValue) or isnumber(nextValue)) and nextValue
    end,
}

local addPanel
do
    local function addIcon(parent, icon, color, iconSize, x)
        local w, h = iconSize, iconSize
        if istable(iconSize) then
            w, h = iconSize[1], iconSize[2]
        end

        local iconPanel = parent:Add('vg.icon')
        iconPanel:SetSize(w, h)
        iconPanel:SetX(x)
        iconPanel:SetIcon(icon)
        iconPanel:SetColor(color)
        iconPanel:CenterVertical()

        return x + w
    end

    local function addSpacer(parent, width, x)
        if width <= 0 then return x end

        local spacer = parent:Add('Panel')
        spacer:SetX(x)
        spacer:SetWide(width)

        return x + width
    end

    local function addLabel(parent, text, color, font, x)
        local label = parent:Add('vg.label')
        label:SetX(x)
        label:CenterVertical()
        label:SetInfo(text, font)
        label:SetColor(color)

        return x + label:GetWide()
    end

    function addPanel(class, ...)
        local classes = {
            ['label'] = addLabel,
            ['icon'] = addIcon,
            ['spacer'] = addSpacer
        }

        local func = classes[class]
        return func(...)
    end
end

function PANEL:SetInfo(...)
    self.layoutReady = false

    local panel = self:Add('Panel')
    panel:Dock(TOP)
    panel:SetMouseInputEnabled(false)

    self.panel = panel
    self.panels[#self.panels + 1] = panel

    local args = { ... }
    local tbl = parseArgs(args)

    local defaults = {
        color = color_white,
        font = self:GetFont(),
        sizeMat = vg.screenScale(16),
        offset = 0
    }

    local x = 0

    for k, v in ipairs(tbl) do
        local valueType = typeOf(v)

        if valueType == 'table' and not (v.r or v.g or v.b) then
            continue
        end

        local handler = handlers[valueType]
        if handler then
            local skip, var, result = handler(v, k, tbl)

            if var and result then
                defaults[var] = result

                if skip then
                    continue
                end
            end
        end

        local parent = self.panel

        local color = defaults.color
        local font = defaults.font
        local sizeMat = defaults.sizeMat
        local offset = defaults.offset

        if valueType == 'IMaterial' then
            x = addPanel('spacer', parent, offset, x)
            x = addPanel('icon', parent, v, color, sizeMat, x)

            defaults.offset = 0
            continue
        end

        x = addPanel('spacer', parent, offset, x)
        x = addPanel('label', parent, v, color, font, x)

        defaults.font = self:GetFont()
        defaults.offset = 0
    end

    self.layoutReady = true
    self:InvalidateLayout(true)

    return panel
end

function PANEL:ClearInfo()
    for _, pnl in ipairs(self.panels) do
        if not IsValid(pnl) then continue end

        pnl:AlphaTo(0, 0.3, 0, function() pnl:Remove() end)
    end

    self.sizingX = nil
    self.sizingY = nil

    self.sizeX = nil
    self.sizeY = nil

    self.panels = {}
end

local function autoSize(panel, axis, value)
    local sizingKey = 'sizing' .. axis
    local sizeKey = 'size' .. axis

    if panel[sizeKey] and not panel[sizingKey] then
        local funcName = 'Set' .. (axis == 'X' and 'Wide' or 'Tall')
        local func = panel[funcName]

        func(panel, value)
        panel[sizingKey] = true
    end
end

function PANEL:PerformLayout(w, h)
    if not self.layoutReady then return end
    if self.updatingLayout then return end

    local panels = self.panels
    local count = #panels
    if not panels or count == 0 then return end

    local offsetX = self.offsetX
    local offsetY = self.offsetY

    local totalW = 0
    local totalH = 0

    for i = 1, #panels do
        local panel = panels[i]
        if not IsValid(panel) then continue end

        local panelW, panelH = 0, 0

        local childrens = panel:GetChildren()
        for j = 1, #childrens do
            local child = childrens[j]

            panelW = panelW + child:GetWide()
            panelH = math.max(panelH, child:GetTall())

            child:CenterVertical()
        end

        panel:SetTall(panelH)
        totalW = math.max(totalW, panelW)
        totalH = totalH + panelH
    end

    local alignX = {
        [vg.ALIGN_PANEL_LEFT] = offsetX,
        [vg.ALIGN_PANEL_CENTER] = (w - totalW) * 0.5,
        [vg.ALIGN_PANEL_RIGHT] = w - totalW - offsetX
    }

    local alignY = {
        [vg.ALIGN_PANEL_TOP] = offsetY,
        [vg.ALIGN_PANEL_CENTER] = (h - totalH) * 0.5,
        [vg.ALIGN_PANEL_BOTTOM] = h - totalH - offsetY
    }

    local baseX = alignX[self.alignX]
    local baseY = alignY[self.alignY]

    for i = 1, #panels do
        local panel = panels[i]
        if not IsValid(panel) then continue end
        if i ~= 1 then baseY = offsetY end

        panel:Margin(baseX, baseY)
    end

    autoSize(self, 'X', totalW + offsetX)
    autoSize(self, 'Y', totalH)

    self:OnAutoSized(totalW, totalH)
end

function PANEL:OnAutoSized()
end

function PANEL:SizeToContentsX()
    self.sizeX = true
end

function PANEL:SizeToContentsY()
    self.sizeY = true
end

function PANEL:SizeToContents()
    self:SizeToContentsX()
    self:SizeToContentsY()
end

vgui.Register('vg.panel', PANEL)

