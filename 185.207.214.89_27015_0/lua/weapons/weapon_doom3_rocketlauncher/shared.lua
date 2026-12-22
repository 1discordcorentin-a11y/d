-- oink.industries
-- lua source: lua/weapons/weapon_doom3_rocketlauncher/shared.lua


if SERVER then

	AddCSLuaFile( "shared.lua" )
	
end

if CLIENT then

	SWEP.PrintName			= "Rocket Launcher"
	SWEP.Author				= "Upset"
	SWEP.Slot				= 4
	SWEP.SlotPos			= 0
	SWEP.WepSelectIcon		= surface.GetTextureID( "vgui/icons/rocketlauncherw" )
	SWEP.SwayBounds			= 3
	killicon.Add( "doom3_rocket", "vgui/icons/rocketlauncherw", Color( 255, 80, 0, 255 ) )
	
end

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end
	
	if self.Owner:IsNPC() and self:GetNextPrimaryFire() > CurTime() then return end
	
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:DoomRecoil(self.Primary.Recoil)
	self:Muzzleflash()
	self:Smoke()
	self:WeaponSound("weapons/doom3/rocket/rocket_launcher_blast_"..math.random(1,4)..".wav")
	if SERVER then
		local pos = self.Owner:GetShootPos()
		local ang = self.Owner:GetAimVector():Angle()
		pos = pos +ang:Right() *1 +ang:Up() *-4
		local ent = ents.Create("doom3_rocket")
		ent:SetAngles(ang)
		ent:SetPos(pos)
		ent:SetOwner(self.Owner)
		ent:Spawn()
		ent:Activate()
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity(ang:Forward() *900)
		end	
	end	
	self:TakePrimaryAmmo(1)
	self:Idle(.6)
	self:SetCannotHolster(CurTime() +.4)
end

function SWEP:DryFire()
	self:EmitSound("weapons/doom3/pistol/dryfire/pdf_0"..math.random(1,3)..".wav")
end

SWEP.HoldType			= "rpg"
SWEP.Base				= "weapon_doom3_base"
SWEP.Category			= "DOOM 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/doom3/v_rocketl.mdl"
SWEP.WorldModel			= "models/weapons/doom3/w_rocketlauncher.mdl"

SWEP.Primary.Recoil			= 1.5
SWEP.Primary.ClipSize		= 5
SWEP.Primary.Delay			= 1
SWEP.Primary.DefaultClip	= 30
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "RPG_Round"

SWEP.DeploySound			= Sound("weapons/doom3/rocket/raise.wav")
SWEP.ReloadSound			= Sound("weapons/doom3/rocket/rocket_launcher_reload.wav")
SWEP.SmokeUp 				= 0

SWEP.MuzzleName				= "doom3_rocket_muzzle"
SWEP.LightRight				= 6
SWEP.LightUp				= -15
