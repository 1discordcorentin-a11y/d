-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_plug_connector.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("plug_connector") or "Plug Connector"
SWEP.Category = "NxRP"
SWEP.Spawnable = false
SWEP.UseHands = true
SWEP.ViewModel = "models/nxserv/c_iec_c13.mdl"
SWEP.ViewModelFOV = 54
SWEP.WorldModel = "models/nxserv/w_iec_c13.mdl"
SWEP.DrawAmmo = false
SWEP.HoldType = "slam"
SWEP.Instructions = DarkRP.getPhrase("plug_connector_instructions")

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "PowerSocket")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PlayPlugAnimation(name)
	local pl = self:GetOwner()
	if not IsValid(pl) then return 0 end

	local vm = pl:GetViewModel()
	if not IsValid(vm) then return 0 end

	local sequence = vm:LookupSequence(name)
	if sequence < 0 then return 0 end

	vm:SendViewModelMatchingSequence(sequence)
	return vm:SequenceDuration(sequence)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)

	if SERVER then
		self.pendingPlug = nil
		self.idleAt = CurTime() + self:PlayPlugAnimation("draw")
		self:SetNextPrimaryFire(self.idleAt)
	end

	return true
end

function SWEP:Think()
	if CLIENT then return end
	local pending = self.pendingPlug

	if pending and CurTime() >= pending.at then
		self.pendingPlug = nil
		self:FinishPlug(pending)
	end

	if not self.idleAt or CurTime() < self.idleAt then return end

	self:PlayPlugAnimation("idle")
	self.idleAt = nil
end

function SWEP:Holster()
	if SERVER then
		self.pendingPlug = nil
		self:Remove()
	end
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + .3)
	if CLIENT then return end

	local pl = self:GetOwner()
	local socket = self:GetPowerSocket()
	if not IsValid(pl) or not pl:Alive() then return end

	if not IsValid(socket) then
		DarkRP.notify(pl, 1, 4, DarkRP.getPhrase("electricity_use_socket_first"))
		return
	end

	local trace = pl:GetEyeTrace()

	local allowed, reason = socket:CanConnectDevice(pl, trace.Entity)

	if not allowed then
		DarkRP.notify(pl, 1, 4, reason)
		return
	end

	local duration = self:PlayPlugAnimation("insert")
	-- Contact starts on frame 15 of the 31-frame motion.
	self.pendingPlug = {at = CurTime() + duration * 15 / 31, pl = pl, socket = socket, device = trace.Entity}
	self.idleAt = CurTime() + duration
	self:SetNextPrimaryFire(self.idleAt)
	pl:SetAnimation(PLAYER_ATTACK1)
end

function SWEP:FinishPlug(pending)
	local pl, socket, device = pending.pl, pending.socket, pending.device
	if not IsValid(pl) or not pl:Alive() or self:GetOwner() ~= pl or pl:GetActiveWeapon() ~= self then return end
	if not IsValid(socket) or self:GetPowerSocket() ~= socket then return end
	if not IsValid(device) or pl:GetEyeTrace().Entity ~= device then return end

	local connected, reason = socket:ConnectDevice(pl, device)

	if not connected then
		DarkRP.notify(pl, 1, 4, reason)
		return
	end

	if device:GetClass() ~= "money_printer" or not device:GetActive() then return end

	pl:Activity("printer"):Start()
	pl:Activity("printer"):AddBeacon(device)
	pl:Activity("printer"):ExpenseHelper(device, DarkRP.Config.printercost, "printer")
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + .3)
	if SERVER and IsValid(self:GetOwner()) then self:GetOwner():StripWeapon(self:GetClass()) end
end

function SWEP:Reload()
end

if not CLIENT then return end

SWEP.HUDControls = {
	{"+attack", "electricity_connect_device"},
	{"+attack2", "electricity_cancel_connection", fallback = "MOUSE2"}
}

function SWEP:DrawHUD()
	DarkRP.drawWeaponControls(self)
end

local highlightColor = Color(0, 255, 0)

hook.Add("PreDrawHalos", "nx_plug_connector", function()
	local pl = LocalPlayer()
	if not IsValid(pl) or not pl:Alive() then return end

	local weapon = pl:GetActiveWeapon()
	if not IsValid(weapon) or weapon:GetClass() ~= "nx_plug_connector" then return end

	local socket = weapon:GetPowerSocket()
	if not IsValid(socket) then return end

	local entities = {socket}
	local trace = pl:GetEyeTrace()

	if socket:CanConnectDevice(pl, trace.Entity) then
		table.insert(entities, trace.Entity)
	end

	halo.Add(entities, highlightColor, 2, 2, 1, true, true)
end)

