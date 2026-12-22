-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/core/skin_cl.lua
if not GAMEMODE then return end

local sh = vg.screenScale

local roundedBox = vg.roundedBox
local drawOutline = vg.drawOutline
local drawCircle = vg.drawCircle

local SKIN = derma.GetNamedSkin('SUP')

local accent = vg.color('FAC567')
ui.col.SUP.r, ui.col.SUP.g, ui.col.SUP.b = accent.r, accent.g, accent.b

local function setFont(panel, font)
    if panel:GetFont() == font then return end

    panel:SetFont(font)
end

local function drawHover(panel, w, h, active)
    panel.hover = Lerp(FrameTime() * 12, panel.hover or 0, (active or panel:IsHovered()) and 1 or 0)

    roundedBox(4, 0, 0, w, h, ColorAlpha(vg.color('FAC567'), 61 * panel.hover))
end

function SKIN:PaintFrame(panel, w, h)
    local x, y = panel:LocalToScreen(0, 0)

    vg.mask(function()
        roundedBox(8, 0, 0, w, h, vg.color('1D1C1A', 98))
    end, function()
        drawCircle(x + sh(118), y - sh(220), sh(216), sh(309), {vg.color('FAC567', 24), vg.color('FAC567', 0)})
    end)

    vg.mask(function()
        drawOutline(8, 0, 0, w, h, vg.color('1D1C1A', 1))
    end, function()
        drawCircle(x + sh(100), y, sh(60), sh(177), {vg.color('FAC567', 60), vg.color('FAC567', 0)})
    end)
end

function SKIN:PaintWindowCloseButton(panel, w, h)
    if not panel.m_bBackground then return end

    local hovered = panel:IsHovered()

    roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', hovered and 12 or 6))
    draw.SimpleText('✕', vg.font('Montserrat', 'Medium', 16), w / 2, h / 2, vg.color('FFFFFF', hovered and 60 or 40), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function SKIN:PaintPanel(panel, w, h)
    roundedBox(8, 0, 0, w, h, vg.color('D9D9D9', 4))
end

function SKIN:PaintButton(panel, w, h)
    if not panel.m_bBackground then return end

    if panel.SetTextColor and not panel:GetTextColor() then
        panel:SetTextColor(color_white)
    end

    if panel.BackgroundColor then
        roundedBox(4, 0, 0, w, h, panel.BackgroundColor)
    end

    if panel:GetDisabled() then return end

    if not panel.BackgroundColor then
        roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', 4))
    end

    drawHover(panel, w, h, panel.Active)
end

function SKIN:PaintImageRow(panel, w, h)
    roundedBox(4, 0, 0, w, h, panel.BackgroundColor or vg.color('D9D9D9', 4))
    drawHover(panel, w, h, panel.Active)
end

function SKIN:PaintImageButton(panel, w, h)
    vg.mask(function()
        roundedBox(4, 0, 0, w, h, color_white)
    end, function()
        if panel.Material then
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(panel.Material)
            surface.DrawTexturedRect(0, 0, w, h)
        end

        if IsValid(panel.AvatarImage) then
            panel.AvatarImage:SetPaintedManually(false)
            panel.AvatarImage:PaintManual()
            panel.AvatarImage:SetPaintedManually(true)
        end
    end)

    drawHover(panel, w, h, panel.Hovered)
end

function SKIN:PaintTabButton(panel, w, h)
    setFont(panel, vg.font('Montserrat', 'Bold', 18))

    roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', 4))
    drawHover(panel, w, h, panel.Active)
end

function SKIN:PaintTabListPanel(panel, w, h)
    roundedBox(8, 160, 0, w - 160, h, vg.color('D9D9D9', 4))
end

function SKIN:PaintPropertySheet(panel, w, h)
    local tab = panel:GetActiveTab()
    if not IsValid(tab) then return end

    local y = tab:GetTall()

    roundedBox(8, 0, y, w, h - y, vg.color('D9D9D9', 4))
end

function SKIN:PaintTab(panel, w, h)
    setFont(panel, vg.font('Montserrat', 'Bold', 14))

    if panel:GetPropertySheet():GetActiveTab() == panel then
        panel:SetTextColor(accent)
        vg.roundedBoxEx(8, 0, 0, w, h, vg.color('D9D9D9', 4), true, true)
        return
    end

    panel:SetTextColor(panel:IsHovered() and color_white or vg.color('FFFFFF', 50))
end

function SKIN:PaintListViewLine(panel, w, h)
    if panel.m_bAlt then
        roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', 4))
    end

    drawHover(panel, w, h, panel:IsSelected())

    local font = vg.font('Montserrat', 'Bold', 15)

    for _, v in ipairs(panel.Columns) do
        setFont(v, font)
        v:SetTextColor(color_white)
    end
end

function SKIN:PaintScrollPanel(panel, w, h)
    roundedBox(8, 0, 0, w, h, vg.color('D9D9D9', 4))
end

function SKIN:PaintUIScrollBar(panel, w, h)
    local x = panel.scrollButton.x

    roundedBox(4, x, 0, w - x * 2, h, vg.color('D9D9D9', 4))
    roundedBox(4, x, panel.scrollButton.y, w - x * 2, panel.height, vg.color('FAC567'))
end

function SKIN:PaintScrollBarGrip(panel, w, h)
    roundedBox(4, 0, 0, w, h, vg.color('FAC567'))
end

function SKIN:PaintCheckBox(panel, w, h)
    local checked = panel:GetChecked()

    roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', 4))
    roundedBox(4, checked and w / 2 or 1, 1, w / 2 - 1, h - 2, checked and vg.color('FAC567') or vg.color('FFFFFF', 50))
end

function SKIN:PaintTextEntry(panel, w, h)
    roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', 4))

    local placeholder = panel.GetPlaceholderText and panel:GetPlaceholderText()
    if placeholder and placeholder:Trim() ~= '' and panel:GetText() == '' then
        panel:SetText(language.GetPhrase(string.gsub(placeholder, '^#', '')))
        panel:DrawTextEntryText(vg.color('FFFFFF', 50), vg.color('FAC567'), color_white)
        panel:SetText('')
        return
    end

    panel:DrawTextEntryText(color_white, vg.color('FAC567'), color_white)
end

function SKIN:PaintComboBox(panel, w, h)
    if IsValid(panel.Menu) and not panel.Menu.SkinSet then
        panel.Menu:SetSkin('SUP')
        panel.Menu.SkinSet = true
    end

    panel:SetTextColor(color_white)

    roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', 4))
    drawHover(panel, w, h)
end

function SKIN:PaintComboDownArrow(panel, w, h)
    surface.SetDrawColor(vg.color('FAC567'))
    draw.NoTexture()
    surface.DrawPoly({{x = 0, y = w / 2}, {x = h, y = 0}, {x = h, y = w}})
end

function SKIN:PaintMenu(panel, w, h)
    roundedBox(4, 0, 0, w, h, vg.color('1D1C1A', 98))
end

function SKIN:PaintMenuOption(panel, w, h)
    panel:SetTextColor(color_white)

    if not panel.m_bBackground or not (panel.Hovered or panel.Highlight) then return end

    roundedBox(4, 0, 0, w, h, vg.color('FAC567', 24))
end

function SKIN:PaintUISlider(panel, w, h)
    local value = panel:GetValue()

    roundedBox(4, 0, 0, w, h, vg.color('D9D9D9', 4))

    if panel.Vertical then
        roundedBox(4, 0, value * h, w, h - value * h, vg.color('FAC567', 24))
        return
    end

    roundedBox(4, 41, 1, value * (w - 56), h - 2, vg.color('FAC567', 24))
    draw.SimpleText(math.ceil(value * 100) .. '%', vg.font('Montserrat', 'Bold', 14), 20, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function SKIN:PaintSliderButton(panel, w, h)
    roundedBox(4, 0, 0, w, h, panel:IsHovered() and color_white or vg.color('FAC567'))
end

