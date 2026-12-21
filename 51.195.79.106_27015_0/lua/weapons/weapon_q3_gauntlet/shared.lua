-- oink.industries
-- lua source: lua/weapons/weapon_q3_gauntlet/shared.lua
if SERVER then

	AddCSLuaFile("shared.lua")
	
else

	SWEP.PrintName			= "Gauntlet"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 0
	SWEP.SlotPos			= 0
	SWEP.Q3Slot				= 1
	SWEP.Q3Icon				= "vgui/q3icons/iconw_gauntlet"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	SWEP.RenderGroup		= RENDERGROUP_BOTH
	killicon.Add("weapon_q3_gauntlet", SWEP.Q3Icon, Color(255, 255, 255, 255))
	
end

function SWEP:PrimaryAttack()
	if self:GetHolstered() then return end
	if !self.LoopSound then
		self.LoopSound = CreateSound(self.Owner, self.Primary.Sound)
		self.LoopSound:SetSoundLevel(90)
	end
	if self.LoopSound and !self.LoopSound:IsPlaying() then
		self.LoopSound:Play()
	end
	self:SetNextPrimaryFire(CurTime() + .05)
	self:DealDamage()
	self:SetAttackDelay(CurTime() + .05) -- this is just for worldmodel animation
end

function SWEP:DealDamage()
	if SERVER then self.Owner:LagCompensation(true) end

	local tr = util.TraceHull({
		start = self.Owner:GetShootPos(),
		endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDistance,
		filter = self.Owner
	})

	if tr.HitNonWorld and IsValid(tr.Entity) then
		self:SetNextPrimaryFire(CurTime() + self:GetNextAttackDelay())
		self:SendWeaponAnim(ACT_VM_HITCENTER)
		self.Owner:SetAnimation(PLAYER_ATTACK1)
		self:EmitSound(self.Primary.SoundHit)
		self:QuadSound()
		local dmginfo = DamageInfo()
		local attacker = self.Owner
		if !IsValid(attacker) then attacker = self end
		dmginfo:SetAttacker(attacker)
		dmginfo:SetInflictor(self)
		dmginfo:SetDamage(cvars.Number("q3_damage_g", self.Primary.Damage))
		dmginfo:SetDamageForce(self.Owner:GetUp() *4000 +self.Owner:GetForward() *12000 +self.Owner:GetRight() *-1000)
		tr.Entity:DispatchTraceAttack(dmginfo, tr)
		
		if !(tr.Entity:IsPlayer() or tr.Entity:IsNPC()) then
			local phys = tr.Entity:GetPhysicsObject()
			if IsValid(phys) then
				phys:ApplyForceOffset(self.Owner:GetAimVector() * 100 * phys:GetMass(), tr.HitPos)
			end
		end
	end
	if SERVER then self.Owner:LagCompensation(false) end
end

function SWEP:SpecialThink()
    if IsFirstTimePredicted() and self.Owner:KeyDown(IN_ATTACK) and !self:GetHolstered() then
		local light = EffectData()
		light:SetEntity(self)
		light:SetOrigin(self.Owner:GetShootPos() +self.Owner:GetForward() *30 +self.Owner:GetRight() *self.MuzzleRight +self.Owner:GetUp() *self.MuzzleUp)
		light:SetNormal(self.Owner:GetAimVector())
		light:SetAttachment(1)
		util.Effect(self.MuzzleLight, light)
    end
	if self.Owner:KeyReleased(IN_ATTACK) then
		if self.LoopSound then self.LoopSound:Stop() end
	end
end

function SWEP:OnRemove()
	if IsValid(self.Owner) and self.Owner:IsPlayer() then
		if CLIENT then
			self:ResetBones()
		elseif self:IsSandbox() then
			net.Start("Q3ResetBones")
			net.WriteEntity(self)
			net.Send(self.Owner)
		end
	end
	if self.LoopSound then self.LoopSound:Stop() end
end

if CLIENT then

	local spin = 2
	local lastpos = 0

	function SWEP:BoneSpin(bone, iswmodel)
		local FT = FrameTime()
		local speed = 16
		local inAttack = self:GetAttackDelay() > CurTime()
		if iswmodel then
			if !self.WmodelSpinAng then self.WmodelSpinAng = 0 end
			if !self.WmodelSpinFloat then self.WmodelSpinFloat = 0 end
			if inAttack then
				self.WmodelSpinFloat = 3
			else
				self.WmodelSpinFloat = math.Clamp(self.WmodelSpinFloat - self.WmodelSpinFloat * FT * .4, 2, 3)
			end
			self.WmodelSpinAng = Lerp(FT*40, self.WmodelSpinAng, self.WmodelSpinAng+self.WmodelSpinFloat-2)
			return (self.WmodelSpinAng*speed) %360
		else
			if self.Owner:KeyDown(IN_ATTACK) and inAttack then
				spin = 3
			else
				spin = math.Clamp(spin - spin*FT*.4, 2, 3)
			end
			local attack = lastpos+spin-2
			lastpos = Lerp(FT*40, lastpos, attack)
			return (attack*speed) %360
		end
	end
	
	local cvar_muzzleflash = GetConVar("q3_cl_muzzleflash")
	local muzzleflash = ClientsideModel("models/weapons/quake3/muzzleflash.mdl")
	muzzleflash:SetNoDraw(true)
	muzzleflash:SetMaterial("sprites/q3muzzleflashes/gauntlet3")
	muzzleflash:SetModelScale(.8)
	if render.GetHDREnabled() then -- saving your eyes on HDR maps
		local scale = .7
		local col = 255 * scale
		muzzleflash:SetColor(Color(col, col, col)) -- why doesn't it work?
	end
	function SWEP:DrawMuzzleflash(att, aim, upAdd, angAdd)
		if cvar_muzzleflash and !cvar_muzzleflash:GetBool() then return end
		upAdd = upAdd or 0
		angAdd = angAdd or 0
		if IsValid(muzzleflash) then
			local ang = aim:Angle()
			local pos = att.Pos + ang:Up() * upAdd
			muzzleflash:SetPos(pos)
			ang[3] = ang[3] + angAdd + math.random(-10, 10)
			muzzleflash:SetAngles(ang)
			muzzleflash:SetupBones()
			muzzleflash:DrawModel()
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
			local blades = vm:LookupBone("blades")
			if !blades then return end
			local rotate = self:BoneSpin(blades)
			vm:ManipulateBoneAngles(blades, Angle(rotate,0,0))
		
			if IsValid(self.Owner) and self.Owner:KeyDown(IN_ATTACK) and self:GetAttackDelay() > CurTime() then
				local att = vm:GetAttachment(1)
				vm:SetupBones()
				if att then
					local aim = LocalPlayer():GetAimVector()
					local fovOffset = (LocalPlayer():GetFOV() / 90 - 1) * 16
					self:DrawMuzzleflash(att, aim, fovOffset)
				end
			end
		end
	end

	function SWEP:DrawWorldModel()
		self:DrawModel()
		if self.LastDrawWorldModelCall != CurTime() then
			self.LastDrawWorldModelCall = CurTime()
			local owner = self:GetOwner()
			if !IsValid(owner) then return end
			local bone = self:LookupBone("blade")
			if !bone then return end
			local boneSpin = self:BoneSpin(bone, true)
			self:ManipulateBoneAngles(bone, Angle(boneSpin,0,0))
		end
	end
	
	function SWEP:DrawWorldModelTranslucent()
		if IsValid(self.Owner) and self.Owner:IsPlayer() and self:GetAttackDelay() > CurTime() and !self:GetHolstered() then
			local att = self:GetAttachment(1)
			if att then
				local aim = att.Ang:Forward()
				self:DrawMuzzleflash(att, aim, nil, 73)
				-- self:SetRenderBoundsWS(Muzzle, self.Position)
			end
		end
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

SWEP.HoldType			= "knife"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_gauntlet.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_gauntlet.mdl"

SWEP.Primary.Sound			= Sound("weapons/melee/fstrun.wav")
SWEP.Primary.SoundHit		= Sound("weapons/melee/fstatck.wav")
SWEP.Primary.Damage			= 50
SWEP.Primary.Delay			= .4
SWEP.Primary.Ammo			= "none"
SWEP.HitDistance			= 60

SWEP.MuzzleRight			= 0
SWEP.MuzzleUp				= -14
SWEP.MuzzleLight			= "q3muzzlelight_lightning"
