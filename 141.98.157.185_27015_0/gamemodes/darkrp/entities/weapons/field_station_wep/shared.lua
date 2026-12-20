-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/field_station_wep/shared.lua
SWEP.PrintName = "Field Station"
SWEP.Author = "Cloud Gaming"
SWEP.Contact = ""
SWEP.Purpose = "Heals and armours you and the people closest to you."
SWEP.Instructions = "Heals and armours you and the closest hurt person to you.\nLeft click: place it on the ground.\nE on the placed station: pack it up."
SWEP.Category = "DarkRP (Utility)"
SWEP.Slot = 4
SWEP.SlotPos = 2
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = Model("models/cg/medic/c_field_station.mdl")
SWEP.WorldModel = Model("models/cg/medic/w_field_station.mdl")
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

SWEP.StationClass = "field_station"
SWEP.HeldRadius = 64
SWEP.HeldInterval = 0.5
SWEP.UpgradedHeldInterval = 1 / 3
SWEP.PlaceDelay = 0.8
SWEP.Reach = 110
SWEP.RoomMins = Vector(-11, -11, 0)
SWEP.RoomMaxs = Vector(11, 11, 14)
SWEP.SwitchTime = 0.46

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Charge")
	self:NetworkVar("Int", 1, "Capacity")
	self:NetworkVar("Float", 0, "RefillAt")
	self:NetworkVar("Float", 1, "RebuildAt")
	self:NetworkVar("Float", 2, "PlaceAt")
	self:NetworkVar("Float", 3, "IdleTime")
	self:NetworkVar("Float", 4, "DrawStart")
	self:NetworkVar("Entity", 0, "Station")
end

function SWEP:StationTable()
	return scripted_ents.GetStored(self.StationClass).t
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER then
		self:SetCharge(self:StationTable().MaxCharge)
		self:SetCapacity(self:StationTable().MaxCharge)
	else
		self:TrackHeldRing()
	end
end

function SWEP:IsStationOut()
	return IsValid(self:GetStation())
end

function SWEP:IsRebuilding()
	return self:GetRebuildAt() > CurTime()
end

function SWEP:IsBlocked()
	return self:IsStationOut() || self:IsRebuilding()
end

function SWEP:PlayAnim(act)
	self:SendWeaponAnim(act)
	local viewModel = self:GetOwner():GetViewModel()
	if IsValid(viewModel) then
		self:SetIdleTime(CurTime() + viewModel:SequenceDuration())
	end
end

function SWEP:Deploy()
	self:SetDrawStart(CurTime())
	self:SetPlaceAt(0)
	self:PlayAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	self:SetPlaceAt(0)
	return true
end

function SWEP:HasRoom(ground)
	return self:StationTable().HasRoom(ground, self.RoomMins, self.RoomMaxs)
end

function SWEP:FindSpot()
	return self:StationTable().FindGroundSpot(self:GetOwner(), self.Reach, self.RoomMins, self.RoomMaxs)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if self:GetPlaceAt() > 0 then return end
	if self:IsBlocked() then
		if SERVER then
			self:Notify(self:IsStationOut() && "Your Field Station is already placed. Press E on it to pack it up." || "Your Field Station was destroyed. Wait for the timer to place a new one.")
		end
		return
	end
	local ground, angles = self:FindSpot()
	if !ground then
		if SERVER then
			self:Notify("Aim at a clear, flat spot in front of you to place it.")
		end
		return
	end
	self.PlaceSpot, self.PlaceAngles = ground, angles
	self:SetPlaceAt(CurTime() + self.PlaceDelay)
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
	end
	if self:GetIdleTime() > 0 && now >= self:GetIdleTime() then
		self:SetIdleTime(0)
		if !self:IsBlocked() then
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
	end
end

