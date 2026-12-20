-- oink.industries
-- lua source: addons/advanced-character-creator/lua/entities/acc2_modify_character/cl_init.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function ENT:Draw()
    if not IsValid(ACC2.LocalPlayer) then return end

    self:DrawModel()
	
    local pos = self:GetPos()
    
    if ACC2.LocalPlayer:GetPos():DistToSqr(pos) < 800000 then
		local name = ACC2.GetSetting("npcModificationName", "string") or ""

		cam.Start3D2D(pos + ACC2.Constants["vectorNPC"], Angle(0, ACC2.LocalPlayer:EyeAngles().y-90, 90), 0.025)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

			surface.SetFont("ACC2:Font:20")
			local size = surface.GetTextSize(name)*1.15
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

			draw.RoundedBox(0, -size/2, -2150, size, 250, ACC2.Colors["blackpurple"])
			draw.RoundedBox(0, -size/2, -1930, size, 30, ACC2.Colors["purple"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

			draw.DrawText(name, "ACC2:Font:20", 5, -2120, ACC2.Colors["white"], TEXT_ALIGN_CENTER)

		cam.End3D2D()
	end 
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

