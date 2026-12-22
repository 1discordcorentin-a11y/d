-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_tablet_jump_pad.lua
if SERVER then AddCSLuaFile() end
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
local M = include("pp/air_support/devices/sh_multidevice.lua")
local MIN = Vector(-40, -40, 0)
local MAX = Vector(40, 40, 7)
local HEIGHT = 350
local LATERAL = 1.1
local TRIGGER_COOLDOWN = 0.45
local HOLOGRAM_HEIGHT = 44
local SWEEP_EXTENT = Vector(62, 62, 62)
local SWEEP_CENTER = Vector(0, 0, 22)
local SWEEP_LIMIT = 18
local PHYSICS_CLASS = {prop_physics = true, prop_physics_multiplayer = true}

D.FixedDefinition(ENT, "Plateforme de saut")
ENT.Model = M.Model.jump
ENT.PPLVSLiveries = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT.CanPPPrint()
	return M.Printable(M.Model.jump)
end

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "SpawnedAt")
	self:NetworkVar("Float", 1, "LaunchPulse")
end

if SERVER then
	local gravityConVar = GetConVar("sv_gravity")

	function ENT:Initialize()
		if not self.CanPPPrint() then self:Remove() return end
		if not D.InitFixed(self, M.Model.jump, 0, 500, MIN, MAX) or not D.Track(self) then return end
		self:SetSpawnedAt(CurTime())
		self:SetLaunchPulse(-100)
		self:SetTrigger(true)
		self:UseTriggerBounds(true, 36)
		self:NextThink(CurTime() + 0.25 + self:EntIndex() % 8 * 0.014)
		M.PlayAt(self:LocalToWorld(Vector(0, 0, 8)), "jumpDeploy", 72)
		self.PPFinalsHum = M.PlayLoop(self, "jumpIdle", 0.42)
	end

	local function onFace(self, point)
		local pos = self:WorldToLocal(point)
		return math.abs(pos.x) <= 38 and math.abs(pos.y) <= 38 and pos.z >= -5 and pos.z <= HOLOGRAM_HEIGHT
	end

	local function impulse(velocity, axis, speed)
		local vertical = velocity:Dot(axis)
		return (velocity - axis * vertical) * LATERAL + axis * speed
	end

	local function readyPlayer(ply)
		return D.IsAvailablePlayer(ply) and ply:GetMoveType() == MOVETYPE_WALK and not ply:IsFrozen()
			and not (PP and PP.IsImmobilized and PP.IsImmobilized(ply))
			and not ply:GetNW2Bool("PPTabletZipActive", false) and not ply:GetNWBool("PP_RopeTravel", false)
			and not ply:GetNWBool("IsRappeling", false)
	end

	function ENT:PPOnEMPStart()
		if self.PPFinalsHum then self.PPFinalsHum:Stop() self.PPFinalsHum = nil end
	end

	function ENT:PPOnEMPEnd(_, reason)
		if reason ~= "expired" or self:IsMarkedForDeletion() then return end
		self.PPFinalsHum = M.PlayLoop(self, "jumpIdle", 0.42)
		self:NextThink(CurTime())
	end

	function ENT:Touch(actor)
		if PPGM.EMP.Active(self) then return end
		if not IsValid(actor) or actor:IsMarkedForDeletion() or actor == self then return end
		if CurTime() - self:GetSpawnedAt() < 0.25 or (actor.PPTabletNextPad or 0) > CurTime() then return end
		local playerActor, npc = actor:IsPlayer(), actor:IsNPC()
		local ragdoll = actor:IsRagdoll()
		if not playerActor and not npc and not ragdoll and not PHYSICS_CLASS[actor:GetClass()] then return end
		if not M.CanInteract(self, actor) then return end

		local now, axis = CurTime(), self:GetUp()
		local gravity = gravityConVar and gravityConVar:GetFloat() or 600
		local speed = math.sqrt(2 * (gravity > 0 and gravity or 600) * HEIGHT)
		local current = actor:GetVelocity()
		if current:Dot(axis) > speed * 0.5 then return end
		local origin = actor:GetPos()
		if not onFace(self, origin) and not onFace(self, actor:WorldSpaceCenter()) then return end
		local tone = "jumpPlayer"

		if playerActor then
			if not readyPlayer(actor) then return end
			local mins, maxs = actor:GetHull()
			local clearance = util.TraceHull({
				start = origin + axis * 2, endpos = origin + axis * 38,
				mins = mins, maxs = maxs, filter = {self, actor}, mask = MASK_PLAYERSOLID,
			})
			if clearance.Hit or clearance.StartSolid then return end
			actor:SetGroundEntity(NULL)
			actor:SetVelocity(impulse(current, axis, speed) - current)
			M.SpareLanding(actor)
		elseif npc then
			if actor:Health() <= 0 then return end
			actor:SetGroundEntity(NULL)
			actor:SetVelocity(impulse(current, axis, speed))
		elseif ragdoll then
			local launched = false
			for index = 0, math.min(actor:GetPhysicsObjectCount(), 24) - 1 do
				local phys = actor:GetPhysicsObjectNum(index)
				if IsValid(phys) and phys:IsMotionEnabled() then
					phys:Wake()
					phys:SetVelocity(impulse(phys:GetVelocity(), axis, speed))
					launched = true
				end
			end
			if not launched then return end
			tone = "jumpLight"
		else
			local phys = actor:GetPhysicsObject()
			if not IsValid(phys) or not phys:IsMotionEnabled() then return end
			phys:Wake()
			phys:SetVelocity(impulse(current, axis, speed))
			tone = phys:GetMass() >= 65 and "jumpHeavy" or "jumpLight"
		end

		actor.PPTabletNextPad = now + TRIGGER_COOLDOWN
		if now - self:GetLaunchPulse() >= 0.25 then M.PlayAt(self:GetPos(), tone, 78) end
		if self.PPTabletUsed then self:PPTabletUsed() end
		self:SetLaunchPulse(now)
	end

	ENT.StartTouch = ENT.Touch

	function ENT:Think()
		if PPGM.EMP.Active(self) then self:NextThink(PPGM.EMP.Until(self)) return true end
		-- An oriented contact probe is necessary when Source does not generate Touch for this VPhysics hull.
		local center = self:LocalToWorld(SWEEP_CENTER)
		local actors = ents.FindInBox(center - SWEEP_EXTENT, center + SWEEP_EXTENT)
		local count = #actors
		local cursor = count > 0 and (self.PPPadCursor or 0) % count or 0
		for _ = 1, math.min(count, SWEEP_LIMIT) do
			cursor = cursor % count + 1
			self:Touch(actors[cursor])
		end
		self.PPPadCursor = cursor
		self:NextThink(CurTime() + 0.08)

		return true
	end

	function ENT:OnRemove()
		if self.PPFinalsHum then self.PPFinalsHum:Stop() end
	end

	ENT.OnTakeDamage = D.DamageFixed
else
	local ring = Material("finals_zipline/jumppad_rings")
	local column = CreateMaterial("pp_tablet_jumppad_column", "UnlitGeneric", {
		["$basetexture"] = "vgui/white", ["$vertexalpha"] = 1,
		["$vertexcolor"] = 1, ["$additive"] = 1, ["$nocull"] = 1,
	})
	local VERTICES = 20
	local circle = {}
	local top = Vector(0, 0, 0.75 * HOLOGRAM_HEIGHT)
	for i = 1, VERTICES do
		local a = 2 * math.pi * i / VERTICES
		circle[i] = Vector(math.cos(a) * 35.3, math.sin(a) * 35.3, 5)
	end

	function ENT:Initialize()
		self:SetRenderBounds(Vector(-56, -56, -12), Vector(56, 56, HOLOGRAM_HEIGHT + 22))
	end

	function ENT:Draw()
		M.DrawGrowing(self, self:GetSpawnedAt(), 0.25)
	end

	local function vertex(pos, alpha)
		mesh.Position(pos)
		mesh.Color(105, 190, 255, alpha)
		mesh.AdvanceVertex()
	end

	function ENT:DrawTranslucent()
		if PPGM.EMP.Active(self) then return end
		local now = CurTime()
		local fade = math.Clamp((now - self:GetSpawnedAt() - 0.2) / 0.5, 0, 1)
		if fade == 0 or ring:IsError() then return end
		local kick = 1 - math.Clamp((now - self:GetLaunchPulse()) / 0.35, 0, 1)
		local up = self:GetUp()
		render.SetMaterial(column)
		mesh.Begin(MATERIAL_QUADS, VERTICES)
		for i = 1, VERTICES do
			local a, b = circle[i], circle[i % VERTICES + 1]
			vertex(self:LocalToWorld(a), 25 * fade * (1 + kick * 0.5))
			vertex(self:LocalToWorld(a + top), 0)
			vertex(self:LocalToWorld(b + top), 0)
			vertex(self:LocalToWorld(b), 25 * fade * (1 + kick * 0.5))
		end
		mesh.End()

		render.SetMaterial(ring)
		render.DrawQuadEasy(self:LocalToWorld(Vector(0, 0, 6)), up, 78, 78,
			Color(105, 190, 255, (190 + 65 * kick) * fade), 0)
		for i = 1, 3 do
			local phase = (now + (i - 1) / 3) % 1
			local size = 74 * (0.9 + 0.3 * phase)
			local alpha = 135 * (1 - phase)^1.7 * fade * (1 + kick)
			render.DrawQuadEasy(self:LocalToWorld(Vector(0, 0, 6 + phase * HOLOGRAM_HEIGHT)), up, size, size,
				Color(105, 190, 255, math.min(alpha, 255)), 0)
		end
	end
end

