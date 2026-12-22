-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/radial/vgui/vgui_radial_cl.lua
local radialMenu = vg.addons.radialMenu

local sh = vg.screenScale

local START_ANGLE = 90

local RING_LAYOUTS = {
    single = { { outer = 338, thick = 170 } },
    double = {
        { outer = 300, thick = 132 },
        { outer = 440, thick = 128 },
    },
}

local TWO_RING_THRESHOLD = 12

local deg = math.deg
local rad = math.rad
local atan2 = math.atan2
local cos = math.cos
local sin = math.sin
local sqrt = math.sqrt

local function copyValue(v)
    if IsColor(v) then return Color(v.r, v.g, v.b, v.a) end
    return v
end

local function wrapText(text, font, maxWidth)
    if vg.getTextSize(text, font) <= maxWidth then return { text } end

    local lines, cur = {}, ''
    for word in text:gmatch('%S+') do
        local try = cur == '' and word or cur .. ' ' .. word

        if cur ~= '' and vg.getTextSize(try, font) > maxWidth then
            lines[#lines + 1] = cur
            cur = word
        else
            cur = try
        end
    end
    lines[#lines + 1] = cur

    return lines
end

local LOCK_ICON = vg.material('radial/uim_lock')

local iconCache = {}
local function getIcon(path)
    local mat = iconCache[path]
    if mat == nil then
        mat = WebMaterial(path, 'smooth mips')
        iconCache[path] = mat
    end
    return mat
end

local function buildLayout(count)
    local double = count > TWO_RING_THRESHOLD
    local rings = double and RING_LAYOUTS.double or RING_LAYOUTS.single

    local segs, ringInfo = {}, {}

    if not double then
        local per = 360 / count
        local gap = count == 1 and 0 or 1

        for i = 1, count do
            segs[i] = {
                ring = 1,
                startAngle = START_ANGLE + (i - 1) * per + gap,
                endAngle = START_ANGLE + i * per - gap,
            }
        end

        ringInfo[1] = { count = count, first = 1 }
    else
        local innerN = math.floor(count / 2)
        local counts = { innerN, count - innerN }
        local index = 0

        for r = 1, 2 do
            local n = counts[r]
            local per = 360 / n

            ringInfo[r] = { count = n, first = index + 1 }

            for k = 1, n do
                index = index + 1
                segs[index] = {
                    ring = r,
                    startAngle = START_ANGLE + (k - 1) * per + 1,
                    endAngle = START_ANGLE + k * per - 1,
                }
            end
        end
    end

    local maxOuter = 0
    for _, def in ipairs(rings) do
        maxOuter = math.max(maxOuter, def.outer)
    end

    return { segs = segs, rings = rings, ringInfo = ringInfo, double = double, maxOuter = maxOuter }
end

local PANEL = {}

function PANEL:Init()
    self.centerX = ScrW() / 2
    self.centerY = ScrH() / 2

    self.pointerX = self.centerX
    self.pointerY = self.centerY

    self.centerGlow = 0
    self.openTime = RealTime()

    self.lerps = {}
    self:SetLerped({ default = vg.color('1F1F1F', 28), hovered = vg.color('091D2B', 22) })
    self:SetLerped({ default = 0, hovered = 1 }, 'alpha')

    self.pages = {}
    self:AddPage(radialMenu.config, radialMenu.title or 'Меню')

    surface.PlaySound( 'radial/hover.wav' )
end

function PANEL:SetLerped(values, id)
    self.lerps[id or 'general'] = values
end

function PANEL:SetPage(page)
    self.items = page.items
    self.title = page.title
    self.count = #page.items

    local layout = buildLayout(self.count)
    self.segs = layout.segs
    self.rings = layout.rings
    self.ringInfo = layout.ringInfo
    self.double = layout.double
    self.maxOuter = layout.maxOuter

    self.hovered = nil

    self.glow = {}

    for i = 1, self.count do
        self.glow[i] = 0

        for id, values in pairs(self.lerps) do
            self[id .. i] = copyValue(values.default)
        end
    end
end

function PANEL:SegGeom(i)
    local def = self.rings[self.segs[i].ring]
    local outer = def.outer
    local inner = outer - def.thick

    return outer, inner, def.thick, (outer + inner) / 2
end

function PANEL:AddPage(items, title)
    local page = { items = items, title = title }
    self.pages[#self.pages + 1] = page

    self:SetPage(page)
end

function PANEL:Back()
    if #self.pages <= 1 then
        self:Close()
        return
    end

    self.pages[#self.pages] = nil
    self:SetPage(self.pages[#self.pages])
end

function PANEL:ActivateSegment(i)
    local item = self.items[i]

    if item.locked and item.locked() then
        if item.onLocked then
            item.onLocked()
            self:Close()
        else
            notification.AddLegacy(item.lockedText or 'Недоступно', NOTIFY_ERROR, 3)
        end

        return
    end

    if item.children then
        self:AddPage(item.children, item.name)
        return
    end

    item.action()
    self:Close()
end

function PANEL:GetHoveredSegment()
    local mx, my = gui.MousePos()

    local dx = mx - self.centerX
    local dy = my - self.centerY

    local dist = sqrt(dx * dx + dy * dy)
    local ang = (deg(atan2(dy, dx)) - START_ANGLE) % 360

    for r, def in ipairs(self.rings) do
        local outer = def.outer
        local inner = outer - def.thick

        if dist >= inner and dist <= outer then
            local info = self.ringInfo[r]
            if info then
                local idx = math.floor(ang / (360 / info.count))
                if idx >= info.count then idx = info.count - 1 end

                return info.first + idx
            end
        end
    end
end

function PANEL:IsCenterHovered()
    if #self.pages <= 1 then return false end

    local mx, my = gui.MousePos()
    local dx = mx - self.centerX
    local dy = my - self.centerY

    return dx * dx + dy * dy < 160 * 160
end

function PANEL:GetSegmentCenter(i)
    local seg = self.segs[i]
    local _, _, _, segR = self:SegGeom(i)
    local ang = rad((seg.startAngle + seg.endAngle) / 2)

    return self.centerX + cos(ang) * segR, self.centerY + sin(ang) * segR
end

local PUSH = 14

function PANEL:GetSegmentPush(i)
    local glow = self.glow[i]
    if not glow or glow <= 0.01 then return 0, 0 end

    local t = math.Clamp((RealTime() - self.openTime - (i - 1) * 0.04) / 0.2, 0, 1)
    local appear = 1 - (1 - t) ^ 3

    local seg = self.segs[i]
    local ang = rad((seg.startAngle + seg.endAngle) / 2)
    local push = glow * PUSH * appear

    return cos(ang) * push, sin(ang) * push
end

function PANEL:GetSegmentValue(i, id)
    local key = id .. i

    if self[key] == nil then
        local lerp = self.lerps[id]
        self[key] = lerp and copyValue(lerp.default)
    end

    return self[key]
end

function PANEL:OnSegmentHovered(i)
    surface.PlaySound( 'radial/123.wav' )
    self:HandleAppearance(true, i)
end

function PANEL:OnSegmentExited(i)
    self:HandleAppearance(false, i)
end

do
    local simpleText = draw.SimpleText
    local drawCircle = vg.paint.circles.drawOutline

    function PANEL:DrawSegment(i, centerX, centerY)
        local t = math.Clamp((RealTime() - self.openTime - (i - 1) * 0.04) / 0.2, 0, 1)
        if t <= 0 then return end
        local appear = 1 - (1 - t) ^ 3

        local seg = self.segs[i]
        local item = self.items[i]

        local outer, _, thick = self:SegGeom(i)
        local sa, ea = seg.startAngle, seg.endAngle
        local glowR = thick + 68

        local general = self:GetSegmentValue(i, 'general')
        local alpha = self:GetSegmentValue(i, 'alpha')

        local segX, segY = self:GetSegmentCenter(i)

        local ox, oy = self:GetSegmentPush(i)
        centerX, centerY = centerX + ox, centerY + oy
        segX, segY = segX + ox, segY + oy

        local locked = item.locked and item.locked()
        local hoverHex = locked and 'FF3737' or (item.color or '34AAFF')

        drawCircle(centerX, centerY, outer, outer, ColorAlpha(general, general.a * appear), thick, 200, sa, ea)

        local glow = self.glow[i]
        if alpha > 0.01 or glow > 0.01 then
            vg.mask(function()
                drawCircle(centerX, centerY, outer, outer, vg.color('FFFFFF', 1), thick, 200, sa, ea)
            end, function()
                vg.drawCircle(segX, segY, glowR, glowR, { vg.color(hoverHex, 10 * alpha * appear), vg.color(hoverHex, 0) })

                if glow > 0.01 then
                    self:DrawGlow(glow * appear, hoverHex)
                end
            end)
        end

        vg.maskInverted(function()
            drawCircle(centerX, centerY, outer, outer, vg.color('1F1F1F', 1), thick, 200, sa, ea)
        end, function()
            drawCircle(centerX, centerY, outer + 2, outer + 2, vg.color('FFFFFF', 2 * appear), thick + 4, 200, sa - 0.4, ea + 0.4)
        end)

        local textAlpha = (50 + 50 * alpha) * appear
        if item.image then
            radialMenu.drawEmoji(item.image, segX - 46, segY - 46, 92, 92, vg.color('FFFFFF', textAlpha))
        else
            local font = vg.font('Gilroy', 'Bold', self.double and 20 or 26)
            local color = vg.color('FFFFFF', textAlpha)
            local lines = wrapText(item.name, font, self.double and 100 or 150)

            surface.SetFont(font)
            local _, lineH = surface.GetTextSize('А')

            local iconSize = item.icon and 48 or 0
            local gap = item.icon and 10 or 0

            local totalH = iconSize + gap + #lines * lineH
            local top = segY - totalH / 2

            if item.icon then
                vg.drawMaterial(getIcon(item.icon), segX - iconSize / 2, top, iconSize, iconSize, vg.color(item.color or 'FFFFFF', textAlpha))
            end

            local y0 = top + iconSize + gap + lineH / 2

            for k = 1, #lines do
                simpleText(lines[k], font, segX, y0 + (k - 1) * lineH, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        if locked then
            vg.mask(function()
                drawCircle(centerX, centerY, outer, outer, vg.color('FFFFFF', 1), thick, 200, sa, ea)
            end, function()
                drawCircle(centerX, centerY, outer, outer, vg.color('070707', 60 * appear), thick, 200, sa, ea)
            end)

            vg.drawMaterial(LOCK_ICON, segX - 19, segY - 19, 38, 38, vg.color('FFFFFF', 55 * appear))
        end
    end

    function PANEL:DrawGlow(alpha, hex)
        local size = 120 * (1 + 0.18 * sin(RealTime() * 3))

        vg.drawCircle(self.pointerX, self.pointerY, size, size, { vg.color(hex, 32 * alpha), vg.color(hex, 0) })
    end

    function PANEL:DrawCenter(x, y)
        vg.RNDX().Circle(x, y, 160 * 2, 160 * 2):Blur():Draw()

        vg.RNDX.DrawCircle(x, y, 160 * 2, vg.color('1F1F1F', 28))
        drawCircle(x, y, 160, 160, vg.color('FFFFFF', 6), 1, 80)

        if self.centerGlow > 0.01 then
            vg.drawCircle(x, y, 160, 160, { vg.color('34AAFF', 30 * self.centerGlow), vg.color('34AAFF', 0) })
        end

        if self.centerHovered then
            simpleText('Назад', vg.font('Gilroy', 'Bold', 34), x, y - 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            simpleText('вернуться', vg.font('Gilroy', 'SemiBold', 22), x, y + 26, ColorAlpha(color_white, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end

        local item = self.hovered and self.items[self.hovered]
        if not item then
            if self.double then
                simpleText('Вкладка', vg.font('Gilroy', 'Medium', 22), x, y - 16, ColorAlpha(color_white, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                simpleText(self.title, vg.font('Gilroy', 'Bold', 34), x, y + 18, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            return
        end

        simpleText(item.name, vg.font('Gilroy', 'Bold', 34), x, y - 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local hint = item.children and 'Открыть' or 'Выбрать'
        simpleText(hint, vg.font('Gilroy', 'SemiBold', 22), x, y + 26, ColorAlpha(color_white, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    function PANEL:DrawHeader()
        if self.double then return end

        local x = self.centerX
        local topY = self.centerY - self.maxOuter - 90

        simpleText('Вкладка', vg.font('Gilroy', 'Medium', 22), x, topY, ColorAlpha(color_white, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        simpleText(self.title, vg.font('Gilroy', 'Bold', 42), x, topY + 40, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    function PANEL:DrawHint()
        local y = ScrH() - sh(87)
        local font = vg.font('Gilroy', 'SemiBold', 22)

        local text = 'чтобы ' .. (#self.pages > 1 and 'вернуться назад' or 'закрыть')

        local w1 = vg.getTextSize('Нажмите', font)
        local w2 = vg.getTextSize(text, font)

        local x = self.centerX - (w1 + 16 + 26 + w2) / 2

        simpleText('Нажмите', font, x, y, vg.color('FFFFFF', 50), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + w1 + 8

        vg.drawMaterial(vg.material('radial/ph_mouse-right-click-fill'), x, y - 13, 26, 26, vg.color('FFFFFF', 40))
        x = x + 26 + 8

        simpleText(text, font, x, y, vg.color('FFFFFF', 50), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    function PANEL:Paint(w, h)
        vg.mask(function()
            for _, def in ipairs(self.rings) do
                drawCircle(self.centerX, self.centerY, def.outer, def.outer, vg.color('FFFFFF', 1), def.thick, 200, 0, 360)
            end

            for i = 1, self.count do
                local ox, oy = self:GetSegmentPush(i)
                if ox ~= 0 or oy ~= 0 then
                    local seg = self.segs[i]
                    local def = self.rings[seg.ring]
                    drawCircle(self.centerX + ox, self.centerY + oy, def.outer, def.outer, vg.color('FFFFFF', 1), def.thick, 200, seg.startAngle, seg.endAngle)
                end
            end
        end, function()
            local pad = self.maxOuter + PUSH + 10
            vg.drawBlur(0, self.centerX - pad, self.centerY - pad, pad * 2, pad * 2)
        end)

        for i = 1, self.count do
            self:DrawSegment(i, self.centerX, self.centerY)
        end

        self:DrawCenter(self.centerX, self.centerY)
        self:DrawHeader()
        self:DrawHint()
    end
end

function PANEL:UpdateGlow(rt)
    if not self.hovered then return end

    local mx, my = gui.MousePos()

    self.pointerX = Lerp(rt * 9, self.pointerX, mx)
    self.pointerY = Lerp(rt * 9, self.pointerY, my)
end

function PANEL:Think()
    local rt = RealFrameTime()

    self:UpdateGlow(rt)

    local hovered = self:GetHoveredSegment()

    if hovered ~= self.hovered then
        if self.hovered then self:OnSegmentExited(self.hovered) end
        if hovered then self:OnSegmentHovered(hovered) end

        self.hovered = hovered
    end

    for i = 1, self.count do
        self.glow[i] = Lerp(rt * 9, self.glow[i], (i == self.hovered) and 1 or 0)
    end

    self.centerHovered = self:IsCenterHovered()
    self.centerGlow = Lerp(rt * 9, self.centerGlow, self.centerHovered and 1 or 0)

    self:SetCursor((self.hovered or self.centerHovered) and 'hand' or 'arrow')
end

function PANEL:OnMousePressed(code)
    if code == MOUSE_LEFT then
        if self:IsCenterHovered() then
            self:Back()
            return
        end

        if self.hovered then
            self:ActivateSegment(self.hovered)
            return
        end
    end

    if code == MOUSE_RIGHT then
        self:Back()
    end
end

function PANEL:HandleAppearance(isHovered, i)
    local target = {}

    for id, values in pairs(self.lerps) do
        self:GetSegmentValue(i, id)
        target[id .. i] = isHovered and values.hovered or values.default
    end

    vg.anims.create(self, 0.2, target)
end

function PANEL:Close()
    self:AlphaTo(0, 0.2, nil, function()
        self:Remove()
    end)
end

vgui.Register('vg.radial', PANEL)

