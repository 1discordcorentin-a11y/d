-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/sh_physics.lua
local pk3 = DarkRP.Minigames.PK3

local function touches(pad, pos, mins, maxs)
	local lo, hi = pos + mins, pos + maxs
	if hi.x < pad.mins.x or hi.y < pad.mins.y or hi.z < pad.mins.z then return false end
	if lo.x > pad.maxs.x + .1 or lo.y > pad.maxs.y + .1 or lo.z > pad.maxs.z + .1 then return false end

	for _, sides in ipairs(pad.brushes) do
		local overlap = true
		for _, side in ipairs(sides) do
			local n = side.normal
			local support = n.x * (n.x >= 0 and lo.x or hi.x)
				+ n.y * (n.y >= 0 and lo.y or hi.y) + n.z * (n.z >= 0 and lo.z or hi.z)
			if support > side.dist + .1 then overlap = false break end
		end
		if overlap then return true end
	end
	return false
end

function pk3.BindJumpPads(match, map)
	if #map.triggers == 0 then return end
	local gravity = GetConVar("sv_gravity")
	match:Hook("SetupMove", function(current, pl, mv)
		if current.state ~= "running" or not pl:Alive() or pl:GetMoveType() ~= MOVETYPE_WALK then return end
		if CLIENT and (pl ~= LocalPlayer() or pl:GetNWInt("match_instance") ~= current.serverInstanceId) then return end
		if SERVER and not table.iHasValue(current.players, pl) then return end
		-- Avoid non-predicted cooldown state: an already launched player is ascending.
		if mv:GetVelocity().z > 1 then return end
		local pos = mv:GetOrigin() - map.offset
		local mins, maxs
		if pl:Crouching() then mins, maxs = pl:GetHullDuck() else mins, maxs = pl:GetHull() end
		for _, pad in ipairs(map.triggers) do
			if touches(pad, pos, mins, maxs) then
				local delta = pad.target - pos
				local scale = pl:GetGravity()
				local g = gravity:GetFloat() * (scale == 0 and 1 or scale)
				if g <= 0 or delta.z <= 0 then return end
				local duration = math.sqrt(2 * delta.z / g)
				local velocity = Vector(delta.x / duration, delta.y / duration, g * duration)
				pl:SetGroundEntity(NULL)
				mv:SetVelocity(velocity)
				if SERVER then sound.Play("nxrp/warsow_jumppad.ogg", mv:GetOrigin()) end
				return
			end
		end
	end)
end

