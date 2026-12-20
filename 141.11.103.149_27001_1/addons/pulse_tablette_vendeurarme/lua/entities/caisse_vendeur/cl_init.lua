-- oink.industries
-- lua source: addons/pulse_tablette_vendeurarme/lua/entities/caisse_vendeur/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()
    local lp = LocalPlayer()
    if lp:GetPos():DistToSqr(self:GetPos()) > 400 ^ 2 then return end
    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 10)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.1)
        draw.SimpleTextOutlined("Commande (" .. self:GetNWInt("TV_Count", 0) .. " article(s))", "DermaLarge", 0, 0, color_white, 1, 1, 2, color_black)
        draw.SimpleTextOutlined("Appuie sur E pour récupérer", "DermaDefaultBold", 0, 30, Color(10,132,255), 1, 1, 1, color_black)
    cam.End3D2D()
end

