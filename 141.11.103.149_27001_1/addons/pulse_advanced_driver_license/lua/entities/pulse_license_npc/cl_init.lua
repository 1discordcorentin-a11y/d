-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/entities/pulse_license_npc/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()
end

function ENT:DrawTranslucent()
    local eye = EyePos()
    local pos = self:GetPos() + Vector(0, 0, 84)
    local dist = eye:DistToSqr(pos)
    if dist > 600 * 600 then return end
    local alpha = math.Clamp(255 - (math.sqrt(dist) - 400) * 1.2, 0, 255)
    local a = (eye - pos):Angle()
    local acc = PulseDL and PulseDL.GetAccent() or Color(56, 132, 255)

    cam.Start3D2D(pos + Vector(0, 0, math.sin(CurTime() * 2) * 1.5), Angle(0, a.y + 90, 90), 0.08)
        local w, h = 520, 120
        draw.RoundedBox(24, -w / 2, -h / 2, w, h, Color(14, 16, 22, alpha * 0.85))
        draw.RoundedBoxEx(24, -w / 2, -h / 2, 12, h, Color(acc.r, acc.g, acc.b, alpha), true, false, true, false)
        draw.SimpleText("Moniteur d'auto-école", "PulseDL.3D", 0, -14, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Appuyez sur [E] pour parler", "PulseDL.3Dsmall", 0, 34, Color(acc.r, acc.g, acc.b, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

