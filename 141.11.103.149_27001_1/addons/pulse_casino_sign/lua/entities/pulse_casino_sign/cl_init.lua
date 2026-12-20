-- oink.industries
-- lua source: addons/pulse_casino_sign/lua/entities/pulse_casino_sign/cl_init.lua

include("shared.lua")

-- POLICES
surface.CreateFont("PulseCasinoBig", {
    font = "Trebuchet MS",
    size = 270,
    weight = 900,
    antialias = true
})

surface.CreateFont("PulseCasinoBigGlow", {
    font = "Trebuchet MS",
    size = 270,
    weight = 900,
    antialias = true,
    blursize = 12
})

surface.CreateFont("PulseCasinoSub", {
    font = "Trebuchet MS",
    size = 44,
    weight = 700,
    antialias = true
})

-- DIMENSIONS DU PANNEAU
local W, H = 1300, 460

local GOLD = Color(255, 200, 60)
local RED = Color(255, 40, 70)

-- INITIALISATION
function ENT:Initialize()
    self:SetRenderBounds(
        Vector(-600, -600, -250),
        Vector(600, 600, 250)
    )
end

-- DESSIN DU PANNEAU
local function DrawFace(self, t)

    local text = self:GetSignText()
    local pulse = 0.75 + 0.25 * math.sin(t * 3)

    -- FOND ET CADRE
    draw.RoundedBox(32, -W / 2, -H / 2, W, H, Color(10, 6, 14, 250))

    draw.RoundedBox(32, -W / 2, -H / 2, W, 11, GOLD)
    draw.RoundedBox(32, -W / 2, H / 2 - 11, W, 11, GOLD)

    draw.RoundedBox(0, -W / 2, -H / 2 + 16, 11, H - 32, GOLD)
    draw.RoundedBox(0, W / 2 - 11, -H / 2 + 16, 11, H - 32, GOLD)

    -- AMPOULES
    local n = 0
    local step = 70

    local function bulb(x, y)

        n = n + 1

        local speed = 4 + (n * 7919 % 13) * 0.45
        local phase = (n * 104729 % 628) / 100

        local v = math.sin(t * speed + phase) *
                  math.sin(t * speed * 0.37 + phase * 2)

        local b = math.Clamp(0.5 + v * 0.9, 0.12, 1)

        draw.RoundedBox(
            12,
            x - 9.6,
            y - 9.6,
            19.2,
            19.2,
            Color(120 + 135 * b, 80 + 160 * b, 20 + 140 * b)
        )

        if b > 0.6 then

            draw.RoundedBox(
                20,
                x - 16,
                y - 16,
                32,
                32,
                Color(255, 220, 100, 90 * b)
            )

            draw.RoundedBox(
                3,
                x - 2.4,
                y - 16,
                4.8,
                32,
                Color(255, 245, 190, 120 * b)
            )

            draw.RoundedBox(
                3,
                x - 16,
                y - 2.4,
                32,
                4.8,
                Color(255, 245, 190, 120 * b)
            )
        end
    end

    for x = -W / 2 + 40, W / 2 - 40, step do
        bulb(x, -H / 2 + 32)
    end

    for y = -H / 2 + 88, H / 2 - 88, step do
        bulb(W / 2 - 32, y)
    end

    for x = W / 2 - 40, -W / 2 + 40, -step do
        bulb(x, H / 2 - 32)
    end

    for y = H / 2 - 88, -H / 2 + 88, -step do
        bulb(-W / 2 + 32, y)
    end

    -- TEXTE NEON
    local col = Color(
        255 * pulse,
        40 * pulse,
        70 * pulse
    )

    for i = 1, 3 do
        draw.SimpleText(
            text,
            "PulseCasinoBigGlow",
            0,
            0,
            Color(col.r, col.g, col.b, 120),
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )
    end

    draw.SimpleText(
        text,
        "PulseCasinoBig",
        0,
        0,
        col,
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER
    )

    draw.SimpleText(
        text,
        "PulseCasinoBig",
        0,
        0,
        Color(255, 200, 210, 90),
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER
    )
end

-- RENDU 3D
function ENT:Draw()

    local t = CurTime()
    local pos = self:GetPos()
    local ang = self:GetAngles()

    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    -- FACE AVANT
    cam.IgnoreZ(true)

    cam.Start3D2D(pos + ang:Up() * 2, ang, 0.32)
        DrawFace(self, t)
    cam.End3D2D()

    cam.IgnoreZ(false)

    -- FACE ARRIERE
    local back = Angle(ang.p, ang.y, ang.r)
    back:RotateAroundAxis(back:Right(), 180)

    cam.IgnoreZ(true)

    cam.Start3D2D(pos - ang:Up() * 2, back, 0.32)
        DrawFace(self, t)
    cam.End3D2D()

    cam.IgnoreZ(false)
end

