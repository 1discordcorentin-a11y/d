-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_speedmeter/shared.lua
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = Model("models/weapons/c_pistol.mdl")
SWEP.WorldModel = Model("models/nxserv/weapons/police_radar.mdl")
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("pistol")
end

function SWEP:Holster()
	self.tar = nil
	return true
end

function SWEP:Deploy()
	return true
end

function SWEP:FindTarget()
	local pl = self:GetOwner()
	if not IsValid(pl) then return end
	local trace = pl:GetEyeTrace()
	if trace.StartPos:DistToSqr(trace.HitPos) > DarkRP.Config.TrafficFines.RadarRange ^ 2 then return end
	local ent = trace.Entity
	while IsValid(ent) do
		if ent:IsCar() then return ent end
		ent = ent:GetParent()
	end
end

