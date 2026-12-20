-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/rj_plasmanade_mini.lua
AddCSLuaFile()

ENT.Base = "rj_plasmanade"
ENT.Type = "anim"
ENT.PrintName = "Mini Plasma Nade"
ENT.Spawnable = false

if CLIENT then return end

local RADIUS = 256
local OPEN_TIME = 6

function ENT:CanReachDoor(door)
	local tr = util.TraceLine({
		start = self:GetPos(),
		endpos = door:NearestPoint(self:GetPos()),
		filter = function(ent) return ent != self && !ent:IsPlayer() end,
	})
	return !tr.Hit || tr.Entity == door
end

function ENT:ClosestReachableDoor()
	local pos = self:GetPos()
	local closest, closestDistance

	for _, ent in ipairs(ents.FindInSphere(pos, RADIUS)) do
		if ent.isFadingDoor && !ent.fadeActive && self:CanReachDoor(ent) then
			local distance = pos:DistToSqr(ent:NearestPoint(pos))
			if !closestDistance || distance < closestDistance then
				closest, closestDistance = ent, distance
			end
		end
	end

	return closest
end

function ENT:OpenFadingDoor()
	local door = self:ClosestReachableDoor()
	if !IsValid(door) then return end

	door:fadeActivate()
	timer.Simple(OPEN_TIME, function()
		if IsValid(door) && door.fadeActive then
			door:fadeDeactivate()
		end
	end)
end

function ENT:Explode()
	local pos = self:GetPos()
	util.ScreenShake(pos, 50, 50, 1, 250)

	if IsValid(self.Owner) then
		util.BlastDamage(IsValid(self.Inflictor) && self.Inflictor || self, self.Owner, pos, 250, 0)
	end

	local fx = EffectData()
	fx:SetOrigin(pos)
	util.Effect("plasmasplode", fx)

	self:EmitSound("ambient/energy/ion_cannon_shot" .. math.random(1, 3) .. ".wav", 90, 100)
	self:EmitSound("ambient/explosions/explode_" .. math.random(7, 9) .. ".wav", 90, 100)
	self:EmitSound("weapons/explode" .. math.random(3, 5) .. ".wav", 90, 85)

	self:OpenFadingDoor()
	self:Remove()
end

