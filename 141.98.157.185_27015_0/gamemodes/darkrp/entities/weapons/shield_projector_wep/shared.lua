-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/shield_projector_wep/shared.lua
SWEP.PrintName = "Shield Projector"
SWEP.Author = "Cloud Gaming"
SWEP.Contact = ""
SWEP.Purpose = "Plants a dome that stops bullets."
SWEP.Instructions = "Left click: plant it on the ground. The dome blocks bullets both ways for 30 seconds, then needs 4 minutes to charge."
SWEP.Category = "DarkRP (Utility)"
SWEP.Slot = 4
SWEP.SlotPos = 3
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = Model("models/cg/medic/c_shield_projector.mdl")
SWEP.WorldModel = Model("models/cg/medic/w_shield_projector.mdl")
SWEP.ViewModelFOV = 66
SWEP.UseHands = true
SWEP.HoldType = "normal"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ShieldClass = "shield_projector"
SWEP.StationClass = "field_station"
SWEP.PlantDelay = 0.6
SWEP.Reach = 110
SWEP.RoomMins = Vector(-4, -4, 0)
SWEP.RoomMaxs = Vector(4, 4, 16)
SWEP.Slots = 6

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ReadyAt")
	self:NetworkVar("Float", 1, "PlantAt")
	self:NetworkVar("Float", 2, "IdleTime")
	self:NetworkVar("Float", 3, "CooldownLength")
	self:NetworkVar("Bool", 0, "Redraw")
	self:NetworkVar("Entity", 0, "Shield")
end

function SWEP:ShieldTable()
	return scripted_ents.GetStored(self.ShieldClass).t
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:IsShieldUp()
	return IsValid(self:GetShield())
end

function SWEP:CooldownLeft()
	return math.max(self:GetReadyAt() - CurTime(), 0)
end

function SWEP:DarkSlots()
	if self:IsShieldUp() then
		return self.Slots
	end
	local length = self:GetCooldownLength()
	if length <= 0 then return 0 end
	return math.Clamp(math.ceil(self.Slots * self:CooldownLeft() / length), 0, self.Slots)
end

function SWEP:PlayAnim(act)
	self:SendWeaponAnim(act)
	local viewModel = self:GetOwner():GetViewModel()
	if IsValid(viewModel) then
		self:SetIdleTime(CurTime() + viewModel:SequenceDuration())
	end
end

function SWEP:Deploy()
	self:SetPlantAt(0)
	self:SetRedraw(false)
	self:PlayAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	self:SetPlantAt(0)
	return true
end

function SWEP:FindSpot()
	return scripted_ents.GetStored(self.StationClass).t.FindGroundSpot(self:GetOwner(), self.Reach, self.RoomMins, self.RoomMaxs)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if self:GetPlantAt() > 0 then return end
	if self:IsShieldUp() then
		if SERVER then
			self:Notify("Your shield is already up.")
		end
		return
	end
	if self:CooldownLeft() > 0 then
		if SERVER then
			self:Notify("Shield Projector ready in " .. string.FormattedTime(math.ceil(self:CooldownLeft()), "%i:%02i"))
		end
		return
	end
	local ground, angles = self:FindSpot()
	if !ground then
		if SERVER then
			self:Notify("Aim at a clear, flat spot in front of you to plant it.")
		end
		return
	end
	self.PlantSpot, self.PlantAngles = ground, angles
	self:SetPlantAt(CurTime() + self.PlantDelay)
	self:SetRedraw(true)
	self:PlayAnim(ACT_VM_PRIMARYATTACK)
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
	local now = CurTime()
	if SERVER then
		self:ServerThink(now)
	else
		self:CheckReadyChime()
	end
	if self:GetIdleTime() > 0 && now >= self:GetIdleTime() then
		self:SetIdleTime(0)
		if self:GetRedraw() then
			self:SetRedraw(false)
			self:PlayAnim(ACT_VM_DRAW)
		else
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
	end
end

