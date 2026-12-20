-- oink.industries
-- lua source: addons/realistic-cardealer/lua/entities/rcd_reseller/cl_init.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.8.7 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function ENT:Draw()
    if not IsValid(RCD.LocalPlayer) then return end

    self:DrawModel()
	
    local pos = self:GetPos()
    
    if RCD.LocalPlayer:GetPos():DistToSqr(pos) < 800000 then
		local name = RCD.GetNWVariables("rcd_npc_name", self) or ""

		cam.Start3D2D(pos + RCD.Constants["vectorNPC"], Angle(0, RCD.LocalPlayer:EyeAngles().y-90, 90), 0.025)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

			surface.SetFont("RCD:Font:19")
			local size = surface.GetTextSize(name)*1.15

			draw.RoundedBox(0, -size/2, -2150, size, 250, RCD.Colors["blackpurple"])
			draw.RoundedBox(0, -size/2, -1930, size, 30, RCD.Colors["purple"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ec847403489b4dd09679f23ea32ea9a6540badc033569560fb0140b597d061a0

			draw.DrawText(name, "RCD:Font:19", 5, -2120, RCD.Colors["white"], TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

		cam.End3D2D()
	end 
end

