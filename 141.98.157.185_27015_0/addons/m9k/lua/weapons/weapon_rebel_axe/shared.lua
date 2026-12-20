-- oink.industries
-- lua source: addons/m9k/lua/weapons/weapon_rebel_axe/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("weapon_rebel_axe") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Roast's SWEPs"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ("Left click to backstab".."\n".."Right mouse to leap and heal.")
SWEP.PrintName				= "Rebel Axe"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 0				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= false		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "knife"		-- how others view you carrying the weapon
SWEP.Melee = true
SWEP.HasNoIcon = true


// C:\Program Files (x86)\Steam\steamapps\common\GarrysMod\garrysmod\addons\arc9_eft_melee_pack_3012983285\models\weapons\arc9\darsu_eft
SWEP.ViewModel = Model("models/weapons/arc9/darsu_eft/c_melee_rebel_axe.mdl") -- Weapon view model)
SWEP.WorldModel = Model("models/weapons/arc9/darsu_eft/w_melee_rebel_axe.mdl") -- Weapon world model
SWEP.ViewModelFOV = 64
SWEP.UseHands = true
SWEP.ViewModelFlip = false -- set to true if you want the view model to be mirrored

SWEP.Base				= "bobs_gun_base"

SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.RPM			= 250			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= 60		-- Bullets you start with
SWEP.Primary.KickUp				= 0.4		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= ""			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.NoSecondaryDelay = true
SWEP.IsMagicMelee = true 
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 0		-- How much you 'zoom' in. Less is more! 	


SWEP.Primary.Damage		= 78	-- Base damage per bullet
SWEP.Primary.Spread		= .02	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .01 -- Ironsight accuracy, should be the same for shotguns
SWEP.DeployDelay = 0.25
SWEP.DeploySlowAnim = false 

SWEP.Slash = 1

SWEP.Primary.Sound	= Sound("weapons/blades/woosh.mp3") //woosh
SWEP.KnifeShink = Sound("weapons/blades/hitwall.mp3")
SWEP.KnifeSlash = Sound("weapons/blades/slash.mp3")
SWEP.KnifeStab = Sound("weapons/blades/nastystab.mp3")

SWEP.SwordChop = Sound("weapons/blades/swordchop.mp3")
SWEP.SwordClash = Sound("weapons/blades/clash.mp3")
SWEP.cooldown = 0

-- SWEP.Offset = {
--     Pos = Vector(-9.5, 5.5, -14.5),
--     Ang = Angle(20, -10, 195),
-- }

SWEP.Offset = {
        Pos = {
			Up = 3,
			Right = 1,
			Forward = 3.5,
        },
        Ang = {
			Up = 0,
			Right = 0,
			Forward = 180,
        },
}



function SWEP:GetPower()
	return self.Owner && self.Owner:GetNetVar("SwepPower") || 0
end

function SWEP:SetPower(val)
	val = math.Clamp(val, 0, 100)
	return self.Owner && self.Owner:SetNetVar("SwepPower", val)
end

function SWEP:OnInit()
	if SERVER then
		timer.Simple(1, function()
			if !IsValid(self) || !IsValid(self.Owner) then return end
			self.Owner:SetNetVar("SwepPower", 100)
		end)
	end
end

function SWEP:Holster()
	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	return true
end

function SWEP:Think()
end

local blue = Color( 60, 60, 158, 250 )
local red = Color(220, 65, 65, 220)
local grey = Color( 20, 20, 20, 150 )
function SWEP:DrawHUD()
	local powerW = self:GetPower() * 3
	local w, h = 300, 30
	local x, y = math.floor( ScrW() / 2 - w / 2 ), ScrH() - h - 30
	draw.RoundedBox( 0, x, y, w, h, grey )
	draw.RoundedBox( 0, x + 1, y + 1, powerW - 2, h - 2, blue )
	draw.SimpleText( powerW / 3, "Trebuchet24", ScrW() / 2, y + 3, powerW > 50 and color_white or red, TEXT_ALIGN_CENTER )
end

function SWEP:LeapOwner()
	if (!self.Owner:IsOnGround() || CLIENT || self:GetPower() < 100 ) then return end
	self:SetPower(0)
	local power = self.Owner:GetJumpPower()
	self.Owner:SetVelocity( self.Owner:GetAimVector() * (power * 1.75) + Vector( 0, 0, power * 2.5 ) )
	self:CallOnClient( "ForceJumpAnim", "" )
	self.Owner:EmitSound("npc/antlion/shell_impact1.wav")
	timer.Simple(40, function()
		if !IsValid(self) then return end
		self:SetPower(100)
		self.Owner:EmitSound("HL1/fvox/power_restored.wav")	
	end)
end

function SWEP:Reload()
	if CLIENT then return end
	local power = self:GetPower()
	local health = self.Owner:Health()
	if power >= 20 and CurTime() > self.cooldown and health < 100 then
		self.Owner:EmitSound("items/smallmedkit1.wav")
		if (health + 20) >= 100 then
			self.Owner:SetHealth(100)
		else
			self.Owner:SetHealth(health + 20)
		end
		self.cooldown = CurTime() + 1
		self:SetPower(power - 20)
		timer.Create("health_"..self.Owner:UniqueID()..CurTime(), 60, 1, function()
			if !IsValid(self) then return end
			self:SetPower(self:GetPower() + 20)
		end)
	end
end

function SWEP:Deploy()
	local speed = GetConVarNumber( "sv_defaultdeployspeed" )
	local vm = self:GetOwner():GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( "fists_draw" ) )
	vm:SetPlaybackRate( speed )

	self.FinishDeploy = CurTime() + (self.DeployDelay || 0.5)
	self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
end

function SWEP:SecondaryAttack()
	if self.FinishDeploy && self.FinishDeploy < CurTime() then
		self:LeapOwner()
	end
end

function SWEP:PrimaryAttack()
  local prim = cvars.Bool("csgo_knives_primary", true)
  local sec  = cvars.Bool("csgo_knives_secondary", true)
  if not ( prim or sec ) or ( CurTime() < self.Weapon:GetNextPrimaryFire() ) then return end
  self:DoAttack( sec ) -- If we can do secondary attack, do it. Otherwise - do primary.
end

function SWEP:DoAttack( Altfire )
  local Weapon    = self.Weapon
  local Attacker  = self:GetOwner()
  local Range     = Altfire and 48 or 64

  Attacker:LagCompensation(true)

  local Forward   = Attacker:GetAimVector()
  local AttackSrc = Attacker:GetShootPos()
  local AttackEnd = AttackSrc + Forward * Range

  local tracedata = {}

  tracedata.start   = AttackSrc
  tracedata.endpos  = AttackEnd
  tracedata.filter  = Attacker
  tracedata.mask    = MASK_SOLID
  tracedata.mins    = Vector( -16, -16, -18 ) -- head_hull_mins
  tracedata.maxs    = Vector( 16, 16, 18 ) -- head_hull_maxs

  local tr = util.TraceLine( tracedata )
  if not tr.Hit then tr = util.TraceHull( tracedata ) end
  if tr.Hit and ( not (IsValid(tr.Entity) and tr.Entity) or tr.HitWorld ) then 
    -- Calculate the point of intersection of the line (or hull) and the object we hit
    -- This is and approximation of the "best" intersection
    local HullDuckMins, HullDuckMaxs = Attacker:GetHullDuck()
    tr = self:FindHullIntersection(AttackSrc, tr, HullDuckMins, HullDuckMaxs, Attacker)
    AttackEnd = tr.HitPos -- This is the point on the actual surface (the hull could have hit space)
  end 

  local DidHit = tr.Hit and not tr.HitSky
  local HitEntity = IsValid(tr.Entity) and tr.Entity or Entity(0) -- Ugly hack to destroy glass surf. 0 is worldspawn.

  if IsValid(HitEntity) && HitEntity:IsDoor() then
  	Attacker:SetAnimation( PLAYER_ATTACK1 )
	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence("fire2_axe") )

	self:BreakDoor(tr)
	return
  end

  local DidHitPlrOrNPC = HitEntity and ( HitEntity:IsPlayer() or HitEntity:IsNPC() ) and IsValid( HitEntity )

  local FirstHit = not Altfire and ( ( self.Weapon:GetNextPrimaryFire() + 0.4 ) < CurTime() ) -- First swing does full damage, subsequent swings do less

  tr.HitGroup = HITGROUP_GENERIC -- Hack to disable damage scaling. No matter where we hit it, the damage should be as is.

  -- Calculate damage and deal hurt if we can
  local Backstab   = cvars.Bool("csgo_knives_backstabs", true) and DidHitPlrOrNPC and self:EntityFaceBack( HitEntity ) -- Because we can only backstab creatures
  local RMB_BACK   = cvars.Number("csgo_knives_dmg_sec_back", 180)
  local RMB_FRONT  = cvars.Number("csgo_knives_dmg_sec_front", 65)
  local LMB_BACK   = cvars.Number("csgo_knives_dmg_prim_back", 90)
  local LMB_FRONT1 = cvars.Number("csgo_knives_dmg_prim_front1", 40)
  local LMB_FRONT2 = cvars.Number("csgo_knives_dmg_prim_front2", 25)

  local Damage = ( Altfire and ( Backstab and RMB_BACK or RMB_FRONT ) ) or ( Backstab and LMB_BACK ) or ( FirstHit and LMB_FRONT1 ) or LMB_FRONT2

  local Force = Forward:GetNormalized() * 300 * cvars.Number("phys_pushscale", 1) -- simplified result of CalculateMeleeDamageForce()

  local damageinfo = DamageInfo()
 
  damageinfo:SetAttacker( Attacker )
  damageinfo:SetInflictor( self )
  damageinfo:SetDamage( Damage )
  damageinfo:SetDamageType( bit.bor( DMG_BULLET , DMG_NEVERGIB ) )
  damageinfo:SetDamageForce( Force )
  damageinfo:SetDamagePosition( AttackEnd )

  HitEntity:DispatchTraceAttack( damageinfo, tr, Forward )

  if tr.HitWorld and not tr.HitSky then --and ( game.SinglePlayer() or CLIENT ) 

    if cvars.Bool("csgo_knives_decals", true) then util.Decal( "ManhackCut", AttackSrc - Forward, AttackEnd + Forward, true ) end

    if cvars.Bool("csgo_knives_hiteffect", true) then
      local effectdata = EffectData()
      effectdata:SetOrigin( tr.HitPos + tr.HitNormal )
      effectdata:SetStart( tr.StartPos )
      effectdata:SetSurfaceProp( tr.SurfaceProps )
      effectdata:SetDamageType( DMG_SLASH )
      effectdata:SetHitBox( tr.HitBox )
      effectdata:SetNormal( tr.HitNormal )
      effectdata:SetEntity( tr.Entity )
      effectdata:SetAngles( Forward:Angle() )
      util.Effect( "csgo_knifeimpact", effectdata )
    end
  end

  -- Change next attack time
  local NextAttack = Altfire and 1.0 or DidHit and 0.5 or 0.4
  Weapon:SetNextPrimaryFire( CurTime() + NextAttack )

  -- Send animation to attacker
  Attacker:SetAnimation( PLAYER_ATTACK1 )

	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence("fire2_axe") )

  -- Play sound
  -- Sound("...") were added to precache sounds
  local Oldsounds   = cvars.Bool("csgo_knives_oldsounds", false)
  local StabSnd     = 'npc/zombie/claw_strike1.wav'
  local HitSnd      = Sound("csgo_knife.Hit")
  local HitwallSnd  = Oldsounds and Sound("csgo_knife.HitWall_old") or Sound("csgo_knife.HitWall")
  local SlashSnd    = Oldsounds and Sound("csgo_knife.Slash_old") or Sound("csgo_knife.Slash")

  local Snd = DidHitPlrOrNPC and ( Altfire and StabSnd or HitSnd ) or DidHit and HitwallSnd or SlashSnd
  Weapon:EmitSound( Snd )
  
  Attacker:LagCompensation(false) -- Don't forget to disable it!
end

function SWEP:EntityFaceBack(ent)
  local angle = self.Owner:GetAngles().y -ent:GetAngles().y
  if angle < -180 then angle = 360 +angle end
  if angle <= 90 and angle >= -90 then return true end
  return false
end

function SWEP:FindHullIntersection(VecSrc, tr, Mins, Maxs, pEntity)
  local VecHullEnd = VecSrc + ((tr.HitPos - VecSrc) * 2)

  local tracedata = {}

  tracedata.start  = VecSrc  
  tracedata.endpos = VecHullEnd
  tracedata.filter = pEntity
  tracedata.mask   = MASK_SOLID
  tracedata.mins   = Mins
  tracedata.maxs   = Maxs

  local tmpTrace = util.TraceLine( tracedata )

  if tmpTrace.Hit then
    tr = tmpTrace
    return tr
  end

  local Distance = 999999

  for i = 0, 1 do
    for j = 0, 1 do
      for k = 0, 1 do

        local VecEnd = Vector()

        VecEnd.x = VecHullEnd.x + (i>0 and Maxs.x or Mins.x)
        VecEnd.y = VecHullEnd.y + (j>0 and Maxs.y or Mins.y)
        VecEnd.z = VecHullEnd.z + (k>0 and Maxs.z or Mins.z)

        tracedata.endpos = VecEnd

        tmpTrace = util.TraceLine( tracedata )

        if tmpTrace.Hit then
          ThisDistance = (tmpTrace.HitPos - VecSrc):Length()
          if (ThisDistance < Distance) then
            tr = tmpTrace
            Distance = ThisDistance
          end
        end
      end -- for k
    end -- for j
  end --for i

  return tr
end

