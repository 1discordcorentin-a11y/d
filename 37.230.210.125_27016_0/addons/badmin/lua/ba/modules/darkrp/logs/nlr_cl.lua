-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/logs/nlr_cl.lua
-- [GMRP] GMRP-101: новый вид зоны NLR в палитре игрового UI (акцент #ff3541,
-- тёмный #111111). Было: непрозрачная пульсирующая пурпурно-синяя сфера на весь
-- радиус + надпись «NLR: <сек>» шрифтом 150. Стало:
--   * кольцо по земле (трасса вниз от точки смерти) + слабая заливка внутри и
--     мягкая полоса у края — ОДИН динамический mesh на зону;
--   * едва заметный купол, видимый и изнутри (обратный cull);
--   * компактная плашка «NLR m:ss» над точкой смерти, повёрнута к игроку;
--   * всё гаснет с дистанцией, а пока игрок ВНУТРИ зоны — пульсирует прозрачность.
-- Зону и время задаёт сервер (nlr_sv.lua), netvar 'NLR' видит только владелец.

surface.CreateFont('NLR.Pill', {
    size = 64,
    weight = 800,
    antialias = true,
    extended = true,
    font = 'Tahoma' -- [fastrp] Finlandica на fastrp не раздаётся
})

local ZONE_RADIUS = math.sqrt(122500) -- = maxDist в nlr_sh.lua (InNLRZone)
local DRAW_DIST = 1500                -- дальше зону не рисуем вовсе
local FADE_DIST = 600                 -- последние 600 юнитов — плавное затухание
local LABEL_DIST = 1200
local LABEL_LIFT = 64
local LABEL_SCALE = 0.15
local SEGMENTS = 48
local RING_HALF = 3                   -- полутолщина кольца
local BAND = 40                       -- ширина мягкой полосы у края внутри
local GROUND_LIFT = 2                 -- над полом, чтобы не мерцало с ним

local RED_R, RED_G, RED_B = 255, 53, 65
local col_dome = Color(RED_R, RED_G, RED_B, 0)
local col_pill_bg = Color(17, 17, 17, 0)
local col_pill_line = Color(RED_R, RED_G, RED_B, 0)
local col_red_text = Color(RED_R, RED_G, RED_B, 0)
local col_white_text = Color(255, 255, 255, 0)

local cos_t, sin_t = {}, {}
for i = 0, SEGMENTS do
    local a = (i / SEGMENTS) * math.pi * 2
    cos_t[i] = math.cos(a)
    sin_t[i] = math.sin(a)
end

-- Высота пола под точкой смерти: запись в netvar не двигается, трасса — один раз
-- на запись (слабые ключи: после обновления netvar старые таблицы уйдут в GC).
local ground_cache = setmetatable({}, { __mode = 'k' })
local trace_out = {}
local trace_in = { mask = MASK_SOLID_BRUSHONLY, output = trace_out }

local function groundPos(nlrData)
    local cached = ground_cache[nlrData]
    if cached then return cached end

    local pos = nlrData.Pos
    trace_in.start = pos + Vector(0, 0, 16)
    trace_in.endpos = pos - Vector(0, 0, 512)
    util.TraceLine(trace_in)

    cached = (trace_out.Hit and trace_out.HitPos or pos) + Vector(0, 0, GROUND_LIFT)
    ground_cache[nlrData] = cached
    return cached
end

-- Выключатель — LocalPlayer():SetVar('ShowNLRSphere', false). nil = включено:
-- раньше флаг ставил только InitPostEntity, и после перезагрузки файла/позднего
-- InitPostEntity зоны молча не рисовались.
local function NLRZonesEnable()
    return LocalPlayer():GetVar('ShowNLRSphere') ~= false
end

-- Двусторонние треугольники: у mesh есть отсечение задних граней, а с какой
-- стороны на пол смотрит камера, зависит от сцены — дешевле выдать обе.
-- Один переиспользуемый Vector: mesh.Position копирует значение, а новый
-- Vector на каждую вершину — ~2k аллокаций на зону за кадр.
local vtx = Vector()
local function vert(x, y, z, a)
    vtx.x, vtx.y, vtx.z = x, y, z
    mesh.Position(vtx)
    mesh.Color(RED_R, RED_G, RED_B, a)
    mesh.AdvanceVertex()
end

local function tri(ax, ay, aa, bx, by, ba, cx, cy, ca, z)
    vert(ax, ay, z, aa) vert(bx, by, z, ba) vert(cx, cy, z, ca)
    vert(ax, ay, z, aa) vert(cx, cy, z, ca) vert(bx, by, z, ba)
end

-- Кольцо [r1..r2] с прозрачностью a1 у внутреннего края и a2 у внешнего.
local function ringStrip(cx, cy, z, r1, a1, r2, a2, i)
    local c0, s0, c1, s1 = cos_t[i], sin_t[i], cos_t[i + 1], sin_t[i + 1]
    local ix0, iy0 = cx + c0 * r1, cy + s0 * r1
    local ix1, iy1 = cx + c1 * r1, cy + s1 * r1
    local ox0, oy0 = cx + c0 * r2, cy + s0 * r2
    local ox1, oy1 = cx + c1 * r2, cy + s1 * r2

    tri(ix0, iy0, a1, ox0, oy0, a2, ox1, oy1, a2, z)
    tri(ix0, iy0, a1, ox1, oy1, a2, ix1, iy1, a1, z)
end

local TRIS_PER_SEGMENT = (1 + 2 + 2 + 2) * 2 -- заливка + полоса + 2 половины кольца, ×2 стороны

local function drawFloor(center, k)
    local cx, cy, z = center.x, center.y, center.z
    local r = ZONE_RADIUS
    local fill = math.floor(10 * k)
    local band = math.floor(70 * k)
    local ring = math.floor(235 * k)

    mesh.Begin(MATERIAL_TRIANGLES, SEGMENTS * TRIS_PER_SEGMENT)
    for i = 0, SEGMENTS - 1 do
        -- слабая заливка от центра до полосы
        local rb = r - BAND
        tri(cx, cy, fill,
            cx + cos_t[i] * rb, cy + sin_t[i] * rb, fill,
            cx + cos_t[i + 1] * rb, cy + sin_t[i + 1] * rb, fill, z)
        -- мягкая полоса: прозрачность растёт к краю
        ringStrip(cx, cy, z, rb, fill, r - RING_HALF, band, i)
        -- само кольцо: плотная середина, края гаснут (сглаживание без текстуры)
        ringStrip(cx, cy, z, r - RING_HALF, ring, r, ring, i)
        ringStrip(cx, cy, z, r, ring, r + RING_HALF, 0, i)
    end
    mesh.End()
end

local function formatTime(seconds)
    seconds = math.max(0, math.ceil(seconds))
    return string.format('%d:%02d', math.floor(seconds / 60), seconds % 60)
end

local label_angle = Angle(0, 0, 90)

local function drawLabel(center, time_left, k)
    local pos = center + Vector(0, 0, LABEL_LIFT)
    label_angle.y = EyeAngles().y - 90

    local title = 'NLR'
    local time_text = formatTime(time_left)

    surface.SetFont('NLR.Pill')
    local tw, th = surface.GetTextSize(title)
    local vw = surface.GetTextSize(time_text)

    local pad_x, gap, line = 28, 18, 4
    local h = th + 16
    local w = pad_x * 2 + tw + gap + vw
    local x, y = -math.floor(w / 2), -h
    local radius = math.floor(h / 2)

    col_pill_bg.a = 235 * k
    col_pill_line.a = 255 * k
    col_red_text.a = 255 * k
    col_white_text.a = 255 * k

    cam.Start3D2D(pos, label_angle, LABEL_SCALE)
        -- Обводка = красная подложка под тёмной заливкой (без «левой полосы»).
        draw.RoundedBox(radius, x, y, w, h, col_pill_line)
        draw.RoundedBox(radius - line, x + line, y + line, w - line * 2, h - line * 2, col_pill_bg)
        draw.SimpleText(title, 'NLR.Pill', x + pad_x, y + h / 2, col_red_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(time_text, 'NLR.Pill', x + pad_x + tw + gap, y + h / 2, col_white_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

local function PlayerDrawNLRZones(depth, skybox)
    if depth or skybox then return end
    -- второй проход в текстуру преломления воды пропускаем (rp.InWaterPass)
    if rp and rp.InWaterPass and rp.InWaterPass() then return end
    if not NLRZonesEnable() then return end

    local pl = LocalPlayer()
    local nlrs = pl:GetNetVar('NLR')
    if not nlrs then return end

    local pos = pl:GetPos()
    local now = CurTime()
    local pulse = 0.65 + 0.35 * (math.sin(now * 4) + 1) * 0.5
    local draw_sqr = DRAW_DIST * DRAW_DIST
    local zone_sqr = ZONE_RADIUS * ZONE_RADIUS

    for _, nlrData in ipairs(nlrs) do
        if not nlrData.On and nlrData.Pos then
            local dist_sqr = nlrData.Pos:DistToSqr(pos)

            if dist_sqr <= draw_sqr then
                local dist = math.sqrt(dist_sqr)
                local k = math.Clamp((DRAW_DIST - dist) / FADE_DIST, 0, 1)
                local inside = dist_sqr < zone_sqr
                if inside then k = k * pulse end

                local center = groundPos(nlrData)

                render.SetColorMaterial()
                drawFloor(center, k)

                -- Купол: снаружи еле виден, изнутри — тот же купол обратной
                -- стороной (иначе задние грани отсекаются и изнутри его нет).
                col_dome.a = (inside and 14 or 8) * k
                if inside then
                    render.CullMode(MATERIAL_CULLMODE_CW)
                    render.DrawSphere(center, ZONE_RADIUS, 24, 16, col_dome)
                    render.CullMode(MATERIAL_CULLMODE_CCW)
                else
                    render.DrawSphere(center, ZONE_RADIUS, 24, 16, col_dome)
                end

                if dist <= LABEL_DIST then
                    drawLabel(center, (nlrData.Time or now) - now, math.Clamp((LABEL_DIST - dist) / 300, 0, 1))
                end
            end
        end
    end
end

hook.Add('PostDrawTranslucentRenderables', 'NLRHUDSPHERE', PlayerDrawNLRZones)

-- [fastrp] Затемнение экрана в зоне NLR убрано 10.12.2026 по просьбе — остаются кольцо и плашка.
hook.Remove('HUDPaint', 'NLRHUD')
hook.Add('InitPostEntity', 'NLRDATA', function() LocalPlayer():SetVar('ShowNLRSphere', true) end)

