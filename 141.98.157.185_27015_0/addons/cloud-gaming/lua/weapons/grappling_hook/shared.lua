-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/grappling_hook/shared.lua
SWEP.Author              = "Wilton"
SWEP.Contact             = ""
SWEP.Purpose             = ""
SWEP.Instructions        = "Left click: hook. Left click again: let go. Right click: put down who you're carrying. R: upgrades."
SWEP.Category = "Roast's SWEPs"

SWEP.Spawnable                  = true
SWEP.AdminSpawnable             = false

SWEP.ViewModel = Model("models/cg/grapple/v_grapple.mdl")
SWEP.WorldModel = Model("models/cg/grapple/w_grapple.mdl")
SWEP.ViewModelFOV = 62
SWEP.UseHands = true
SWEP.HoldType                   = "pistol"
SWEP.m_WeaponDeploySpeed = 255

SWEP.Primary.ClipSize           = 1
SWEP.Primary.DefaultClip        = 1
SWEP.Primary.Automatic          = false
SWEP.Primary.Ammo               = "none"

SWEP.Secondary.ClipSize         = -1
SWEP.Secondary.DefaultClip      = -1
SWEP.Secondary.Automatic        = false
SWEP.Secondary.Ammo             = "none"

SWEP.Range = 900
SWEP.LongRange = 1350
SWEP.PullSpeed = 135
SWEP.PullLift = 75
SWEP.PullInterval = 0.25
SWEP.PullCount = 20
SWEP.FireDelay = 0.25
SWEP.SkyMinUp = 0.7071

SWEP.LONG_CABLE = 1
SWEP.SKY_HOOK = 2

local FireSound = Sound("cg/grapple/grapple_fire.wav")
local RetractSound = Sound("cg/grapple/grapple_retract.wav")
local bodygroupCache = {}

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Hooked")
	self:NetworkVar("Vector", 0, "HookPos")
	self:NetworkVar("Int", 0, "Upgrades")
	self:NetworkVar("Float", 0, "IdleTime")
	self:NetworkVar("Entity", 0, "Rider")
	self:NetworkVar("Entity", 1, "HookProp")
	self:NetworkVar("Vector", 1, "HookOffset")
end

function SWEP:HasUpgrade(flag)
	return bit.band(self:GetUpgrades(), flag) != 0
end

function SWEP:GetRange()
	return self:HasUpgrade(self.LONG_CABLE) && self.LongRange || self.Range
end

function SWEP:DoTrace()
	local trace = {}
	trace.start = self.Owner:GetShootPos()
	trace.endpos = trace.start + (self.Owner:GetAimVector() * self:GetRange())
	trace.filter = { self.Owner, self.Weapon }
	self.Tr = util.TraceLine( trace )
end

function SWEP:CanHookSky()
	return self:HasUpgrade(self.SKY_HOOK) && !self.SkyUsed && self.Owner:GetAimVector().z >= self.SkyMinUp
end

function SWEP:FindAnchor()
	self:DoTrace()
	local tr = self.Tr
	if tr.Hit && !tr.HitSky then
		return tr.HitPos, false, tr.Entity
	end
	if (tr.HitSky || !tr.Hit) && self:CanHookSky() then
		return tr.HitPos, true
	end
end

function SWEP:SetAnchor(pos, ent)
	local prop = NULL
	if IsValid(ent) && ent:GetClass() == "prop_physics" then
		prop = ent
		self:SetHookOffset(ent:WorldToLocal(pos))
	end
	self:SetHookPos(pos)
	self:SetHookProp(prop)
end

function SWEP:GetAnchorPos()
	local prop = self:GetHookProp()
	if IsValid(prop) then
		return prop:LocalToWorld(self:GetHookOffset())
	end
	return self:GetHookPos()
end

function SWEP:PlayAnim(act)
	local vm = self.Owner:GetViewModel()
	self:SendWeaponAnim(act)
	if IsValid(vm) then
		self:SetIdleTime(CurTime() + vm:SequenceDuration())
	end
end

function SWEP:ApplyBodygroups(ent)
	local model = ent:GetModel()
	local groups = bodygroupCache[model]
	if !groups then
		groups = {drum = ent:FindBodygroupByName("drum"), hook = ent:FindBodygroupByName("hook")}
		bodygroupCache[model] = groups
	end
	if groups.drum >= 0 then ent:SetBodygroup(groups.drum, self:HasUpgrade(self.LONG_CABLE) && 1 || 0) end
	if groups.hook >= 0 then ent:SetBodygroup(groups.hook, self:GetHooked() && 2 || (self:HasUpgrade(self.SKY_HOOK) && 1 || 0)) end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + self.FireDelay)
	if self:GetHooked() then
		self:Release()
		return
	end
	if SERVER then
		self:RefreshUpgrades()
	end
	local pos, sky, ent = self:FindAnchor()
	if !pos then return end
	if sky then
		self.SkyUsed = true
	end
	self:SetAnchor(pos, ent)
	self:SetHooked(true)
	self:PlayAnim(ACT_VM_PRIMARYATTACK)
	if IsFirstTimePredicted() then
		self:EmitSound(FireSound, 65, 100, 0.3)
	end
	if SERVER then
		self:StartPull()
	end
	return true
end

function SWEP:Release(silent)
	if !self:GetHooked() then return end
	self:SetHooked(false)
	if SERVER then
		self:StopPull()
	end
	if silent then return end
	self:PlayAnim(ACT_VM_RECOIL1)
	if IsFirstTimePredicted() then
		self:EmitSound(RetractSound, 60, 100, 0.3)
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)
	local piggy = SERVER && Cloud.Grapple && Cloud.Grapple.Piggyback
	if piggy then
		piggy.PutDown(self.Owner)
	end
	return true
end

function SWEP:Think()
	if self.Owner:IsOnGround() then
		self.SkyUsed = false
	end
	if SERVER then
		self:CheckUpgrades()
	else
		self:TrackHook()
	end
	local vm = self.Owner:GetViewModel()
	if !IsValid(vm) || self:GetIdleTime() > CurTime() then return end
	local act = vm:GetSequenceActivity(vm:GetSequence())
	if self:GetHooked() then
		if act != ACT_VM_PULLBACK then
			self:SendWeaponAnim(ACT_VM_PULLBACK)
		end
	elseif act != ACT_VM_IDLE then
		self:PlayAnim(ACT_VM_IDLE)
	end
end

function SWEP:Deploy()
	self:PlayAnim(ACT_VM_DRAW)
	if SERVER then
		self:RefreshUpgrades()
	end
	return true
end

function SWEP:Holster()
	self:Release(true)
	local piggy = SERVER && Cloud.Grapple && Cloud.Grapple.Piggyback
	if piggy && IsValid(self.Owner) && piggy.Riders[self.Owner] then
		piggy.Drop(self.Owner, self.Owner:Nick() .. " put you down.")
	end
	return true
end
