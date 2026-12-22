-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/territory/render_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config
local territory = gangs.territory

local sh = vg.screenScale

local wall = CreateMaterial('vg.gangs.territory.wall', 'UnlitGeneric', {
    ['$basetexture'] = 'color/white',
    ['$vertexalpha'] = 1,
    ['$vertexcolor'] = 1,
    ['$nocull'] = 1,
})

local flag = vg.material('gangs/material-symbols_flag-rounded')

local function drawWalls(points, height, color)
    local count = #points
    if count < 2 then return end

    local up = Vector(0, 0, height)

    render.SetMaterial(wall)
    mesh.Begin(MATERIAL_QUADS, count)

    for i = 1, count do
        local a = points[i]
        local b = points[i % count + 1]

        a = Vector(a.x, a.y, a.z)
        b = Vector(b.x, b.y, b.z)

        mesh.Position(a)
        mesh.Color(color.r, color.g, color.b, 150)
        mesh.AdvanceVertex()

        mesh.Position(b)
        mesh.Color(color.r, color.g, color.b, 150)
        mesh.AdvanceVertex()

        mesh.Position(b + up)
        mesh.Color(color.r, color.g, color.b, 0)
        mesh.AdvanceVertex()

        mesh.Position(a + up)
        mesh.Color(color.r, color.g, color.b, 0)
        mesh.AdvanceVertex()
    end

    mesh.End()
end

territory.drawWalls = drawWalls

local labelShadow = vg.color('000000', 180)
local labels = setmetatable({}, { __mode = 'k' })
local titleFont, ownerFont
local measuredText = draw.SimpleText
local textSource = debug.getinfo(measuredText, 'S').short_src:gsub('\\', '/')
local roundTextPos = textSource == 'lua/includes/modules/draw.lua'
if not roundTextPos and not textSource:match('/plib_unfinished/draw%.lua$') then measuredText = nil end

gangs:Hook('OnScreenSizeChanged', function()
    titleFont, ownerFont = nil, nil
    labels = setmetatable({}, { __mode = 'k' })
end, 'territory.labelFonts')

local function drawLabelLine(text, font, x, y, align, w, h, color)
    if draw.SimpleText ~= measuredText then
        draw.SimpleText(text, font, x + 1, y + 1, labelShadow, align, TEXT_ALIGN_CENTER)
        draw.SimpleText(text, font, x, y, color, align, TEXT_ALIGN_CENTER)
        return
    end

    if align == TEXT_ALIGN_CENTER then x = x - w * 0.5 end
    y = y - h * 0.5
    if roundTextPos then x, y = math.ceil(x), math.ceil(y) end
    surface.SetFont(font)
    surface.SetTextColor(labelShadow.r, labelShadow.g, labelShadow.b, labelShadow.a)
    surface.SetTextPos(x + 1, y + 1)
    surface.DrawText(text)
    surface.SetTextColor(color.r, color.g, color.b, color.a)
    surface.SetTextPos(x, y)
    surface.DrawText(text)
end

local function drawLabel(zone, pos, gang, hex)
    if not hex then
        gang = zone:GetOwnerGang()
        hex = zone:GetColor()
    end
    local label = labels[zone]
    if not label then
        label = {}
        labels[zone] = label
    end
    if label.hex ~= hex then
        label.hex, label.color = hex, vg.color(hex)
    end

    local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, config.territory.flagLabelScale)
        if not titleFont then
            titleFont = vg.font('Actay', 'Light', 18)
            ownerFont = vg.font('Actay Wide', 'Bd', 20)
        end
        local name = tostring(zone:GetName())
        if label.name ~= name then
            surface.SetFont(titleFont)
            label.nameW, label.nameH = surface.GetTextSize(name)
            label.name = name
        end
        drawLabelLine(name, titleFont, 0, -30, TEXT_ALIGN_CENTER, label.nameW, label.nameH, label.color)

        local text = gang and gang:GetName() or 'Свободная территория'
        if label.text ~= text then
            surface.SetFont(ownerFont)
            label.textW, label.textH = surface.GetTextSize(text)
            label.text = text
        end
        local x, align = 0, TEXT_ALIGN_CENTER
        if gang then
            local iconX = -(label.textW + 32) * 0.5
            surface.SetMaterial(flag)
            surface.SetDrawColor(label.color)
            surface.DrawTexturedRect(iconX, -12, 24, 24)
            x, align = iconX + 32, TEXT_ALIGN_LEFT
        end
        drawLabelLine(text, ownerFont, x, 0, align, label.textW, label.textH, label.color)
    cam.End3D2D()
end

territory.drawLabel = drawLabel

local function drawPreview()
    local points = territory.points
    local count = #points

    if count > 0 then
        local color = vg.color('34AAFF')

        render.SetColorMaterial()
        for i = 1, count do
            render.DrawSphere(points[i], 6, 12, 12, color)
        end

        for i = 1, count do
            local a = points[i]
            local b = points[i % count + 1]

            render.DrawLine(a, b, color, false)
        end

        local trace = LocalPlayer():GetEyeTrace()
        if trace.Hit then
            render.DrawLine(points[count], trace.HitPos, vg.color('34AAFF', 40), false)
        end

        if count >= 2 then
            drawWalls(points, config.territory.wallHeight, color)
        end
    end

    if not territory.flag then return end

    local flagColor = territory.placingFlag and vg.color('FFE396') or vg.color('34AAFF')

    render.SetColorMaterial()
    render.DrawSphere(territory.flag, 10, 16, 16, flagColor)

    cam.Start3D2D(territory.flag + Vector(0, 0, 24), Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.15)
        surface.SetMaterial(flag)
        surface.SetDrawColor(flagColor)
        surface.DrawTexturedRect(-16, -16, 32, 32)
    cam.End3D2D()
end

gangs:Hook('PostDrawTranslucentRenderables', function(_, skybox, skybox3d)
    if skybox or skybox3d then return end

    local wep = LocalPlayer():GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= 'vg_gangs_territory' then return end

    for _, zone in pairs(territory.list) do
        if #zone.points < 3 then continue end

        drawWalls(zone.points, config.territory.wallHeight, vg.color(zone:GetColor()))
    end

    drawPreview()
end, 'territory.preview')

local hints = {
    idle = 'ЛКМ - точка контура, R - перенести точку захвата зоны под прицелом или под ногами',
    contour = 'ЛКМ - точка, ПКМ - убрать последнюю, R - поставить флаг под прицелом',
    flag = 'ЛКМ - куда поставить точку захвата, R - сохранить, ПКМ - отмена',
}

gangs:Hook('HUDPaint', function()
    local wep = LocalPlayer():GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= 'vg_gangs_territory' then return end

    local text = hints.idle
    if territory.placingFlag then
        text = hints.flag
    elseif #territory.points > 0 then
        text = hints.contour
    end

    draw.SimpleText(text, vg.font('Actay', 'Light', 14), ScrW() * 0.5, ScrH() - sh(64), vg.color('FFFFFF', 70), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end, 'territory.hints')

