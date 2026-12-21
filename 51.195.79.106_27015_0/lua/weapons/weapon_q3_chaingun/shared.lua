-- oink.industries
-- lua source: lua/weapons/weapon_q3_chaingun/shared.lua
if SERVER then

	AddCSLuaFile( "shared.lua" )
	
else

	SWEP.PrintName			= "Chaingun"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 5
	SWEP.SlotPos			= 2
	SWEP.Q3Slot				= 12
	SWEP.Q3Icon				= "vgui/q3icons/iconw_chaingun"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("weapon_q3_chaingun", SWEP.Q3Icon, Color( 255, 255, 255, 255 ))
	
end

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end
	
	local attdelay = self:GetAttackDelay()
	if !self.Owner:IsNPC() then
		if attdelay <= 0 then
			if !self.LoopSound then
				self.LoopSound = CreateSound(self.Owner, self.Primary.Special)
			end
			if self.LoopSound and !self.LoopSound:IsPlaying() then
				self.LoopSound:Play()
			end
			self:SetAttackDelay(CurTime() +.9)
		end
	end
	
	self:SetNextPrimaryFire(CurTime() + self:GetNextAttackDelay())
	self:MuzzleQuake()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:WeaponSound(self.Primary.Sound[math.random(1,4)], CHAN_AUTO)
	self:ShootBullet(cvars.Number("q3_damage_cg", self.Primary.Damage), self.Primary.NumShots, self.Primary.Cone, 1)
	self:TakeAmmo()

	if self.Owner:IsNPC() then return end
	if attdelay > 0 and CurTime() > attdelay then
		self:SetNextPrimaryFire(CurTime() + self:GetNextAttackDelay(.04))
	end
end

function SWEP:StopAttack()
	self:SetAttackDelay(0)
	if self.LoopSound then self.LoopSound:Stop() end
	self:EmitSound(self.Primary.SoundStop, nil, nil, nil, CHAN_WEAPON)
end

function SWEP:SpecialThink()
	if self.Owner:KeyReleased(IN_ATTACK) or !self:WepHasAmmo() then	
		if self:GetAttackDelay() <= 0 then return end		
		self:StopAttack()
	end
end

function SWEP:OnRemove()
	self:SetAttackDelay(0)
	if self.LoopSound then self.LoopSound:Stop() end
	if IsValid(self.Owner) and self.Owner:IsPlayer() then
		if CLIENT then
			self:ResetBones()
		elseif self:IsSandbox() then
			net.Start("Q3ResetBones")
			net.WriteEntity(self)
			net.Send(self.Owner)
		end
	end
end

if CLIENT then

	local spin = 2
	local lastpos = 0
	
	function SWEP:BoneSpin(bone, iswmodel)
		local FT = FrameTime()
		local attdelay = self:GetAttackDelay()
		local speed = 16
		if attdelay > 0 and CurTime() > attdelay then
			speed = speed * 1.5
		end
		if iswmodel then
			if !self.WmodelSpinAng then self.WmodelSpinAng = 0 end
			if !self.WmodelSpinFloat then self.WmodelSpinFloat = 0 end
			if attdelay > 0 then
				self.WmodelSpinFloat = 3
			else
				self.WmodelSpinFloat = math.Clamp(self.WmodelSpinFloat - self.WmodelSpinFloat * FT * .3, 2, 3)
			end
			self.WmodelSpinAng = Lerp(FT*40, self.WmodelSpinAng, self.WmodelSpinAng+self.WmodelSpinFloat-2)
			return (self.WmodelSpinAng*speed) %360
		else
			if self.Owner:KeyDown(IN_ATTACK) and attdelay > 0 then
				spin = 3
			else
				spin = math.Clamp(spin - spin*FT*.3, 2, 3)
			end
			local attack = lastpos+spin-2
			lastpos = Lerp(FT*40, lastpos, attack)
			return (attack*speed) %360
		end
	end

	function SWEP:ViewModelDrawn(vm)
		local holsterDelay = self:GetHolsterDelay()
		if holsterDelay > 0 and holsterDelay <= CurTime() or self:GetHolstered() then
			self:ResetBones()
			return
		end
		if self.LastDrawViewModelCall != CurTime() then
			self.LastDrawViewModelCall = CurTime()
			local gun = vm:LookupBone("gun")
			if !gun then return end
			local boneSpin = self:BoneSpin(gun)
			vm:ManipulateBoneAngles(gun, Angle(0,boneSpin,0))
		end
	end

	function SWEP:DrawWorldModel()
		self:DrawModel()
		if self.LastDrawWorldModelCall != CurTime() then
			self.LastDrawWorldModelCall = CurTime()
			local owner = self:GetOwner()
			if !IsValid(owner) then return end
			local bone = self:LookupBone("barrels")
			if !bone then return end
			local boneSpin = self:BoneSpin(bone, true)
			self:ManipulateBoneAngles(bone, Angle(boneSpin,0,0))
		end
	end

else

	function SWEP:GetNPCBulletSpread()
		return 5
	end

	function SWEP:GetNPCBurstSettings()
		return 20, 50, .1
	end

	function SWEP:GetNPCRestTimes()
		return .5, 2
	end

end

function SWEP:ResetBones()
	local owner = self.Owner
	if CLIENT then
		if IsValid(self) and IsValid(owner) and owner and owner:IsPlayer() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				vm:ManipulateBoneAngles(1, Angle(0, 0, 0))
			end
		end
	end
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_vulcan.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_vulcan.mdl"

SWEP.Primary.Sound			= {
								Sound("weapons/vulcan/vulcanf1.wav"),
								Sound("weapons/vulcan/vulcanf2.wav"),
								Sound("weapons/vulcan/vulcanf3.wav"),
								Sound("weapons/vulcan/vulcanf4.wav")
							}
SWEP.Primary.SoundStop		= Sound("weapons/vulcan/wvulwind.wav")
SWEP.Primary.Special		= Sound("weapons/vulcan/wvulfire.wav")
SWEP.Primary.Damage			= 8
SWEP.Primary.Cone			= 0.06
SWEP.Primary.Delay			= 0.1
SWEP.Primary.Ammo			= "q3_chaingun" --TODO: change to "q3_belt"
SWEP.EquipAmmoAmount		= 100

SWEP.MuzzleName				= "q3mflash_chaingun"
SWEP.MuzzleRight			= 8
SWEP.MuzzleUp				= -15

SWEP.EntityPickup			= "q3_pickup_chaingun"
