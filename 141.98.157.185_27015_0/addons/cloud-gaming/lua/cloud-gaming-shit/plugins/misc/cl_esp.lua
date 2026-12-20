-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_esp.lua
local skeleton = {
	{ S = "ValveBiped.Bip01_Head1", E = "ValveBiped.Bip01_Neck1" },
	{ S = "ValveBiped.Bip01_Neck1", E = "ValveBiped.Bip01_Spine4" },
	{ S = "ValveBiped.Bip01_Spine4", E = "ValveBiped.Bip01_Spine2" },
	{ S = "ValveBiped.Bip01_Spine2", E = "ValveBiped.Bip01_Spine1" },
	{ S = "ValveBiped.Bip01_Spine1", E = "ValveBiped.Bip01_Spine" },
	{ S = "ValveBiped.Bip01_Spine", E = "ValveBiped.Bip01_Pelvis" },
	{ S = "ValveBiped.Bip01_Spine2", E = "ValveBiped.Bip01_L_UpperArm" },
	{ S = "ValveBiped.Bip01_L_UpperArm", E = "ValveBiped.Bip01_L_Forearm" },
	{ S = "ValveBiped.Bip01_L_Forearm", E = "ValveBiped.Bip01_L_Hand" },
	{ S = "ValveBiped.Bip01_Spine2", E = "ValveBiped.Bip01_R_UpperArm" },
	{ S = "ValveBiped.Bip01_R_UpperArm", E = "ValveBiped.Bip01_R_Forearm" },
	{ S = "ValveBiped.Bip01_R_Forearm", E = "ValveBiped.Bip01_R_Hand" },
	{ S = "ValveBiped.Bip01_Pelvis", E = "ValveBiped.Bip01_L_Thigh" },
	{ S = "ValveBiped.Bip01_L_Thigh", E = "ValveBiped.Bip01_L_Calf" },
	{ S = "ValveBiped.Bip01_L_Calf", E = "ValveBiped.Bip01_L_Foot" },
	{ S = "ValveBiped.Bip01_L_Foot", E = "ValveBiped.Bip01_L_Toe0" },
	{ S = "ValveBiped.Bip01_Pelvis", E = "ValveBiped.Bip01_R_Thigh" },
	{ S = "ValveBiped.Bip01_R_Thigh", E = "ValveBiped.Bip01_R_Calf" },
	{ S = "ValveBiped.Bip01_R_Calf", E = "ValveBiped.Bip01_R_Foot" },
	{ S = "ValveBiped.Bip01_R_Foot", E = "ValveBiped.Bip01_R_Toe0" },
}

local uiForeground, uiBackground = Color(240, 240, 255, 255), Color(20, 20, 20, 120)
local uiForeground2, uiBackground2 = Color(255, 133, 51), Color(92, 92, 92, 120)

CreateClientConVar("cg_esp_r", "255", true, false)
CreateClientConVar("cg_esp_g", "0", true, false)
CreateClientConVar("cg_esp_b", "0", true, false)

CreateClientConVar("cg_esp_ally_r", "0", true, false)
CreateClientConVar("cg_esp_ally_g", "255", true, false)
CreateClientConVar("cg_esp_ally_b", "0", true, false)

local pairs = pairs
local surface_DrawLine = surface.DrawLine
local IsValid = IsValid
local surface_SetDrawColor = surface.SetDrawColor
local draw_RoundedBox = draw.RoundedBox
local draw_WordBox = draw.WordBox
local team_GetColor = team.GetColor
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local math_Round = math.Round
local CurTime = CurTime

-- Optional sk_r, sk_g, sk_b: skeleton line colour (e.g. ally ESP uses cg_esp_ally_* via caller)
function Cloud.DrawESP(e, draw_info, draw_skeleton, hide_rank, sk_r, sk_g, sk_b)
	if (LocalPlayer().FlashbangBlindEnd or 0) > CurTime() then return end

	local r, g, b
	if sk_r != nil && sk_g != nil && sk_b != nil then
		r, g, b = sk_r, sk_g, sk_b
	else
		r = GetConVar("cg_esp_r"):GetInt()
		g = GetConVar("cg_esp_g"):GetInt()
		b = GetConVar("cg_esp_b"):GetInt()
	end
	if draw_skeleton then
		for k, v in pairs(skeleton) do
			local bone_s, bone_e = e:LookupBone(v.S), e:LookupBone(v.E)
			if !bone_s or !bone_e then return end
			local spos, epos = e:GetBonePosition(bone_s):ToScreen(), e:GetBonePosition(bone_e):ToScreen()
			surface_SetDrawColor(r, g, b, 255)
			surface_DrawLine(spos.x, spos.y, epos.x, epos.y)
		end
	end
	if draw_info then
		local ply = e
		if not IsValid(ply) then end

		local pos = ply:GetShootPos():ToScreen()
		if not pos.visible then return end

		local x, y = pos.x, pos.y - 60
		draw_WordBox(2, x, y, ply:Nick(), "UiBold", uiBackground, uiForeground)
		y = y + 20
		draw_WordBox(2, x, y, "Health: " .. ply:Health(), "UiBold", uiBackground, uiForeground)
		y = y + 20
		if !hide_rank then
			draw_WordBox(2, x, y, ply:GetUserGroup(), "UiBold", uiBackground, uiForeground)
			y = y + 20
		end
		draw_RoundedBox(2, x, y, 12, 12, team_GetColor(ply:Team()))
	end
end

local distance
local next_distance_update 
function Cloud.DrawDistanceToEnt(ent, update_interval)
	if LocalPlayer():Alive() && IsValid(ent) && ent:Alive() then
		if update_interval then
			if !next_distance_update || next_distance_update <= CurTime() then
				distance = math_Round(LocalPlayer():GetPos():DistToSqr(ent:GetPos()) / 10000)
				next_distance_update = CurTime() + update_interval
			end
		else
			distance = math_Round(LocalPlayer():GetPos():DistToSqr(ent:GetPos()) / 10000)
		end
		surface_SetFont("dank_ui.small")
		local w, h = surface_GetTextSize("Distance: " .. distance .. "m")
		draw_WordBox(2, ScrW() - w - 5, 0, "Distance: " .. distance .. "m", "dank_ui.small", uiBackground, uiForeground)
	end
end

function Cloud.DrawEntity(e)
	if not IsValid(e) then end

	local pos = e:GetPos():ToScreen()
	if not pos.visible then return end

	local x, y = pos.x, pos.y - 60
	draw_WordBox(2, x, y, e:GetClass() .. " [" .. e:EntIndex() .. "]", "UiBold", uiBackground2, uiForeground2)
	y = y + 20
	if IsValid(e:CPPIGetOwner()) and e:CPPIGetOwner():IsPlayer() then
		draw_WordBox(2, x, y, "Owner: " .. (e:CPPIGetOwner():NameID() or "N/A"), "UiBold", uiBackground2, uiForeground2)
	end
	-- draw_RoundedBox(2, x, y, 12, 12, team_GetColor(ply:Team()))
end

        -- hook.Add("HUDPaint", "ESP.Test", function()
		-- 	Cloud.DistanceToEnt(player.GetBots()[1])
        -- end)

        -- hook.Add("HUDPaint", "ESP.Test", function()
		-- 	for k, e in pairs(player.GetAll()) do
		-- 		Cloud.DrawESP(e, false, true)
		-- 	end
        -- end)
