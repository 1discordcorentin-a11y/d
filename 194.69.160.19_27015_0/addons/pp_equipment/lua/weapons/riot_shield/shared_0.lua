-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/riot_shield/shared.lua
include( "pp/equipment/modules/shields/sh_config.lua" )
include( "pp/equipment/modules/shields/sh_bs_lang.lua" )

SWEP.PrintName = "Bouclier Anti-émeute"
SWEP.Author	= "D3G"
SWEP.Instructions = "Clic gauche pour frapper"
SWEP.Spawnable = true
SWEP.AdminOnly = true

-- Le moteur ouvre une passe de première personne. Le modèle de référence
-- est remplacé dans cette seule passe par la tenue et le bouclier portés.
SWEP.ViewModel = "models/weapons/c_arms_citizen.mdl"
SWEP.ViewModelFOV = 83
SWEP.UseHands = true
SWEP.WorldModel = "models/bshields/rshield.mdl"

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom	= false

SWEP.Slot = 5
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Category = "Projet Patate"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.HitDistance = 55

local SwingSound = Sound( "WeaponFrag.Throw" )
local HitSound = Sound( "Flesh.ImpactHard" )

function SWEP:Initialize()
	self:SetHoldType("melee2")
end

function SWEP:DrawWorldModel()
end
if CLIENT then
    function SWEP:PreDrawViewModel(vm,weapon,ply,flags)
        if bshields.FirstPerson then return bshields.FirstPerson(self,vm,ply,flags) end
        return true
    end
end

local function bsGetHoldType(ply)
	if (ply:LookupAttachment( "anim_attachment_RH" )>0 and !bshields.config.pmodels[ply:GetModel()] ) then return {1,"anim_attachment_RH"} end
	if (ply:LookupAttachment( "forward" )>0) then return {2,"forward"} end
	return {3, "anim_attachment_head"}
end

function SWEP:DrawHUD()
	if bshields.config.disablehud then return end
	local hud = PP and PP.UI and PP.UI.HUD
	if hud and hud.ShieldHint then hud.ShieldHint(self, bshields.lang[bshields.config.language].rshieldprim) end
end

function SWEP:Deploy()
	self.PPShieldSwingAt = nil

	if SERVER then
		local owner = self.Owner
		local holdtype = bsGetHoldType(owner)
		bshield_remove(owner)
		owner.bs_type = 2
		owner.bs_shield = ents.Create("bs_rshield")
		owner.bs_shield:SetCollisionGroup( COLLISION_GROUP_DEBRIS  )
		owner.bs_shield:SetMoveType( MOVETYPE_NONE )
		owner.bs_shield:SetPos(owner:GetPos())
		owner.bs_shield:SetParent( owner, owner:LookupAttachment(holdtype[2]))
		owner.bs_shield:SetLocalAngles( bshields.shields[holdtype[1]][3].angles )
		owner.bs_shield:SetLocalPos( bshields.shields[holdtype[1]][3].position )
	    bshields.MarkShield(owner.bs_shield,owner)
		owner.bs_shield:Spawn()
	   	net.Start( "bs_shield_info" )
	   		net.WriteUInt( owner.bs_shield:EntIndex(), 16 )
		net.Send( owner )
	end
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if CLIENT and IsFirstTimePredicted() then self.PPShieldSwingAt = CurTime() end
	if(owner:LookupAttachment( "anim_attachment_RH" )>0 and !bshields.config.pmodels[owner:GetModel()]) then owner:SetAnimation( PLAYER_ATTACK1 ) end
	owner:LagCompensation( true )
	local shield
	if SERVER then shield = owner.bs_shield else
		if (LocalPlayer().bs_shieldIndex != nil) then shield = Entity(LocalPlayer().bs_shieldIndex) end
	end

	self:EmitSound( SwingSound )

	if SERVER then
		if IsValid(shield) and owner:LookupAttachment("anim_attachment_RH")>0 and not bshields.config.pmodels[owner:GetModel()] then
			owner.bs_shield:SetLocalAngles( Angle(6,-34,-12) )
			owner.bs_shield:SetLocalPos( Vector(4,8,-1) )
			timer.Simple(0.4,function()
				if not IsValid(owner) or not IsValid(shield) or owner.bs_shield~=shield then return end
				owner.bs_shield:SetLocalAngles( bshields.shields[1][3].angles )
				owner.bs_shield:SetLocalPos( bshields.shields[1][3].position )
			end)
		end
	end

	local tr = util.TraceLine( {
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * self.HitDistance,
		mask = MASK_SHOT_HULL,
		filter = {owner, shield}
	} )

	if ( !IsValid( tr.Entity ) ) then
		tr = util.TraceHull( {
			start = owner:GetShootPos(),
			endpos = owner:GetShootPos() + owner:GetAimVector() * self.HitDistance,
			mins = Vector( -10, -10, -8 ),
			maxs = Vector( 10, 10, 8 ),
			mask = MASK_SHOT_HULL,
			filter = {owner, shield}
		} )
	end

	if ( tr.Hit && !( game.SinglePlayer() && CLIENT ) ) then
		self:EmitSound( HitSound )
	end

	local hit = false

	if ( SERVER && IsValid( tr.Entity ) && ( tr.Entity:IsNPC() || tr.Entity:IsPlayer() || tr.Entity:Health() > 0 ) ) then
		local dmginfo = DamageInfo()

		local attacker = owner
		if ( !IsValid( attacker ) ) then attacker = self end
		dmginfo:SetAttacker( attacker )

		dmginfo:SetInflictor( self )
		dmginfo:SetDamage( math.random( bshields.config.rshielddmgmin, bshields.config.rshielddmgmax ) )

		tr.Entity:TakeDamageInfo( dmginfo )
		hit = true

	end

	if ( SERVER && IsValid( tr.Entity ) ) then
		local phys = tr.Entity:GetPhysicsObject()
		if ( IsValid( phys ) ) then
			phys:ApplyForceOffset( owner:GetAimVector() * 80 * phys:GetMass(), tr.HitPos )
		end
	end

	owner:LagCompensation( false )
	self:SetNextPrimaryFire( CurTime() + 0.7 )
end

function SWEP:SecondaryAttack() end

if CLIENT then return end

function SWEP:Holster()
    bshield_remove(self.Owner)
	return true
end
function SWEP:OnRemove()
    bshield_remove(self.Owner)
	return true
end
function SWEP:OnDrop()
    bshield_remove(self.Owner)
	return true
end

