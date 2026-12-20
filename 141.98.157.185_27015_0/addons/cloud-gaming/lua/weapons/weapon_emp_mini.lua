-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_emp_mini.lua
AddCSLuaFile()

SWEP.Base = "weapon_emp"
SWEP.PrintName = "Mini EMP Grenade"
SWEP.Spawnable = true

if CLIENT then return end

local THROW_SCALE = 0.3

function SWEP:CreateGrenade()
	if !IsValid(self.Owner) || !IsValid(self.Weapon) then return end

	local ent = ents.Create("rj_plasmanade_mini")
	if !IsValid(ent) then return end

	ent.Owner = self.Owner
	ent.Inflictor = self.Weapon
	ent:SetOwner(self.Owner)

	local eyeang = self.Owner:GetAimVector():Angle()
	ent:SetPos(self.Owner:GetShootPos() + eyeang:Right() * 4 + eyeang:Up() * 4)
	ent:SetAngles(self.Owner:GetAngles())
	ent:SetPhysicsAttacker(self.Owner)
	ent:Spawn()

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetVelocity(self.Owner:GetAimVector() * self.ThrowVel * THROW_SCALE + self.Owner:GetVelocity() * 0.75)
	end
end

