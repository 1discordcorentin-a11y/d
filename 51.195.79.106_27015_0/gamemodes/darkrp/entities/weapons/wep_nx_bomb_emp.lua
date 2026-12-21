-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/wep_nx_bomb_emp.lua
if SERVER then
	AddCSLuaFile()
end

if CLIENT then
	SWEP.PrintName = DarkRP.getPhrase("wep_nx_c4_alt")
	SWEP.Slot = 1
	SWEP.SlotPos = 4
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false

	language.Add("nx_bomb_emp_ammo", DarkRP.getPhrase("wep_nx_c4_alt"))
end

game.AddAmmoType{name = "nx_bomb_emp"}

SWEP.Author = "VigiFyre, Noiwex"
SWEP.Instructions = "Левая кнопка бросает бомбу\nПравая прикрепляет к поверхности"
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.ViewModel = Model("models/weapons/cstrike/c_c4.mdl")
SWEP.WorldModel = Model("models/weapons/w_c4.mdl")

SWEP.UseHands = true

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Stackable = true
SWEP.Category = "Blue (Weapons)"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "nx_bomb_emp"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:PrimaryAttack()
	local ply = self:GetOwner()

	if ply:GetAmmoCount(self.Primary.Ammo) <= 0 then
		return
	end

	self:SetNextPrimaryFire(CurTime() + .1)

	if SERVER then
		local vang = ply:GetAimVector()
		local pos = ply:GetShootPos() + vang * 10

		if not DarkRP.CanUseC4(pos) then
			ply:ChatPrint(DarkRP.getPhrase("bomb_cant"))
			return
		end

		local ent = ents.Create("nx_bomb_emp")
		ent:SetPos(pos)
		ent:Spawn()

		ent:PointAtEntity(ply)

		local ang = ent:GetAngles()
		ang:RotateAroundAxis(ang:Up(), 180)
		ent:SetAngles(ang)

		ent:PhysWake()
		ent:GetPhysicsObject():SetVelocity(ply:GetVelocity() + vang * 200)

		ply:SetAnimation(PLAYER_ATTACK1)

		self:TakePrimaryAmmo(1)
		if ply:GetAmmoCount(self.Primary.Ammo) <= 0 then
			ply:StripWeapon("wep_nx_bomb_emp")
		end
	end

	self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
end

function SWEP:SecondaryAttack()
	local ply = self:GetOwner()

	if ply:GetAmmoCount(self.Primary.Ammo) <= 0 then
		return
	end

	self:SetNextPrimaryFire(CurTime() + .1)

	if SERVER then
		local start = ply:GetShootPos()

		if not DarkRP.CanUseC4(start) then
			ply:ChatPrint(DarkRP.getPhrase("bomb_cant"))
			return
		end

		local tr = {start = start, endpos = start + ply:GetAimVector() * 80, filter = {self, ply}, mask = MASK_SOLID}

		local trRes = util.TraceLine(tr)
		if trRes.HitWorld or (trRes.Entity:IsValid() and trRes.Entity:IsCar()) then
			local ent = ents.Create("nx_bomb_emp")
			ent:PointAtEntity(ply)

			trRes = util.TraceEntity(tr, ent)

			if trRes.HitWorld or (trRes.Entity:IsValid() and trRes.Entity:IsCar()) then
				local ang = trRes.HitNormal:Angle()
				ang:RotateAroundAxis(ang:Right(), -90)
				ang:RotateAroundAxis(ang:Up(), 180)

				ent:SetPos(trRes.HitPos)
				ent:SetAngles(ang)
				ent:Spawn()

				if trRes.Entity:IsValid() and trRes.Entity:IsCar() then
					ent:SetParent(trRes.Entity)
				end

				ent:GetPhysicsObject():EnableMotion(false)

				ply:SetAnimation(PLAYER_ATTACK1)

				self:TakePrimaryAmmo(1)
				if ply:GetAmmoCount(self.Primary.Ammo) <= 0 then
					ply:StripWeapon("wep_nx_bomb_emp")
					ply.cop_rdm_watch_hadgun = CurTime()
				end
			else
				ent:Remove()
			end
		end
	end
end

SWEP.HUDControls = {
	{"+attack", "bomb_instructions1"},
	{"+attack2", "bomb_instructions2"}
}

function SWEP:DrawHUD()
	DarkRP.drawWeaponControls(self)
end

function SWEP:Holster()
	return true
end

