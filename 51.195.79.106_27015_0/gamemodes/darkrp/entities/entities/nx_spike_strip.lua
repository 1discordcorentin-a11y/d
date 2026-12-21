-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_spike_strip.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = CLIENT and DarkRP.getPhrase("spike_strip_name") or "Spike strip"
ENT.Spawnable = false
ENT.PhysgunDisabled = true
ENT.PhysgunPickup = false
ENT.ToolgunDisabled = true
ENT.GravGunPickup = false
ENT.GravGunPunt = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.CanPocket = false

local modelMins = Vector(-12, -6, 0)
local foldedMaxs = Vector(12, 6, 9)

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Officer")
	self:NetworkVar("Bool", 0, "Deployed")
end

local function canOperate(pl)
	return IsValid(pl) and pl:IsPlayer() and pl:Alive() and pl:isPolice() and not pl:InVehicle() and not pl:IsRPSuspended()
end

function ENT:CanUse(pl)
	return pl == self:GetOfficer() and canOperate(pl) and pl:GetShootPos():DistToSqr(self:GetPos()) <= 100 ^ 2
end

if CLIENT then
	local function resetVisual(self)
		self.deployTarget = nil
		-- The tip can enter the view while the controller is still off screen.
		self:SetRenderBounds(self:GetModelBounds())
	end

	ENT.Initialize = resetVisual
	hook.Add("NotifyShouldTransmit", "NxSpikeStripPose", function(ent, transmitting)
		if transmitting and ent:GetClass() == "nx_spike_strip" then resetVisual(ent) end
	end)

	function ENT:Draw()
		local target = self:GetDeployed() and 1 or 0
		local now = CurTime()
		local pose = self.deployTarget or target
		if self.deployTarget ~= nil and self.deploySince then
			pose = math.Approach(self.deployFrom, pose, (now - self.deploySince) * (pose == 1 and 5 or 1.5))
		end

		if target ~= self.deployTarget then
			self.deployTarget, self.deployFrom, self.deploySince = target, pose, now
		end
		if pose == target then self.deploySince = nil end

		-- Source may reset the native pose without changing the replicated bool.
		if math.abs(self:GetPoseParameter("deploy") - pose) > .0001 then
			self:SetPoseParameter("deploy", pose)
			self:InvalidateBoneCache()
		end
		self:DrawModel()
	end

	function ENT:UseTooltip()
		return DarkRP.getPhrase("spike_strip_toggle_control")
	end

	return
end

local weaponClass = "nx_spike_strip_wep"

function ENT:Initialize()
	local pl = self.placer
	if not canOperate(pl) or (IsValid(pl.nxSpikeStrip) and pl.nxSpikeStrip ~= self) then
		self:Remove()
		return
	end

	pl.nxSpikeStrip = self
	self:SetOfficer(pl)
	self:SetModel("models/nxserv/spikestrip/road_strip.mdl")
	self:ResetSequence("idle")
	-- Traceable controller at the base. The extended arm is a spatial query,
	-- never a solid road obstacle. No movable physics object or helper SENT.
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_OBB)
	self:SetCollisionBounds(modelMins, foldedMaxs)
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	self:SetUseType(SIMPLE_USE)
end

util.AddNetworkString("NxSpikeStripPickup")
net.Receive("NxSpikeStripPickup", function(_, pl)
	local ent = pl.nxSpikeStrip
	if not IsValid(ent) or ent:IsMarkedForDeletion() or ent:GetDeployed() then return end
	if not ent:CanUse(pl) or pl:IsDisabled(2) or not pl:CouldUse(ent) then return end
	if not pl:HasWeapon(weaponClass) then pl:Give(weaponClass) end

	local weapon = pl:GetWeapon(weaponClass)
	if not IsValid(weapon) then return end
	weapon.isinloadout = true

	local effect = EffectData()
	effect:SetOrigin(ent:GetPos())
	util.Effect("cball_explode", effect)
	ent:Remove()
end)

function ENT:Use(pl)
	if not self:CanUse(pl) or pl.nxSpikeStrip ~= self or self:IsMarkedForDeletion() then return end
	if pl:KeyDown(IN_WALK) then return end

	local deployed = not self:GetDeployed()
	self:SetDeployed(deployed)
	self:SetPoseParameter("deploy", deployed and 1 or 0)
	self.contacts = nil
	self:EmitSound(deployed and "vcmod/air_piston.wav" or "nxserv/spikestrip/retract.wav", 60, 100, 1, CHAN_ITEM)
	self:NextThink(CurTime())
end

-- The donor's pointy end starts five units along local +Y, not at the
-- housing's centre. Its 305-unit trigger is six units wide and two high.
local startPos, endPos = Vector(0, 5, 0), Vector(0, 310, 0)
local spikeMins, spikeMaxs = Vector(-3, 5, -1), Vector(3, 310, 1)
local searchMins, searchMaxs = Vector(-96, -96, -96), Vector(96, 96, 96)

local function suspended(pl)
	return IsValid(pl) and pl:IsRPSuspended()
end

local function entersStrip(pos, last)
	if last and last:WithinAABox(spikeMins, spikeMaxs) then return false end
	if pos:WithinAABox(spikeMins, spikeMaxs) then return true end
	if not last or last:DistToSqr(pos) > 96 ^ 2 then return false end
	return util.IntersectRayWithOBB(last, pos - last, vector_origin, angle_zero, spikeMins, spikeMaxs)
end

local function sampleCar(self, car, previous)
	-- Only garage and job vehicles carry carownerid. Sandbox/admin vehicles
	-- and match-owned race vehicles can both have IsDarkRPCar() == true.
	if not IsValid(car) or not car.carownerid or not car:IsCar() or not car:IsDarkRPCar() or car.matchDupeOwner then return end
	if suspended(car:GetDriver()) or suspended(car.carowner) then return end
	for _, seat in pairs(car.Seats or {}) do
		if IsValid(seat) and suspended(seat:GetDriver()) then return end
	end

	local contacts = {}
	for index = 0, (car:GetWheelCount() or 0) - 1 do
		local point, _, grounded = car:GetWheelContactPoint(index)
		if grounded and point then
			local pos = self:WorldToLocal(point)
			contacts[index] = pos
			if entersStrip(pos, previous and previous[index]) then DarkRP.punctureCarWheel(car, index) end
		end
	end
	return contacts
end

function ENT:Think()
	if not self:GetDeployed() then return end
	local pl = self.placer
	if not IsValid(pl) or pl.nxSpikeStrip ~= self or not pl:isPolice() or pl:IsRPSuspended() then
		self.contacts = nil
		return
	end

	local previous = self.contacts or {}
	self.contacts = {}
	for _, car in ipairs(ents.FindAlongRay(self:LocalToWorld(startPos), self:LocalToWorld(endPos), searchMins, searchMaxs)) do
		self.contacts[car] = sampleCar(self, car, previous[car])
	end
	self:NextThink(CurTime())
	return true
end

function ENT:OnRemove()
	local pl = self.placer
	if IsValid(pl) and pl.nxSpikeStrip == self then pl.nxSpikeStrip = nil end
end

local function removeOwnedStrips(pl)
	for _, strip in ipairs(ents.FindByClass("nx_spike_strip")) do
		if IsValid(strip) and strip.placer == pl and not strip:IsMarkedForDeletion() then strip:Remove() end
	end
end

hook.Add("OnPlayerChangedTeam", "NxSpikeStrip", function(pl, oldTeam, newTeam)
	if oldTeam == newTeam then return end

	local job = RPExtraTeams[oldTeam]
	if job and job.police and not job.mayor then removeOwnedStrips(pl) end
end)
hook.Add("PlayerDisconnected", "NxSpikeStrip", removeOwnedStrips)

