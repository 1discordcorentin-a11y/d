-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/escape/vgui/frame_cl.lua
local escape = vg.addons.escape
local sh = vg.screenScale

local drawRect = vg.paint.rects.drawRect

local function drawLine(x, y, size, h, skew, color)
    local transparent = vg.color('FFFFFF', 0)

    drawRect(x, y, size, h, {transparent, color, color, transparent}, nil, 0, 0, 1, 1, skew)
    drawRect(x + size, y, size, h, {color, transparent, transparent, color}, nil, 0, 0, 1, 1, skew)
end

local PANEL = {}

function PANEL:Init()
    self:Padding(sh(90))

    local left = self:Add('Panel')
    left:Dock(LEFT)
    left:SetWide(sh(450))

    self.left = left

    self:AddInfo()
    self:AddButtons()
    self:AddDiscord()
end

function PANEL:AddInfo()
    local font = vg.font('Montserrat', 'ExtraBold', 52)

    local title = self.left:Add('vg.panel')
    title:Dock(TOP)
    title:SetGap(sh(150))
    title:SetInfo(font, 'Gmod', font, vg.color('FAC567'), ' Role Play')
    title:SizeToContents()

    self.title = title
end

function PANEL:AddButtons()
    local buttons = escape.getButtons()

    local panel = self.left:Add('Panel')
    panel:SetWide(sh(450))

    for k, v in ipairs(buttons) do
        local button = panel:Add('vg.button')
        button:Dock(TOP)
        button:SetTall(sh(82))
        button:SetGap(sh(12))
        button:SetRounded(14)

        button:SetLerped({
            default = v.style and v.style.default or vg.color('D9D9D9', 4),
            hovered = v.style and v.style.hovered or vg.color('FAC567')
        })

        button:SetLerped({
            default = v.style and v.style.newInfo or color_white,
            hovered = vg.color('1D1C1A')
        }, 'newInfo')

        function button:PaintOver(w, h)
            draw.SimpleText(v.name, vg.font('Montserrat', 'Bold', 22), sh(28), h / 2, self.newInfo, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            vg.drawMaterial(v.icon, w - sh(52), h / 2 - sh(11), sh(22), sh(22), self.newInfo)
        end

        function button:DoClick()
            v.callback()
        end

        local line = v.style and v.style.line
        if not line then continue end

        function button:PostPaint(w, h)
            local x, y = self:LocalToScreen(0, 0)
            local size = sh(30)
            local glintSize = sh(6)
            local total = size * 2 + sh(10) + glintSize * 2
            local skew = h * 0.8
            local progress = CurTime() % 2.5 / 0.6
            local pos = math.floor(x - total - skew + (w + total + skew) * progress)

            drawLine(pos, y, size, h, skew, line)
        end
    end

    panel:InvalidateLayout(true)
    panel:SizeToChildren(false, true)

    function self.left:PerformLayout()
        panel:Center()
    end
end

function PANEL:AddDiscord()
    local right = self:Add('Panel')
    right:Dock(RIGHT)
    right:SetWide(sh(450))

    local discord = right:Add('vg.button')
    discord:Dock(BOTTOM)
    discord:SetTall(sh(170))
    discord:Padding(sh(28))
    discord:SetRounded(14)

    discord:SetLerped({
        default = vg.color('5865F2', 8),
        hovered = vg.color('5865F2')
    })

    discord:SetLerped({
        default = vg.color('5865F2'),
        hovered = color_white
    }, 'info')
    discord:HandleAppearance(false)

    function discord:PaintOver(w, h)
        local x, y = self:LocalToScreen(0, 0)

        vg.mask(function()
            vg.drawOutline(14, 0, 0, w, h, vg.color('1D1C1A', 1))
        end, function()
            vg.drawCircle(x + sh(100), y, sh(60), sh(177), {vg.color('5865F2', 60), vg.color('5865F2', 0)})
        end)
    end

    function discord:PostPaint(w, h)
        local x, y = self:LocalToScreen(0, 0)

        vg.drawCircle(x + sh(118), y - sh(220), sh(216), sh(309), {vg.color('5865F2', 16), vg.color('5865F2', 0)})
    end

    function discord:DoClick()
        gui.OpenURL('https://discord.gg/6eGbSbnXvE')
    end

    local panel = discord:Add('Panel')
    panel:Dock(FILL)
    panel:SetMouseInputEnabled(false)

    local icon = panel:Add('vg.icon')
    icon:Dock(RIGHT)
    icon:SetWide(sh(48))
    icon:SetIcon(vg.material('escape/akar-icons_discord-fill'))
    icon:SetIconSize({w = sh(48), h = sh(48)})

    local title = panel:Add('vg.label')
    title:Dock(TOP)
    title:SetGap(sh(8))
    title:SetInfo('Discord', vg.font('Montserrat', 'Bold', 22))

    local description = panel:Add('vg.panel')
    description:Dock(TOP)

    local font = vg.font('Montserrat', 'Medium', 16)
    local wrap = vg.wrap(font, 'Пишем об обновлениях, ивентах и новостях сервера', sh(280))
    for _, v in ipairs(wrap) do
        description:SetInfo(vg.color('FFFFFF', 50), font, v)
    end

    description:SizeToContentsY()

    local link = panel:Add('vg.label')
    link:Dock(BOTTOM)
    link:SetInfo('discord.gg/6eGbSbnXvE', font)
end

function PANEL:Paint(w, h)
    local x, y = self:LocalToScreen(0, 0)

    vg.roundedBox(0, 0, 0, w, h, vg.color('090909', 86))
    vg.drawCircle(x + w / 2, y + h / 2, w, h * 2, {vg.color('000000', 58), vg.color('000000', 0)})

    local titleX, titleY = self.title:LocalToScreen(0, 0)
    vg.drawCircle(titleX + sh(94), titleY - sh(244), sh(216), sh(309), {vg.color('FAC567', 16), vg.color('FAC567', 0)})
end

vgui.Register('vg.escape.frame', PANEL, 'EditablePanel')

