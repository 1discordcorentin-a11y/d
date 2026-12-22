-- oink.industries
-- lua source: lua/autorun/client/gmodrp_nlr.lua
local gold = Color(250, 197, 103)
local background = Color(0, 0, 0, 120)
local border = Color(250, 197, 103, 50)
local wallColor = Color(255, 94, 85, 100)
local barrier
local boxSize, boxMins, boxMaxs
local timerSecond, timerText, timerWidth
local title = "Покиньте NLR зону"
local titleFont, timerFont, titleWidth
local accent = Color(255, 94, 85)

surface.CreateFont("GmodRP.NLR.Wall.Title", {font = "Montserrat Bold", size = 48, extended = true})
surface.CreateFont("GmodRP.NLR.Wall.Text", {font = "Montserrat SemiBold", size = 22, extended = true})

local function GetZone()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local zone = ply:GetNetVar("NLR")
    if zone and zone.Time > CurTime() then return zone, ply end
end

local function GetTimerText(zone)
    local remaining = math.max(0, math.ceil(zone.Time - CurTime()))
    if timerSecond ~= remaining then
        timerSecond = remaining
        timerText = string.format("До окончания: %02d:%02d", math.floor(remaining / 60), remaining % 60)
        timerWidth = nil
    end
    return timerText
end

hook.Add("OnScreenSizeChanged", "GmodRP.NLR.Fonts", function()
    titleFont, timerFont, timerWidth = nil, nil, nil
end)

local function GetBarrierMaterial()
    if barrier then return barrier end
    local texture = GetRenderTarget("gmodrp_nlr_barrier", 128, 128)
    render.PushRenderTarget(texture)
    render.Clear(255, 255, 255, 24, true, true)
    cam.Start2D()
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 70)
    for x = -128, 128, 64 do
        surface.DrawPoly({
            {x = x, y = 0}, {x = x + 20, y = 0},
            {x = x + 148, y = 128}, {x = x + 128, y = 128}
        })
    end
    cam.End2D()
    render.PopRenderTarget()
    barrier = CreateMaterial("GmodRP.NLR.Barrier", "UnlitGeneric", {
        ["$basetexture"] = texture:GetName(),
        ["$translucent"] = "1",
        ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1",
        ["$nocull"] = "1"
    })
    return barrier
end

local wallNormals = {Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0)}
local wallAngles = {}
for i, normal in ipairs(wallNormals) do
    wallAngles[i] = Angle(0, normal:Angle().y + 90, 90)
end

hook.Add("PostDrawTranslucentRenderables", "GmodRP.NLR.Boundary", function(depth, sky)
    if depth or sky then return end
    local zone, ply = GetZone()
    if not zone then return end
    local playerPos, center = ply:GetPos(), zone.Pos
    if playerPos:DistToSqr(center) > 2250000 then return end
    local size = rp.NLRHalfSize
    if size ~= boxSize then
        boxSize = size
        boxMins, boxMaxs = Vector(-size, -size, -size), Vector(size, size, size)
    end
    render.SetMaterial(GetBarrierMaterial())
    render.DrawBox(center, angle_zero, boxMins, boxMaxs, wallColor)

    local eye = EyePos()
    local dx, dy = eye.x - center.x, eye.y - center.y
    local alongX = math.abs(dx) >= math.abs(dy)
    local distance = alongX and dx or dy
    local side = alongX and 1 or 3
    if distance < 0 then side = side + 1 end
    local outside = math.abs(distance) >= size
    local normal = wallNormals[side]
    local offset = size + (outside and 0.5 or -0.5)
    local facing = outside and side or (side % 2 == 1 and side + 1 or side - 1)
    local z = math.Clamp(playerPos.z + 48, center.z - size + 32, center.z + size - 32)
    cam.Start3D2D(Vector(center.x + normal.x * offset, center.y + normal.y * offset, z), wallAngles[facing], 0.35)
    draw.RoundedBox(14, -300, -84, 600, 168, background)
    draw.SimpleText("NLR ЗОНА", "GmodRP.NLR.Wall.Title", 0, -42, gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Возвращение запрещено", "GmodRP.NLR.Wall.Text", 0, 4, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(GetTimerText(zone), "GmodRP.NLR.Wall.Text", 0, 46, gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end)

hook.Add("RenderScreenspaceEffects", "GmodRP.NLR.Warning", function()
    local zone, ply = GetZone()
    if not zone or not ply:InNLRZone() then return end
    local pulse = (math.sin(RealTime() * math.pi) + 1) / 2
    surface.SetDrawColor(0, 0, 0, 45 + pulse * 195)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)

hook.Add("HUDPaint", "GmodRP.NLR.Timer", function()
    local zone, ply = GetZone()
    if not zone or not ply:InNLRZone() then return end
    local scale = math.min(ScrW() / 1920, ScrH() / 1080)
    local timer = GetTimerText(zone)
    if not titleFont then
        titleFont = vg.font("Montserrat", "Bold", 26)
        timerFont = vg.font("Montserrat", "SemiBold", 18)
        surface.SetFont(titleFont)
        titleWidth = surface.GetTextSize(title)
    end
    if not timerWidth then
        surface.SetFont(timerFont)
        timerWidth = surface.GetTextSize(timer)
    end
    local width = math.max(titleWidth, timerWidth) + 48 * scale
    local height = 96 * scale
    local center = ScrW() / 2
    local x, y = center - width / 2, ScrH() * 0.72
    local pulse = (math.sin(RealTime() * math.pi) + 1) / 2
    accent.a = 100 + pulse * 155

    RNDX.Draw(10 * scale, x, y, width, height, background, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(10 * scale, x, y, width, height, border, scale, RNDX.SHAPE_FIGMA)
    draw.SimpleText(title, titleFont, center, y + 30 * scale, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(timer, timerFont, center, y + 65 * scale, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

