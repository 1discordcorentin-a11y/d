-- oink.industries
-- lua source: addons/addons_misc/lua/weapons/pyrozooka.lua
SWEP.PrintName = "Pyrozooka"
SWEP.Author = "ZeroChain"
SWEP.Contact = "clemensproduction@gmail.com"
SWEP.Category = "Zeros Pyrozooka"
SWEP.Instructions = "Left click - Fireworks | Right click - Firecracker | Reload - Change colour"
SWEP.Base = "weapon_base"
SWEP.Spawnable = false
SWEP.UseHands = false
SWEP.ViewModel = "models/zerochain/pyrozooka/v_pyrozooka.mdl"
SWEP.WorldModel = "models/zerochain/pyrozooka/w_pyrozooka.mdl"
SWEP.ViewModelFOV = 62
SWEP.HoldType = "rpg"
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Weight = 5
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = false
SWEP.BlockDrop = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Primary.Delay = 0.3
SWEP.Primary.Recoil = 1

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Delay = 1

local COLOURS = {"red", "green", "blue", "yellow", "pink"}
local COLOUR_NAMES = {"Red", "Green", "Blue", "Yellow", "Pink", "Random"}
local COLOUR_CHANGE_DELAY = 1
local CRACKER_FORCE = 4000
local CRACKER_SPIN = 25
local CRACKER_HULL = Vector(5, 5, 5)

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Colour")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER then self:SetColour(1) end
end

function SWEP:PickColour()
	return COLOURS[math.max(self:GetColour(), 1)] || COLOURS[math.random(#COLOURS)]
end

function SWEP:Muzzle()
	local attachment = self:GetAttachment(self:LookupAttachment("effectpoint"))
	return attachment && attachment.Pos || self:GetOwner():GetShootPos()
end

function SWEP:ViewMuzzle(vm)
	local attachment = IsValid(vm) && vm:GetAttachment(vm:LookupAttachment("effectpoint"))
	return attachment && attachment.Pos || self:GetOwner():GetShootPos()
end

function SWEP:FireAnimation()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	local recoil = self.Primary.Recoil
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:FireAnimation()
	owner:ViewPunch(Angle(-recoil, recoil * math.random(-1, 1), -recoil))
	if CLIENT && !IsFirstTimePredicted() then return end

	local angle = owner:GetAimVector():Angle()
	angle:RotateAroundAxis(owner:GetRight(), -90)
	local effect = "pyrozooka_" .. self:PickColour() .. "_shot"
	if SERVER then
		ParticleEffect(effect, self:Muzzle(), angle, self)
	else
		ParticleEffect(effect, self:ViewMuzzle(owner:GetViewModel()), angle)
	end
	self:EmitSound("Pyrozooka.Crackle")
end

function SWEP:ThrowCracker(owner)
	local cracker = ents.Create("pyrozooka_bricklet")
	if !IsValid(cracker) then return end

	local tr = util.TraceHull({start = owner:GetShootPos(), endpos = self:Muzzle(), mins = -CRACKER_HULL, maxs = CRACKER_HULL, filter = {owner, self}, mask = MASK_SOLID})
	cracker:SetPos(tr.HitPos)
	cracker:SetAngles(owner:GetAimVector():Angle())
	cracker:SetOwner(owner)
	cracker.BurstEffect = "pyrozooka_explosion_01_" .. self:PickColour()
	cracker:Spawn()

	local phys = cracker:GetPhysicsObject()
	if !IsValid(phys) then return end

	phys:Wake()
	phys:AddAngleVelocity(VectorRand(-CRACKER_SPIN, CRACKER_SPIN) * CRACKER_FORCE)
	phys:ApplyForceCenter(owner:GetAimVector() * CRACKER_FORCE)
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)
	self:FireAnimation()
	if CLIENT && !IsFirstTimePredicted() then return end

	self:EmitSound("Pyrozooka.Launch")
	if SERVER then self:ThrowCracker(owner) end
end

function SWEP:Reload()
	if (self.NextColourChange || 0) > CurTime() then return end
	self.NextColourChange = CurTime() + COLOUR_CHANGE_DELAY
	if CLIENT then
		if IsFirstTimePredicted() then self:EmitSound("Pyrozooka.Switch") end
		return
	end

	local colour = self:GetColour() % #COLOUR_NAMES + 1
	self:SetColour(colour)
	self:EmitSound("Pyrozooka.Switch")
	GiftR.AddChatText(self:GetOwner(), "Firework colour: " .. COLOUR_NAMES[colour])
end

function SWEP:ShouldDropOnDie()
	return false
end

