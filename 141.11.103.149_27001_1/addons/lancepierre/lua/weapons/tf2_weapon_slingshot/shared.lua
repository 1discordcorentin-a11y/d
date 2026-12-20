-- oink.industries
-- lua source: addons/lancepierre/lua/weapons/tf2_weapon_slingshot/shared.lua
if CLIENT then
SWEP.TheCModel = "models/weapons/c_models/slingshot.mdl"
end

SWEP.WorldR = 0
SWEP.WorldF = 0
SWEP.WorldU = 0

SWEP.WorldANGR = 0
SWEP.WorldANGF = 0
SWEP.WorldANGU = 50

if CLIENT then
SWEP.WorldScaleX = 1
SWEP.WorldScaleY = 1
SWEP.WorldScaleZ = 0.9
end

if (SERVER) then
	AddCSLuaFile("shared.lua")
	
	--resource.AddFile("sound/weapons/bow_arrow_slide.wav")
	--resource.AddFile("sound/weapons/bow_shoot.wav")
	--resource.AddFile("sound/weapons/bow_shoot_pull.wav")
	--resource.AddFile("sound/weapons/bow_shoot_pull_short.wav")
	--resource.AddFile("sound/weapons/draw_bow.wav")
	--resource.AddFile("models/weapons/c_models/c_sniper_animations.mdl")
	--resource.AddFile("models/weapons/c_models/c_sniper_arms.mdl")
	--resource.AddFile("models/weapons/c_models/slingshot.mdl")
	--resource.AddFile("materials/effects/tiledfire/firelayeredslowtiled512.vtf")
	--resource.AddFile("materials/models/player/sniper/sniper_blue.vmt")
	--resource.AddFile("materials/models/player/sniper/sniper_red.vmt")
	--resource.AddFile("materials/models/player/sniper/sniper_normal.vtf")
	--resource.AddFile("materials/models/player/sniper/sniper_hand_normal.vtf")
	--resource.AddFile("materials/models/player/sniper/sniper_handl_red.vmt")
	--resource.AddFile("materials/models/player/pyro/pyro_lightwarp.vtf")
	--resource.AddFile("materials/models/weapons/c_bow/c_slingshot.vmt")
	--resource.AddFile("materials/models/weapons/c_bow/c_slingshot02.vmt")
end

if (CLIENT) then
	SWEP.DrawAmmo			= false
	SWEP.Category 			= "Slingshot";
	SWEP.PrintName			= "Slingshot"	
	SWEP.Instructions		= ""
	SWEP.Author 			= "0pie"
	SWEP.Slot 				= 2
	SWEP.SlotPos 			= 1
	SWEP.ViewModelFOV		= 70
end

function SWEP:DrawWorldModel()
	if not IsValid(self.Owner) then
		self:DrawModel()
		return
	end
	local hand, offset, rotate


	hand = self.Owner:GetAttachment(self.Owner:LookupAttachment("anim_attachment_lh"))
	
	hand.Ang:RotateAroundAxis(hand.Ang:Right(), 180)
	hand.Ang:RotateAroundAxis(hand.Ang:Forward(), 270)
	
	offset = hand.Ang:Right() * -4 + hand.Ang:Forward() * -5 + hand.Ang:Up() * 5085


	self:SetRenderOrigin(hand.Pos + offset)
	self:SetRenderAngles(hand.Ang)
	self:DrawModel()
end

SWEP.LCAnimation = ACT_VM_HITCENTER

SWEP.Weight = 4

//SWEP.Base 				= "base_tf2"
SWEP.ViewModelFlip		= true

SWEP.Spawnable 			= true
SWEP.AdminSpawnable 	= true

SWEP.ViewModel			= "models/weapons/c_models/c_sniper_arms.mdl"
SWEP.WorldModel			= "models/weapons/c_models/slingshot.mdl"

game.AddAmmoType({
	name			= "slingshotpellets",
	dmgtype		=	DMG_BULLET,
	tracer		=	TRACER_LINE_AND_WHIZ,
	plydmg		=	0,
	npcdmg		=	0,
	force			=	100,
	minsplash	=	10,
	maxsplash	=	100
})

SWEP.Primary.Sound			= Sound( "Weapon_CompoundBow.Single" )
SWEP.Primary.CritSound		= Sound( "Weapon_CompoundBow.SingleCrit" )
SWEP.Primary.Recoil 		= 0
SWEP.Primary.Damage 		= 0
SWEP.Primary.NumShots 		= 0
SWEP.Primary.Cone 			= 0
SWEP.Primary.ClipSize 		= -1
SWEP.Primary.Delay 			= 0
SWEP.Primary.DefaultClip 	= 35
SWEP.Primary.Automatic 		= true
SWEP.Primary.Ammo 			= "slingshotpellets"
SWEP.MaxAmmo = 50

SWEP.Secondary.Ammo 			= "none"

SWEP.Penetration			= false
SWEP.MaxPenetration 		= 15
SWEP.MaxWoodPenetration 	= 18
SWEP.Ricochet			= true
SWEP.MaxRicochet			= 0

SWEP.MuzzleEffect		= "muzzle_sniperrifle"
SWEP.TracerEffect		= "bullet_tracer01_red"
SWEP.TracerCritEffect 	= "bullet_tracer01_red_crit"
SWEP.MuzzleAttachment	= "muzzle"
SWEP.DrawCrosshair = true

function SWEP:Initialize()
	self:SetHoldType("smg")
end

function SWEP:SpecialAnimation(anim)
	self.Owner:GetViewModel():SetCycle(0)
	self.Owner:GetViewModel():SetPlaybackRate(1)
	self.Owner:GetViewModel():SetSequence(self.Owner:GetViewModel():LookupSequence(anim))
	self.Owner:GetViewModel():SetCycle(0)
	self:SetCycle(0)
end

function SWEP:MakeCModel()
	if SERVER then return end
	
	local vm = self.Owner:GetViewModel()
	
	self.CModel = ClientsideModel(self.TheCModel)
		self.CModel:SetPos(vm:GetPos())
		self.CModel:SetAngles(vm:GetAngles())
		self.CModel:AddEffects(EF_BONEMERGE)
		self.CModel:SetNoDraw(true)
		self.CModel:SetParent(vm)
end

function SWEP:ViewModelDrawn()
	if IsValid(self.CModel) then
		self.CModel:DrawModel()
	end
end

function SWEP:RefreshCModel()
	if CLIENT then
		if not self.CModel then self:MakeCModel() end
		if LocalPlayer():GetActiveWeapon():IsValid() then
			--if LocalPlayer():GetActiveWeapon().ResetModel then
				LocalPlayer():GetActiveWeapon().ResetModel = false
				self.CModel:Remove()
				self:MakeCModel()
			--end
		end
	end
end

hook.Add("DoAnimationEvent", "DoCustomFireAnimation", function(ply, event, data)
	if event == PLAYERANIMEVENT_CUSTOM_GESTURE then
		if data == 1 then
			if ply:Crouching() then
				ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_MP_ATTACK_CROUCH_PRIMARYFIRE)
			else
				ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_MP_ATTACK_STAND_PRIMARYFIRE)
			end
			
			return ACT_INVALID
		end
	end
end)

function SWEP:FireArrow()
	self:EmitSound(self.Primary.Sound)
	self:TakePrimaryAmmo(1)
	self.PullBack = false
	self.Charge1 = nil
	self.Charge2 = nil
	self.NextCharge = nil
	self:SpecialAnimation("bw_fire")
	if SERVER then
		local Arrow = ents.Create("tf2_ssrock")
		local eAng = self.Owner:EyeAngles()
		Arrow:SetPos(self.Owner:GetShootPos() + eAng:Right() + eAng:Up()*0.5)
		Arrow:SetOwner(self.Owner)
		Arrow:SetAngles(eAng)
		Arrow:Spawn()
		Arrow:GetPhysicsObject():ApplyForceCenter(Arrow:GetForward()*Lerp(self.Charge/100, 200, 3200)*40)
		Arrow.owner = self:GetOwner()
	end
	self.Idle = CurTime() + self.Owner:GetViewModel():SequenceDuration()
	self:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
	self:SetNextSecondaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
	self.CheckWepAmmo = CurTime() + self.Owner:GetViewModel():SequenceDuration() - 1.2
	self.Charge = 0
end

function SWEP:Deploy()
	self:SetHoldType("smg")
	
	self:RefreshCModel()
	self:SpecialAnimation("bw_draw")
	self.PullBack = false
	self.Charge = 0
	self.Charge1 = nil
	self.Charge2 = nil
	self.NextCharge = nil
	self.Owner:GetViewModel():SetCycle(0)
	self.Owner:GetViewModel():SetPlaybackRate(1)
	self:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
	return true
end

function SWEP:Holster()
return true
end

function SWEP:Reload()
end

/*---------------------------------------------------------
Think
---------------------------------------------------------*/
function SWEP:Think()
	self:RefreshCModel()
	
	if self.Owner:KeyReleased(IN_ATTACK) and self.PullBack then
		if self:Ammo1() <= 0 then
			self:SpecialAnimation("bw_dryfire")
			self.Charge1 = nil
			self.Charge2 = nil
			self.NextCharge = nil
			self.PullBack = false
		else
			self:FireArrow()
		end
	end
	
	if self.NextCharge and CurTime() >= self.NextCharge then
		self.NextCharge = CurTime() + 0.075
		self.Charge = self.Charge + 5
		if self.Charge > 100 then self.Charge = 100 end
	end
	if self.Charge1 and CurTime() >= self.Charge1 then
		self.Charge1 = nil
		self:SpecialAnimation("bw_idle2")
		self.Charge2 = CurTime() + 5
	end
	if self.Charge2 and CurTime() >= self.Charge2 then
		self.Charge2 = nil
		self:SpecialAnimation("bw_idle3")
		self.OverCharge = true
	end
	if self.Idle and CurTime() >= self.Idle then
		self.Idle = nil
		self:SpecialAnimation("bw_idle")
	end
end

/*---------------------------------------------------------
PrimaryAttack
---------------------------------------------------------*/
function SWEP:PrimaryAttack()
	if self.PullBack then return end
	self.PullBack = true
	
	self:SpecialAnimation("bw_charge")
	self.Charge = 0
	self.Charge1 = CurTime() + self.Owner:GetViewModel():SequenceDuration()
	self.Charge2 = nil
	self.Idle = nil
	self.NextCharge = CurTime() + 0.075
	self:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
	self:SetNextSecondaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
	self:EmitSound("Weapon_CompoundBow.SinglePull")
end

/*---------------------------------------------------------
SecondaryAttack
---------------------------------------------------------*/
function SWEP:SecondaryAttack()
	if not self.PullBack then return end
	self.PullBack = false
	
	self.Charge = 0
	self.Charge1 = nil
	self.Charge2 = nil
	self.NextCharge = nil
	self:SpecialAnimation("bw_dryfire")
	self:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
	self:SetNextSecondaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
	self.Idle = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end
