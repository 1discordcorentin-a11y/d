-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/deathmatch/cl_deathmatch_death.lua
local minigames = DarkRP.Minigames
local Deathmatch = assert(minigames.scenarios.deathmatch, "Load the deathmatch class before its camera")
assert(Deathmatch.parent == DarkRP.MinigamesScenarios.BaseCombatScenario, "Deathmatch must inherit the combat base")

Deathmatch.FinishOnReload()

function Deathmatch:IsDefeated(pl)
	return IsValid(pl) and pl:GetNWBool("match_" .. self.scenarioId)
		and pl:GetNWFloat("match_defeated_until") > CurTime()
end

function Deathmatch:GetOrbit(pl, angles)
	local expires = pl:GetNWFloat("match_defeated_until")
	if not self.orbit or self.orbitExpires ~= expires then
		self.orbit = Angle(math.Clamp(angles.p, -20, 45), angles.y, 0)
		self.orbitExpires = expires
	end

	return self.orbit
end

function Deathmatch:InputMouseApply(_, x, y, angles)
	local pl = LocalPlayer()
	if not self:IsDefeated(pl) then return end

	local orbit = self:GetOrbit(pl, angles)
	orbit.y = (orbit.y - x * GetConVar("m_yaw"):GetFloat()) % 360
	orbit.p = math.Clamp(orbit.p + y * GetConVar("m_pitch"):GetFloat(), -20, 45)
	return true
end

function Deathmatch:Think()
	local pl = LocalPlayer()
	if not self:IsDefeated(pl) then self.orbit = nil return end

	local expires = pl:GetNWFloat("match_defeated_until")
	if self.deathSoundExpires == expires then return end

	self.deathSoundExpires = expires
	surface.PlaySound("nxrp/music/sa_deathcam.mp3")
end

function Deathmatch:CalcView(pl, _, angles, fov)
	if not self:IsDefeated(pl) then return end

	local ragdoll = pl:GetRagdollEntity()
	local focus = pl:WorldSpaceCenter()
	if IsValid(ragdoll) then
		local bone = ragdoll:LookupBone("ValveBiped.Bip01_Spine2")
		local physBone = bone and ragdoll:TranslateBoneToPhysBone(bone) or 0
		local phys = ragdoll:GetPhysicsObjectNum(math.max(0, physBone))
		-- Render bones can still be at the origin on the ragdoll's first frame.
		if IsValid(phys) then focus = phys:GetPos() end
	end

	focus = focus + Vector(0, 0, 16)
	local viewAngles = pl == LocalPlayer() and self:GetOrbit(pl, angles)
		or Angle(math.Clamp(angles.p, -20, 45), angles.y, 0)
	local trace = util.TraceHull({
		start = focus,
		endpos = focus - viewAngles:Forward() * 120 + Vector(0, 0, 24),
		mins = Vector(-4, -4, -4),
		maxs = Vector(4, 4, 4),
		filter = {pl, ragdoll},
		mask = MASK_SOLID,
	})
	return {origin = trace.HitPos, angles = (focus - trace.HitPos):Angle(), fov = fov, drawviewer = true}
end

function Deathmatch:HideViewModel()
	if self:IsDefeated(LocalPlayer()) then return true end
end

function Deathmatch:HUDShouldDraw(name)
	if name == "CHudCrosshair" and self:IsDefeated(LocalPlayer()) then return false end
end

