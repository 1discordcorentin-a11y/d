-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_fuel/shared.lua
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.RefillOnPickup = true

SWEP.ViewModel = Model("models/weapons/v_slam.mdl")
SWEP.WorldModel = Model("models/props_junk/gascan001a.mdl")

game.AddAmmoType{name = "fuel"}

if SERVER then
	AddCSLuaFile("shared.lua")
	AddCSLuaFile("cl_init.lua")
	--resource.AddFile("materials/weapons/scarrefuel.vmt")
end

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "fuel"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("smg")

	if CLIENT then
		self.DripSound = CreateSound(self, "ambient/water/leak_1.wav")
		self:SetModelScale(.7, 0)
	end
end

function SWEP:Check(ent, includeFull)
	if IsValid(ent) and ent:GetClass() == "rp_generator" then
		return includeFull or not ent:GetRunning() and ent:GetFuel() < 100
	end

	if not IsValid(ent) or not (ent:IsCar() or ent:GetClass() == "helicopter") or not ent:IsDarkRPCar() then return false end
	if ent:GetClass() == "helicopter" and ent:GetNWBool("HelicopterDestroyed") then return false end

	return includeFull or ent:GetFuel() < 100
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + .1)

	if self:Ammo1() < 1 then return end

	local ent = util.TraceLine{start = self.Owner:GetShootPos(), endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 70, filter = {self.Owner, self}}.Entity
	if self:Check(ent) then
		if SERVER then
			ent:SetFuel(math.min(100, ent:GetFuel() + 1))
			self:TakePrimaryAmmo(1)
			--[[
			if self:Ammo1() < 1 then
				self:Remove()
			end
			]]
		end
		if CLIENT then
			if not self.DoAnim then
				self.DripSound:Play()
				self.DoAnim = true
			end
			self.DripSound:ChangePitch(80 + (1 - self:Ammo1() * .01) * 40, .1)
		end
	end
end

function SWEP:SecondaryAttack() end

function SWEP:Holster()
	if self.DoAnim then
		self.DoAnim = nil
		self.DripSound:Stop()
	end

	return true
end

function SWEP:Deploy()
	return true
end

