-- oink.industries
-- lua source: addons/pulse_policeprogression/lua/entities/pprog_armory/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local lp = LocalPlayer()
    if lp:GetPos():DistToSqr(self:GetPos()) > 400 * 400 then return end

    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 14)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)

    cam.Start3D2D(pos, ang, 0.1)
        draw.SimpleTextOutlined("ARMURERIE POLICE", "PPROG_Arm3D", 0, 0, Color(70, 150, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3, Color(0, 0, 0, 220))
        draw.SimpleTextOutlined("[E] pour ouvrir", "PPROG_ArmTitle", 0, 8, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, Color(0, 0, 0, 220))
    cam.End3D2D()
end

