-- oink.industries
-- lua source: addons/swep_nahida/lua/weapons/weapon_nahida_e.lua
SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/donj/c_nahida.mdl"
SWEP.WorldModel = ""

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false

SWEP.HoldType = "revolver"

if CLIENT then
	SWEP.PrintName = "Nahida E SWEP"
	SWEP.Slot = 1
	SWEP.SlotPos = 1
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = true
	SWEP.WepSelectIcon = surface.GetTextureID("weapons/nahida_e")

	killicon.Add( "weapon_nahida_e", "weapons/nahida_e", Color(255, 255, 255) )
end

local E_end = Sound ("weapons/E_end.wav")

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
      return true
end

function SWEP:Reload()
end

function SWEP:Think()
end

function SWEP:SecondaryAttack()
end

function SWEP:PrimaryAttack()
    self.Weapon:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
	self.Weapon:SetNextPrimaryFire( CurTime() + 1.0 )

	if CLIENT then return end
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)


	local trace = self.Owner:GetEyeTrace()
	local target = nil

	if trace.Entity:IsPlayer() or trace.Entity:IsNPC() or trace.Entity:IsNextBot() or trace.Entity:IsWeapon() then
		if !trace.Entity:IsWorld() and !trace.Entity:GetClass() != "worldspawn" then
			target = trace.Entity
		end
	end

 	timer.Simple(0.01, function()
	if !IsValid(self) then return end
		local trace2 = self.Owner:GetEyeTrace()

		if trace2.Entity:IsPlayer() or trace.Entity:IsWeapon() or trace2.Entity:IsNPC() or trace2.Entity:IsNextBot() then
			target = trace2.Entity
		end

		if IsValid(target) then
			local damage = DamageInfo()
			damage:SetDamage( 100000 )
			damage:SetAttacker( self.Owner )
			damage:SetDamageType( DMG_DISSOLVE )
			damage:SetDamageForce( Vector(0, 1, 0) )

			target:TakeDamageInfo( damage )

			local dissolver = ents.Create("env_entity_dissolver")
			dissolver:SetKeyValue("dissolvetype", 4)
			dissolver:SetKeyValue("magnitude", 0)
			dissolver:SetPhysicsAttacker(self.Owner)
			dissolver:SetPos(Vector(0, 0, 0))
			dissolver:Spawn()

			if target:IsPlayer() then
				dissolver:Fire("Dissolve", target:AccountID())
				dissolver:Fire("Kill", "", 0)
			else
				target:SetName("TARGET_NOFUCKOFF")

				dissolver:Fire("Dissolve", target:GetName())
				dissolver:Fire("Kill", "", 0)
			end

			target:EmitSound(E_end, 400)
		end
	end )
end
