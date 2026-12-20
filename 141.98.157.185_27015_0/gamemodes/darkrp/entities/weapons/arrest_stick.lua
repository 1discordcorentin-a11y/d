-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/arrest_stick.lua
AddCSLuaFile()

if CLIENT then
	SWEP.PrintName = "Arrest Baton"
	SWEP.Slot = 1
	SWEP.SlotPos = 3
end

DEFINE_BASECLASS("stick_base")

SWEP.Instructions = "Left click to arrest\nRight click to switch batons"

SWEP.Spawnable = true
SWEP.Category = "DarkRP (Utility)"
SWEP.Primary.Delay = 0.5
SWEP.Secondary.Delay = 0.1
SWEP.StickColor = Color(255, 0, 0)
SWEP.WorldModel = Model("models/weapons/w_stunbaton.mdl")
SWEP.HoldType = "melee"

local teams = {
	["Admin on Duty"] = true,
	["Mod on Duty"] = true
}

function SWEP:Deploy()
	self:SetNextPrimaryFire(CurTime()+0.5)
	BaseClass.Deploy(self)
    return true
end

local range = 70

function SWEP:PrimaryAttack()
	BaseClass.PrimaryAttack(self)
	
	if CLIENT then return end
	local range_multi = hook.Run("DarkRP.PreArrestBaton", self:GetOwner(), ent)
	local trace_range = range_multi && range * range_multi || range
    self:GetOwner():LagCompensation(true)
	local trace = util.TraceHull( {
		start = self.Owner:EyePos(),
		endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * trace_range,
		filter = self:GetOwner(),
		mins = Vector(-3, -3, -3),
		maxs = Vector(3, 3, 3),
	} )
	self:GetOwner():LagCompensation(false)
	self:SetNextPrimaryFire(CurTime()+0.75)
	if IsValid(trace.Entity) and trace.Entity.onArrestStickUsed then
		trace.Entity:onArrestStickUsed(self:GetOwner())
		return
	end

	local ent = trace.Entity

	if IsValid(ent) and ent:IsVehicle() and IsValid(ent:GetDriver()) then
		ent = ent:GetDriver()
	end

	if !IsValid(ent) || !ent:IsPlayer() then return end
	if !ent:Alive() || ent:isCP() || teams[team.GetName(ent:Team())] then return end

	local canArrest, message = hook.Run("canArrest", self:GetOwner(), ent)
	if canArrest == false then
		if message then DarkRP.notify(self:GetOwner(), 1, 5, message) end
		return
	end

	local jpc = #GAMEMODE.JailPos

	if not jpc or jpc == 0 then
		DarkRP.notify(self:GetOwner(), 1, 4, DarkRP.getPhrase("cant_arrest_no_jail_pos"))
	else
		hook.Run("DarkRP.PreArrest", ent, self:GetOwner())
		ent:arrest(nil, self:GetOwner())
		self:SetNextPrimaryFire(CurTime()+1.5)

		if self:GetOwner().SteamName then
			DarkRP.log(self:GetOwner():Nick().." ("..self:GetOwner():SteamID()..") arrested "..ent:Nick(), Color(0, 255, 255))
		end
	end
	
end

function SWEP:SecondaryAttack()
	BaseClass.SecondaryAttack(self)
	if CLIENT then
		local wep = LocalPlayer():GetWeapon("unarrest_stick")
		if wep && IsValid(wep) then
			input.SelectWeapon(wep)
		end
	end
end
