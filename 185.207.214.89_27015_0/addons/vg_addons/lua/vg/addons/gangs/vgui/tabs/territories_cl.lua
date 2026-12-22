-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/tabs/territories_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config
local territory = gangs.territory

local sh = vg.screenScale

local paint = vg.paint
local batch = paint.batch
local incrementZ = paint.incrementZ
local drawRect = paint.rects.drawRect

local roundedBox = vg.roundedBox

local flag = vg.material('gangs/material-symbols_flag-rounded')
local dollar = vg.material('gangs/lsicon_amount-dollar-filled')

local function lighten(color)
    return Color(
        math.min(255, color.r + 80),
        math.min(255, color.g + 80),
        math.min(255, color.b + 80)
    )
end

local function addTri(ax, ay, bx, by, cx, cy, color)
    local tab = batch.batchTable
    local len = tab[0]
    local z = incrementZ()

    tab[len + 1] = ax
    tab[len + 2] = ay
    tab[len + 3] = z
    tab[len + 4] = color
    tab[len + 5] = bx
    tab[len + 6] = by
    tab[len + 7] = color
    tab[len + 8] = cx
    tab[len + 9] = cy
    tab[len + 10] = color

    tab[0] = len + 10
end

local function addFan(points, color)
    for i = 2, #points - 1 do
        addTri(points[1].x, points[1].y, points[i].x, points[i].y, points[i + 1].x, points[i + 1].y, color)
    end
end

local function signOf(points)
    local area = 0
    local n = #points

    for i = 1, n do
        local a = points[i]
        local b = points[i % n + 1]

        area = area + (a.x * b.y - b.x * a.y)
    end

    return area >= 0 and 1 or -1
end

local function inside(p, a, b, s)
    return s * ((b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x)) >= 0
end

local function intersect(p1, p2, a, b)
    local d = (p1.x - p2.x) * (a.y - b.y) - (p1.y - p2.y) * (a.x - b.x)
    if d == 0 then return p2 end

    local t = ((p1.x - a.x) * (a.y - b.y) - (p1.y - a.y) * (a.x - b.x)) / d

    return { x = p1.x + t * (p2.x - p1.x), y = p1.y + t * (p2.y - p1.y) }
end

local function clipPoly(subject, clip, s)
    local output = subject
    local n = #clip

    for i = 1, n do
        local a = clip[i]
        local b = clip[i % n + 1]

        local input = output
        output = {}

        local prev = input[#input]
        for j = 1, #input do
            local cur = input[j]

            if inside(cur, a, b, s) then
                if not inside(prev, a, b, s) then
                    output[#output + 1] = intersect(prev, cur, a, b)
                end

                output[#output + 1] = cur
            elseif inside(prev, a, b, s) then
                output[#output + 1] = intersect(prev, cur, a, b)
            end

            prev = cur
        end

        if #output == 0 then break end
    end

    return output
end

local function cross(ax, ay, bx, by, cx, cy)
    return (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
end

local function pointInTri(px, py, ax, ay, bx, by, cx, cy)
    local d1 = cross(px, py, ax, ay, bx, by)
    local d2 = cross(px, py, bx, by, cx, cy)
    local d3 = cross(px, py, cx, cy, ax, ay)

    local hasNeg = d1 < 0 or d2 < 0 or d3 < 0
    local hasPos = d1 > 0 or d2 > 0 or d3 > 0

    return not (hasNeg and hasPos)
end

local function triangulate(poly)
    local n = #poly
    if n < 3 then return {} end

    local points = {}
    for i = 1, n do
        points[i] = poly[i]
    end

    if signOf(points) < 0 then
        for i = 1, math.floor(n / 2) do
            points[i], points[n - i + 1] = points[n - i + 1], points[i]
        end
    end

    local list = {}
    for i = 1, #points do
        list[i] = i
    end

    local tris = {}
    local guard = 0

    while #list > 3 and guard < 2000 do
        guard = guard + 1

        local count = #list
        local found = false

        for i = 1, count do
            local a = points[list[(i - 2) % count + 1]]
            local b = points[list[i]]
            local c = points[list[i % count + 1]]

            if cross(a.x, a.y, b.x, b.y, c.x, c.y) > 0 then
                local ear = true

                for j = 1, count do
                    local p = points[list[j]]
                    if p ~= a and p ~= b and p ~= c and pointInTri(p.x, p.y, a.x, a.y, b.x, b.y, c.x, c.y) then
                        ear = false
                        break
                    end
                end

                if ear then
                    tris[#tris + 1] = { a, b, c }
                    table.remove(list, i)
                    found = true
                    break
                end
            end
        end

        if not found then break end
    end

    if #list == 3 then
        tris[#tris + 1] = { points[list[1]], points[list[2]], points[list[3]] }
    end

    return tris
end

local function addZone(poly, hex)
    local count = #poly
    if count < 3 then return end

    local tris = triangulate(poly)
    if #tris == 0 then return end

    local fill = vg.color(hex, 22)
    for i = 1, #tris do
        local t = tris[i]

        addTri(t[1].x, t[1].y, t[2].x, t[2].y, t[3].x, t[3].y, fill)
    end

    local minx, miny, maxx, maxy = math.huge, math.huge, -math.huge, -math.huge
    local cx, cy = 0, 0

    for i = 1, count do
        local point = poly[i]

        minx = math.min(minx, point.x)
        miny = math.min(miny, point.y)
        maxx = math.max(maxx, point.x)
        maxy = math.max(maxy, point.y)

        cx = cx + point.x
        cy = cy + point.y
    end

    cx = cx / count
    cy = cy / count

    local ang = math.rad(60)
    local dx, dy = math.cos(ang), math.sin(ang)
    local nx, ny = -math.sin(ang), math.cos(ang)

    local length = (maxx - minx + maxy - miny) * 1.2
    local half = length * 0.5
    local width = sh(14)
    local spacing = sh(38)
    local steps = math.ceil(length / spacing)

    local stripe = vg.color(hex, 30)

    for k = -steps, steps do
        local ox = nx * k * spacing
        local oy = ny * k * spacing

        local band = {
            { x = cx + ox + dx * half + nx * width, y = cy + oy + dy * half + ny * width },
            { x = cx + ox - dx * half + nx * width, y = cy + oy - dy * half + ny * width },
            { x = cx + ox - dx * half - nx * width, y = cy + oy - dy * half - ny * width },
            { x = cx + ox + dx * half - nx * width, y = cy + oy + dy * half - ny * width },
        }

        for j = 1, #tris do
            local clipped = clipPoly(band, tris[j], 1)
            if #clipped >= 3 then
                addFan(clipped, stripe)
            end
        end
    end
end

local getTextSize = vg.getTextSize
local simpleText = draw.SimpleText
local formattedTime = string.FormattedTime

local function getTimer(zone, mine)
    local timers = territory.timers
    local now = CurTime()

    if mine then
        return 'Доход: ', formattedTime(math.max(timers.income - now, 0), '%02i:%02i')
    end

    if territory.captures[zone.id] then
        return 'Идёт захват'
    end

    local left = (timers.capture[zone.id] or 0) - now
    if left <= 0 then
        return 'Захват: доступен'
    end

    return 'Захват: ', formattedTime(left, '%02i:%02i')
end

local function drawTimer(text, time, font, color, w, h)
    local y = h * 0.5

    if not time then
        simpleText(text, font, w * 0.5, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    local digit = getTextSize('0', font)
    local colon = getTextSize(':', font)

    local x = math.floor((w - getTextSize(text, font) - digit * 4 - colon) * 0.5)
    x = x + simpleText(text, font, x, y, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    for i = 1, #time do
        local char = time[i]
        local wide = char == ':' and colon or digit

        simpleText(char, font, x + wide * 0.5, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        x = x + wide
    end
end

local PANEL = {}

function PANEL:Init()
    self.map = vg.material(config.territory.map.material)

    batch.wrapPanel(self)

    self.container = self:Add('Panel')
    self.container:Dock(FILL)
    self.container:SetMouseInputEnabled(false)

    hook.Add('vg.gangs.territory.refresh', self, function()
        self:AddLabels()
        self:Rebuild()
    end)

    self:AddLabels()
    self:AddHint()
end

function PANEL:AddHint()
    local text = 'За каждые ' .. config.formatDuration(config.territory.incomeInterval) .. ' территории банды получают по $ ' .. string.Comma(config.territory.defaultIncome, ' ')

    local hint = self:Add('Panel')
    hint:SetMouseInputEnabled(false)

    function hint:Paint(w, h)
        vg.drawBlur(8, 0, 0, w, h)
        vg.drawOutline(8, 0, 0, w, h, vg.color('FFFFFF', 25))
    end

    local icon = hint:Add('vg.icon')
    icon:SetSize(sh(16), sh(16))
    icon:SetIcon(dollar)

    local label = hint:Add('vg.label')
    label:SetInfo(text, vg.font('Actay', 'Light', 14))
    label:SetColor(vg.color('FFFFFF', 70))

    function hint:PerformLayout()
        local pad, gap = sh(12), sh(6)

        self:SetSize(pad + icon:GetWide() + gap + label:GetWide() + pad, math.max(icon:GetTall(), label:GetTall()) + pad)

        icon:SetPos(pad, self:GetTall() * 0.5 - icon:GetTall() * 0.5)
        label:SetPos(pad + icon:GetWide() + gap, self:GetTall() * 0.5 - label:GetTall() * 0.5)
    end

    self.hint = hint
end

function PANEL:OnRemove()
    hook.Remove('vg.gangs.territory.refresh', self)

    if self.iMesh then
        self.iMesh:Destroy()
        self.iMesh = nil
    end
end

function PANEL:Rebuild()
    local w, h = self:GetWide(), self:GetTall()
    if w <= 0 or h <= 0 then return end

    self:RebuildMesh(w, h)
end

function PANEL:BeforePaint(w, h)
    surface.SetMaterial(self.map)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(0, 0, w, h)
end

function PANEL:PaintMesh(w, h)
    local color = vg.color('FFFFFF', 6)
    local cell = sh(46)

    local x = cell
    while x < w do
        drawRect(x, 0, 1, h, color)
        x = x + cell
    end

    local y = cell
    while y < h do
        drawRect(0, y, w, 1, color)
        y = y + cell
    end

    for _, zone in pairs(territory.list) do
        if #zone.points < 3 then continue end

        local poly = {}
        for i = 1, #zone.points do
            local px, py = territory.worldToMap(zone.points[i], w, h)

            poly[i] = { x = px, y = py }
        end

        addZone(poly, zone:GetColor())
    end
end

function PANEL:AddLabels()
    self.container:Clear()
    self.items = {}

    local myGang = gangs.getMyGang()
    local font = vg.font('Actay Wide', 'Bd', 12)

    for _, zone in pairs(territory.list) do
        if #zone.points < 3 then continue end

        local color = vg.color(zone:GetColor())
        local gang = zone:GetOwnerGang()
        local mine = myGang and zone.owner == myGang.id

        local item = self.container:Add('Panel')
        item:SetSize(sh(220), sh(40))
        item:SetMouseInputEnabled(false)

        local name = item:Add('vg.label')
        name:Dock(TOP)
        name:SetInfo(zone:GetName(), vg.font('Actay', 'Light', 12))
        name:SetColor(gang and lighten(color) or vg.color('FFFFFF', 70))
        name:SetContentAlignment(5)
        name:SetWide(item:GetWide())

        if gang then
            local panel = item:Add('Panel')
            panel:Dock(TOP)
            panel:SetTall(sh(18))
            panel:Margin(0, sh(4))

            local icon = panel:Add('vg.icon')
            icon:SetSize(sh(16), sh(16))
            icon:SetIcon(flag)
            icon:SetColor(color)

            local name = panel:Add('vg.label')
            name:SetInfo(gang:GetName(), vg.font('Actay Wide', 'Bd', 14))
            name:SetColor(color)

            function panel:PerformLayout(w, h)
                local totalW = icon:GetWide() + sh(8) + name:GetWide()
                local offset = w * 0.5 - totalW * 0.5

                icon:SetPos(offset, h * 0.5 - icon:GetTall() * 0.5)
                name:SetPos(offset + icon:GetWide() + sh(8), h * 0.5 - name:GetTall() * 0.5)
            end
        end

        local timerColor = vg.color(mine and 'D1FFA3' or 'FF8484')

        local timer = item:Add('Panel')
        timer:Dock(TOP)
        timer:Margin(0, sh(2))
        timer:SetTall(sh(16))

        function timer:Paint(w, h)
            local text, time = getTimer(zone, mine)
            drawTimer(text, time, font, timerColor, w, h)
        end

        item:SetTall(name:GetTall() + (gang and sh(22) or 0) + sh(2) + timer:GetTall())

        self.items[item] = zone
    end

    self:InvalidateLayout(true)
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.hint) then
        self.hint:InvalidateLayout(true)
        self.hint:SetPos(w - self.hint:GetWide() - sh(16), sh(16))
    end

    if not self.items then return end

    for panel, zone in pairs(self.items) do
        local points = zone.points

        local cx, cy = 0, 0
        for i = 1, #points do
            local px, py = territory.worldToMap(points[i], w, h)

            cx = cx + px
            cy = cy + py
        end

        cx = cx / #points
        cy = cy / #points

        panel:SetPos(cx - panel:GetWide() * 0.5, cy - panel:GetTall() * 0.5)
    end
end

function PANEL:OnRefresh()
    self:AddLabels()
    self:Rebuild()
end

function PANEL:SetTabID(id)
    self.tabID = id
end

vgui.Register('vg.gangs.tab.territories', PANEL, 'Panel')

