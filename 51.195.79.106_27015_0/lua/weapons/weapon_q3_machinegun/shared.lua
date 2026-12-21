-- oink.industries
-- lua source: lua/weapons/weapon_q3_machinegun/shared.lua
if SERVER then

	AddCSLuaFile( "shared.lua" )
	
else

	SWEP.PrintName			= "Machinegun"		
	SWEP.Author				= "Upset"
	SWEP.Slot				= 1
	SWEP.SlotPos			= 0
	SWEP.Q3Slot				= 2
	SWEP.Q3Icon				= "vgui/q3icons/iconw_machinegun"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("weapon_q3_machinegun", SWEP.Q3Icon, Color( 255, 255, 255, 255 ))
	
end

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end
	local delay = CurTime() + self:GetNextAttackDelay()
	self:SetNextPrimaryFire(delay)
	self:MuzzleQuake()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:WeaponSound(self.Primary.Sound[math.random(1,4)])
	self:ShootBullet(cvars.Number("q3_damage_mg", self.Primary.Damage), self.Primary.NumShots, self.Primary.Cone, 1)
	self:TakeAmmo()
	self:SetAttackDelay(delay) -- this is just for worldmodel animation
end

function SWEP:Equip()
end

if CLIENT then

	local spinSpeed = 900

	function SWEP:BoneSpin(bone, iswmodel)
		local FT = FrameTime()
		local isAttack = self:GetAttackDelay() > CurTime()
		if iswmodel then
			if !self.WmodelSpinAng then self.WmodelSpinAng = 0 end
			if !self.WmodelSpinFloat then self.WmodelSpinFloat = 0 end
			if isAttack then
				self.WmodelSpinFloat = spinSpeed
			else
				self.WmodelSpinFloat = math.max(self.WmodelSpinFloat - FT * spinSpeed, 0)
			end
			self.WmodelSpinAng = Lerp(FT, self.WmodelSpinAng, self.WmodelSpinAng + self.WmodelSpinFloat)%360
			return self.WmodelSpinAng
		else
			-- if isAttack then
				-- spin = spinSpeed
			-- else
				-- spin = math.max(spin - FT * spinSpeed, 0)
			-- end
			-- ang = Lerp(FT, ang, ang + spin)%360
			-- return spin
		end
	end

	function SWEP:DrawWorldModel()
		self:DrawModel()
		if self.LastDrawWorldModelCall != CurTime() then
			self.LastDrawWorldModelCall = CurTime()
			local owner = self:GetOwner()
			if !IsValid(owner) then return end
			local bone = self:LookupBone("spin_part")
			if !bone then return end
			local spin = self:BoneSpin(bone, true)
			self:ManipulateBoneAngles(bone, Angle(spin,0,0))
		end
	end

else
	function SWEP:GetNPCBulletSpread()
		return 4
	end

	function SWEP:GetNPCBurstSettings()
		return 3, 12, self.Primary.Delay
	end

	function SWEP:GetNPCRestTimes()
		return .1, .8
	end
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"

SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_machinegun.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_machinegun.mdl"

SWEP.Primary.Sound			= {
								Sound("weapons/machinegun/machgf1.wav"),
								Sound("weapons/machinegun/machgf2.wav"),
								Sound("weapons/machinegun/machgf3.wav"),
								Sound("weapons/machinegun/machgf4.wav")
							}
SWEP.Primary.Damage			= 7
SWEP.Primary.Cone			= 0.025
SWEP.Primary.Delay			= 0.1
SWEP.Primary.Ammo			= "smg1"

SWEP.MuzzleName				= "q3mflash_machinegun"
SWEP.MuzzleRight			= 8
SWEP.MuzzleUp				= -14

SWEP.EntityPickup			= "q3_pickup_machinegun"
SWEP.Undroppable			= true
