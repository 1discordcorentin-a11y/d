-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/death_undertaker/cl_init.lua
include("shared.lua")


local ang, color_green = Angle(0, 0, 90), Color(127, 255, 127)

function ENT:Draw()
    self:DrawModel()
    local pos = self:GetPos()
    local status = self:GetStatus() or 0
    ang.y = (pos - EyePos()):Angle().y - 90
    cam.Start3D2D(pos + self:GetUp() * 30, ang, .2)
        draw.SimpleText("Могила", "DermaLarge", 0, -30, color_green, TEXT_ALIGN_CENTER)

        if status > CurTime() then
       		draw.SimpleText("До восстановления: "..math.Truncate(status - CurTime()),  "DermaLarge", 0, 0, color_green, TEXT_ALIGN_CENTER)
       	end
    cam.End3D2D()
end


