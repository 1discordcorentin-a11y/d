-- oink.industries
-- lua source: addons/darkrp_poleemploi/lua/entities/ent_polemploi/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local ply = LocalPlayer()
    if ply:GetPos():DistToSqr(self:GetPos()) > 600 * 600 then return end

    local t = PolEmploi.Types[self:GetJobType()]
    local title = t and t.Title or "Pôle Emploi"

    local pos = self:GetPos() + Vector(0, 0, 82 + math.sin(CurTime() * 2) * 1.5)
    local ang = Angle(0, (ply:EyePos() - pos):Angle().y + 90, 90)

    cam.Start3D2D(pos, ang, 0.1)
        draw.SimpleTextOutlined(title, "DermaLarge", 0, 0, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0))
        draw.SimpleTextOutlined("Appuyez sur E", "DermaDefaultBold", 0, 34, Color(255, 200, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0))
    cam.End3D2D()
end

