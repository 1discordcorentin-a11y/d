-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/skill_functions/cl_cp.lua
local red = Color(255, 0, 0)
local mat = Material("icon16/cancel.png")
local player_GetAll = player.GetAll
local wanted_players = {}
local next_update
hook.Add("HUDPaint", "Skills.WantedMarker", function()
	if !GAMEMODE.CivilProtection[LocalPlayer():Team()] then return end
	if !Cloud.Skills.HasSkill("wanted_markers") then return end
	if LocalPlayer():InEvent() then return end
	for ply, pos in pairs(wanted_players) do
		if !ply:isWanted() then continue end
		local point = (pos + Vector(0, 0, 50)):ToScreen()
		local dist = pos:DistToSqr(LocalPlayer():GetPos())
		if dist > 35000000 then continue end
		if dist < 250000 then continue end
		surface.SetDrawColor(255,255,255)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(point.x - 5, point.y - 5, 10, 10)
	end
	if next_update && next_update > CurTime() then
		return
	end
	next_update = CurTime() + 2
	table.Empty(wanted_players)
	for k, v in pairs(player_GetAll()) do
		if v == LocalPlayer() then continue end
		if v:isWanted() then
			wanted_players[v] = v:GetPos()
		end
	end
end)

function SkillFunc.BountyMarker(ply, hunter)
	if !hunter then 
		hook.Remove("HUDPaint", "Skills.BountyMarker")
		return 
	end

	hook.Add("HUDPaint", "Skills.BountyMarker", function()
		local hunter = CP.GetBountyHunter()

		if !hunter || !IsValid(hunter) then
			hook.Remove("HUDPaint", "Skills.BountyMarker")
		end

		if IsValid(hunter) then
			Cloud.DrawDistanceToEnt(hunter, 2)
		end
	end)
end
