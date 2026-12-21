-- oink.industries
-- lua source: lua/weapons/weapon_q3_grapplinghook/shared.lua


if SERVER then

	AddCSLuaFile("shared.lua")
	
end

if CLIENT then

	SWEP.PrintName			= "Grappling Hook"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 0
	SWEP.SlotPos			= 5
	SWEP.Q3Slot				= 0
	SWEP.Q3Icon				= "vgui/q3icons/iconw_lightning"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	SWEP.RenderGroup		= RENDERGROUP_BOTH
	
end

function SWEP:OnRemove()
	self.HitDist = 32
	self:SetAttack(false)
	self:StopSound(self.Primary.Sound)
end

function SWEP:PrimaryAttack()
	if !self:GetAttack() then
		self:EmitSound(self.Primary.Sound, 90)
		self.startpos = self.Owner:GetShootPos()
		self.endpos = self.Owner:GetAimVector()
		self:SetAttack(true)
	end
	
	-- self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:MuzzleQuake()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

	local tr = util.TraceLine({
		start = self.startpos,
		endpos = self.startpos + self.endpos * self.HitDist,
		filter = self.Owner
	})

	if !tr.Hit then
		self.HitDist = self.HitDist *1.05
	end
	
	if tr.HitWorld then
		-- local hit1, hit2 = tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal
		-- util.Decal("FadingScorch", hit1, hit2)
		local currentOrigin = self.Owner:GetShootPos()
		local grapplePoint = tr.HitPos - currentOrigin
		local length = math.Clamp(grapplePoint:Length(), 0, 128)
		grapplePoint:Normalize()
		self.Owner:SetGroundEntity(NULL)
		self.Owner:SetLocalVelocity((grapplePoint * length) * 8)
		self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	end
	
	if IsFirstTimePredicted() and tr.Hit then
		local beameffect = EffectData()
		beameffect:SetOrigin(tr.HitPos + tr.HitNormal)
		util.Effect("q3lightning_impact", beameffect)
	end
	
	self:SetNW2Vector("HitPos", tr.HitPos)
end

function SWEP:SpecialThink()
	if self.Owner:KeyReleased(IN_ATTACK) then
		self:OnRemove()
	end
end

local light1 = Material("sprites/lightning3new")
local lighthit = Material("sprites/q3/electric")

function SWEP:ViewModelDrawn()
	if !self:GetAttack() then return end

	local bone = self.Owner:GetViewModel():GetAttachment( self.Owner:GetViewModel():LookupAttachment("1") )	

	local ct1 = CurTime() *6
	local ct2 = CurTime() *-6
	
	local hitPos = self:GetNW2Vector("HitPos")
	local pos = bone.Pos
	local pos1 = bone.Pos + bone.Ang:Up() * 1.8
	local size = 16
	
	render.SetMaterial(light1)
	render.DrawBeam(pos, hitPos, size, ct1, ct1 -5, Color(255, 255, 255, 255))
	render.DrawBeam(pos1, hitPos, size, ct2, ct2 -5, Color(255, 255, 255, 255))
end

function SWEP:DrawWorldModel()
	self:DrawModel()
end

function SWEP:DrawWorldModelTranslucent()
	if !self:GetAttack() then return end
	
	local bone = self:GetAttachment(self:LookupAttachment("1"))
	local tr = util.TraceLine({
		start = self.Owner:GetShootPos(),
		endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDist,
		filter = self.Owner
	})

	local ct1 = CurTime() *6
	local ct2 = CurTime() *-6
	
	local hitPos = self:GetNW2Vector("HitPos")
	local pos = bone.Ang:Right() * 2
	local size = 24
	
	render.SetMaterial(light1)
	render.DrawBeam(bone.Pos + pos, hitPos, size, ct1, ct1 -4, Color(255, 255, 255, 255))
	render.DrawBeam(bone.Pos - pos, hitPos, size, ct2, ct2 -4, Color(255, 255, 255, 255))
	
	self:SetRenderBoundsWS(bone.Pos, hitPos)
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= false
SWEP.AdminOnly			= true

SWEP.ViewModel			= "models/weapons/v_q3_lightninggun.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_lightninggun.mdl"

SWEP.Primary.Sound			= Sound("weapons/melee/fstrun.wav")
SWEP.Primary.Damage			= 8
SWEP.Primary.Delay			= .1
SWEP.Primary.Ammo			= "none"
SWEP.EquipAmmoAmount		= 49
SWEP.HitDist				= 32

SWEP.MuzzleName				= "q3mflash_lightning"
SWEP.MuzzleLight			= "q3muzzlelight_lightning"
