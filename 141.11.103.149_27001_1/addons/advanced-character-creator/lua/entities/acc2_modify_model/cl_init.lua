-- oink.industries
-- lua source: addons/advanced-character-creator/lua/entities/acc2_modify_model/cl_init.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

include("shared.lua")

function ENT:Draw()
    if not IsValid(ACC2.LocalPlayer) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

    self:DrawModel()
	
    local pos = self:GetPos()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
    
    if ACC2.LocalPlayer:GetPos():DistToSqr(pos) < 800000 then
		local name = ACC2.GetSetting("npcWardrobeName", "string") or ""

		cam.Start3D2D(pos + ACC2.Constants["vectorNPC"], Angle(0, ACC2.LocalPlayer:EyeAngles().y-90, 90), 0.025)

			surface.SetFont("ACC2:Font:20")
			local size = surface.GetTextSize(name)*1.15

			draw.RoundedBox(0, -size/2, -2150, size, 250, ACC2.Colors["blackpurple"])
			draw.RoundedBox(0, -size/2, -1930, size, 30, ACC2.Colors["purple"])

			draw.DrawText(name, "ACC2:Font:20", 5, -2120, ACC2.Colors["white"], TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

		cam.End3D2D()
	end 
end

