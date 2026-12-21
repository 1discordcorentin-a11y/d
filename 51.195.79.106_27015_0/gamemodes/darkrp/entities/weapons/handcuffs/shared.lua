-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/handcuffs/shared.lua
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = Model("models/grinchfox/weapons/handcuffs/c_handcuffs.mdl")
SWEP.WorldModel = Model("models/grinchfox/weapons/handcuffs/w_handcuffs.mdl")
SWEP.DropModel = Model("models/grinchfox/weapons/handcuffs/dropped_handcuffs.mdl")
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ArrestDelay = 1.5
SWEP.FailDelay = 0.6

function SWEP:Initialize()
	--self:SetHoldType("pistol")
end

function SWEP:SecondaryAttack() end

function SWEP:Holster(new)
	if self:GetWorking() then
		if SERVER and not new:IsValid() then -- forced holster (when getting in a car)
			self:Reset()
			return true
		else
			return false
		end
	end
	if IsFirstTimePredicted() then
		self.Owner:EmitSound("weapons/weapon_holster" .. math.random(1, 3) .. ".wav", 50, 100)
	end
	return true
end

function SWEP:Deploy()
	self.failed = false
	self:SetFailed(false)
	if IsFirstTimePredicted() then
		self.Owner:EmitSound("weapons/weapon_deploy" .. math.random(1, 3) .. ".wav", 50, 100)
	end
	return true
end

function SWEP:Check(tar)
	tar = tar or self.tar
	return tar:IsValid() and not tar:GetCuffsState() and tar:Alive() and not self:GetOwner():IsDisabled(2) and self:GetOwner():GetPos():Distance(tar:GetPos()) <= 300 --[[and self:GetOwner():getEyeSightHitEntity(nil, nil, function(ent) return ent:GetNWEntity("Tased"):IsValid() and ent:GetNWEntity("Tased") == tar or ent == tar end)]]
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Working")
	self:NetworkVar("Bool", 1, "Failed")
end
