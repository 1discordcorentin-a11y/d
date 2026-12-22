-- oink.industries
-- lua source: addons/swep_spearthegungir/lua/weapons/weapon_mad_gungnir/shared.lua
PrecacheParticleSystem( "utaunt_hearts_beams" )

-- For Grazing
SWEP.RemiliaSpear = true
SWEP.MadCow				= true

if (SERVER) then

	AddCSLuaFile( "shared.lua" )
	SWEP.Weight				= 5
	SWEP.AutoSwitchTo			= false
	SWEP.AutoSwitchFrom		= false

end

sound.Add({
	['name'] = "REMILIA_SPEAR.Deploy",
	['channel'] = CHAN_STATIC,
	['sound'] = { "weapons/remilia/deploy.wav" },
	['pitch'] = {95,105}
})

SWEP.HoldType = "melee2"

if ( CLIENT ) then
	SWEP.PrintName			= "Spear, the Gungnir"
	SWEP.Author				= "Xaxidoro"
	SWEP.DrawAmmo 			= false
	SWEP.DrawCrosshair 		= false
	SWEP.ViewModelFOV			= 65
	SWEP.ViewModelFlip		= false
	SWEP.CSMuzzleFlashes		= false

	SWEP.Slot				= 1
	SWEP.SlotPos			= 1
	SWEP.IconLetter			= "E"

	killicon.Add( "weapon_mad_rod", "HUD/killicons/default", Color( 255, 80, 0, 255 ) )
end


SWEP.Base 						= "weapon_mad_base_melee"
SWEP.Category					= "Touhou"

SWEP.Spawnable					= true
SWEP.AdminSpawnable				= true

SWEP.ViewModel 					= "models/weapons/c_remilia_spear.mdl"
SWEP.WorldModel 				= "models/weapons/w_remilia_spear.mdl"
SWEP.UseHands 					= true

SWEP.Weight						= 5
SWEP.AutoSwitchTo				= false
SWEP.AutoSwitchFrom				= false
SWEP.HoldType 					= "melee2"

SWEP.Primary.SwingTime			= 0.2
SWEP.Primary.SwingAngle			= 0
SWEP.Primary.MeleeSweep			= 25
SWEP.Primary.Damage				= 34
SWEP.Primary.NumShots			= 5 -- * 2 + 1
SWEP.Primary.Delay 				= 0.4
SWEP.Primary.ClipSize			= -1
SWEP.Primary.Cone				= 0.1
SWEP.Primary.DefaultClip		= -1
SWEP.Primary.Automatic			= true
SWEP.Primary.Ammo				= "none"


SWEP.Secondary.Delay 			= 0.5
SWEP.Secondary.SwingTime		= 0.3
SWEP.Secondary.SwingAngle		= 0
SWEP.Secondary.MeleeSweep		= 30
SWEP.Secondary.NumShots			= 6 -- * 2 + 1
SWEP.Secondary.Damage			= 44
SWEP.Secondary.ClipSize			= -1
SWEP.Secondary.DefaultClip		= 1
SWEP.Secondary.Automatic		= false
SWEP.Secondary.Ammo				= "AR2AltFire"

SWEP.Pistol						= true
SWEP.Rifle						= false
SWEP.Shotgun					= false
SWEP.Sniper						= false

SWEP.MeleeRange					= 170

SWEP.IdleTime					= CurTime()

SWEP.HoldingPos 			= Vector(0,0,0)
SWEP.HoldingAng 			= Vector(0,-90,0)

SWEP.RunArmOffset 			= Vector(0,0,-6)
SWEP.RunArmAngle 			= Vector(0,-20,0)

SWEP.MissSound 				= Sound("weapons/iceaxe/iceaxe_swing1.wav")
SWEP.HitSound				= Sound("weapons/remilia/ATTACK3.wav")
SWEP.WallSound 				= Sound("weapons/remilia/ATTACK3.wav")
SWEP.CriticalSound			= Sound("weapons/remilia/ATTACK3.wav")

SWEP.Grazing 				= false
SWEP.GrazeTime				= CurTime()
SWEP.TickTime				= CurTime()
SWEP.BombTime				= CurTime()
SWEP.FlyTime				= CurTime()

SWEP.Offset = { --Procedural world model animation, defaulted for CS:S purposes.
	Pos = {
		Up = 1,
		Right = -1,
		Forward = 2
	},
	Ang = {
		Up = 0,
		Right = 0,
		Forward = 0
	},
	Scale = 0.8
}

/*---------------------------------------------------------
   Name: SWEP:Deploy()
---------------------------------------------------------*/
function SWEP:Deploy()

	self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
	self.Weapon:SetNextPrimaryFire(CurTime() + 1)
	self.IdleTime = CurTime() + 1

	if self.DeploySound then
		self.Weapon:EmitSound(self.DeploySound, 50, 100)
	end

	self:IdleAnimation(1)

	return true
end

/*---------------------------------------------------------
   Name: SWEP:OnRemove()
   Desc: Get rid of tails and shite
---------------------------------------------------------*/
function SWEP:OnRemove()
	if CLIENT and IsValid(self.Owner) then
		self.Owner:StopParticlesNamed( "utaunt_hearts_beams" )
	end
end
function SWEP:Holster()
	self:OnRemove()
	return true
end
function SWEP:OnDrop()
	self:OnRemove()
end

/*---------------------------------------------------------
   Name: SWEP:SecondThink()
   Desc: Called every frame. Use this function if you don't
	   want to copy/past the think function everytime you
	   create a new weapon with this base...
---------------------------------------------------------*/
function SWEP:SecondThink()

	if self.IdleTime < CurTime() then
		if IsFirstTimePredicted() then
			self.Weapon:SendWeaponAnim(ACT_VM_IDLE)
		end
	end

	if CLIENT and IsValid(self.Owner) and self.TickTime <= CurTime() then
		self.TickTime = CurTime() + 0.5
		if self.GrazeTime >= CurTime() then
			ParticleEffectAttach( "utaunt_hearts_beams", PATTACH_ABSORIGIN_FOLLOW, self.Owner, 0 )
		else
			self.Owner:StopParticlesNamed( "utaunt_hearts_beams" )
		end
	end
end

function SWEP:Bomb()

end

function SWEP:SecondaryAnim()
	self.IdleTime = CurTime() + 0.9
	local hitType = math.random( 0, 100 )
	if hitType > 75 then
		self.Weapon:SendWeaponAnim(ACT_VM_MISSRIGHT)
		self.Secondary.SwingAngle 	= 0
		self.Secondary.SwingTime 	= 0.3
	elseif hitType > 50 then
		self.Weapon:SendWeaponAnim(ACT_VM_MISSLEFT)
		self.Secondary.SwingAngle	= 0
		self.Secondary.SwingTime 	= 0.3
	elseif hitType > 25 then
		self.Weapon:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
		self.Secondary.SwingAngle	= 90
		self.Secondary.SwingTime 	= 0.4
	else
		self.Weapon:SendWeaponAnim(ACT_VM_PULLBACK_HIGH)
		self.Secondary.SwingAngle	= -45
		self.Secondary.SwingTime 	= 0.35
	end
	self.Owner:GetViewModel():SetPlaybackRate(1.4)
end

function SWEP:PrimaryAnim()
	self.IdleTime = CurTime() + 0.7
	local hitType = math.random( 0, 100 )
	if hitType > 75 then
		self.Weapon:SendWeaponAnim(ACT_VM_HITLEFT)
		self.Primary.SwingAngle	= 0
	elseif hitType > 50 then
		self.Weapon:SendWeaponAnim(ACT_VM_HITRIGHT)
		self.Primary.SwingAngle	= 0
	elseif hitType > 25 then
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self.Primary.SwingAngle	= 90
	else
		self.Weapon:SendWeaponAnim(ACT_VM_PULLBACK)
		self.Primary.SwingAngle	= 45
	end
	self.Owner:GetViewModel():SetPlaybackRate(1.25)
end

/*---------------------------------------------------------
   Name: SWEP:Reload()
   Desc: Parry
---------------------------------------------------------*/
function SWEP:Reload()
	if not IsFirstTimePredicted() then return end

	if CurTime() < (self.Cooldown or 0) then
		return
	end

	self.Cooldown = CurTime() + 3

	if self.Owner:KeyDown(IN_USE) and self.BombTime < CurTime() and self:Ammo2() > 0 then
		self.Grazing = true
		self.BombTime = CurTime() + 3
		self.GrazeTime = CurTime() + 5
		self:TakeSecondaryAmmo( 1 )

		self.IdleTime = CurTime() + 0.8
		self.Weapon:SendWeaponAnim(ACT_VM_MISSRIGHT)
		self.Owner:GetViewModel():SetPlaybackRate(2)
		self.Weapon:EmitSound(self.MissSound)
		timer.Simple(2.5, function()
			self.Grazing = false
		end )
		return
	end

	if self.Grazing then return end

	self.Grazing = true
	self.GrazeTime = CurTime() + 3

	self.Weapon:EmitSound(self.MissSound)
	self.Weapon:SetNextPrimaryFire(CurTime() + 0.7)

	timer.Simple(0.1, function()
		if IsValid(self) and IsValid(self.Weapon) and IsValid(self.Owner) then
			self.Weapon:SendWeaponAnim(ACT_VM_RECOIL1)
			self.Owner:GetViewModel():SetPlaybackRate(1.3)
			self.IdleTime = CurTime() + 0.8
		end
	end )
	timer.Simple(0.9, function()
		if IsValid(self) and IsValid(self.Weapon) and IsValid(self.Owner) then
			self.Grazing = false
			self.Owner:GetViewModel():SetPlaybackRate(1)
		end
	end )
end

/*---------------------------------------------------------
   Name: SWEP:Think()
   Desc: Called every frame.
---------------------------------------------------------*/
function SWEP:Think()

	if self.Owner:GetVelocity():Length() > 350 or self.Weapon:GetDTBool(0) then

		if self.Rifle or self.Sniper or self.Shotgun then
			if ( self.Owner:Crouching() and self.Owner:GetVelocity():Length() == 0 ) then
				self:SetWeaponHoldType( 'normal' )
				self:SetHoldType( 'normal' )
			else
				self:SetWeaponHoldType( 'passive' )
				self:SetHoldType( 'passive' )
			end
		elseif self.Pistol then
			self:SetWeaponHoldType( 'normal' )
			self:SetHoldType( 'normal' )
		end

	else
		self:SetWeaponHoldType(self.HoldType)
		self:SetHoldType(self.HoldType)
	end

	self:SecondThink()

	if not self.Owner:IsOnGround() then
		if self.Owner:KeyDown( IN_JUMP ) and self.FlyTime < CurTime() and IsFirstTimePredicted() then
			self.FlyTime = CurTime() + 0.3
			--self.Owner:EmitSound( "weapons/physcannon/energy_sing_flyby2.wav" )
			if self.Owner:KeyDown( IN_FORWARD ) then
				self.Owner:SetVelocity( self.Owner:GetAimVector() * 300 + physenv.GetGravity():GetNormalized() * -100 )
			elseif self.Owner:KeyDown( IN_BACK ) then
				self.Owner:SetVelocity( self.Owner:GetAimVector() * -300 + physenv.GetGravity():GetNormalized() * -100 )
			elseif self.Owner:KeyDown( IN_MOVELEFT ) then
				self.Owner:SetVelocity( self.Owner:GetRight() * -300 + physenv.GetGravity():GetNormalized() * -100 )
			elseif self.Owner:KeyDown( IN_MOVERIGHT ) then
				self.Owner:SetVelocity( self.Owner:GetRight() * 300 + physenv.GetGravity():GetNormalized() * -100 )
			else
				self.Owner:SetVelocity( physenv.GetGravity():GetNormalized() * -400 )
			end
		end
	elseif IsFirstTimePredicted() then
		self.FlyTime = CurTime()
	end

	self:NextThink(CurTime())

end


function SWEP:Graze( target, dmg )
	if target == self.Owner then
		if self.GrazeTime > CurTime() then
			if math.random(0,100) > 90 then return end
			self.Weapon:EmitSound( "weapons/remilia/MISS.wav" )
			dmg:ScaleDamage( 0 )
			dmg:GetDamageForce():Mul( 0 )

			local effectdata = EffectData()
				effectdata:SetOrigin(self.Owner:GetPos())
				effectdata:SetEntity(self.Owner)
				effectdata:SetStart(self.Owner:GetPos())
				effectdata:SetNormal(Vector(0,0,1))
			local sparkeffect = effectdata
				sparkeffect:SetMagnitude(3)
				sparkeffect:SetRadius(8)
				sparkeffect:SetScale(5)
				util.Effect("Sparks", sparkeffect)
		end
	end
end

function RemiliaTouhouGraze(target, dmg)

	if !target:IsValid() or !target:IsPlayer() then return end

	local Wep = target:GetActiveWeapon()
	if !IsValid( Wep ) then return end
	if !Wep:IsWeapon() then return end
	if !Wep.MadCow or !Wep.RemiliaSpear then return end
	if !( Wep:GetWeaponViewModel() == "models/weapons/c_remilia_spear.mdl" ) then return end

	if dmg:GetDamageType() == DMG_FALL then
		dmg:SetDamage( 0 )
		return
	end

	Wep:Graze( target, dmg )

end
hook.Add( "EntityTakeDamage", "RemiliaTouhouGraze", RemiliaTouhouGraze );

function RemiliaGivePoints(npc, attacker, inflictor)
	if !attacker:IsValid() or !attacker:IsPlayer() then return end

	local Wep = attacker:GetActiveWeapon()
	if !IsValid( Wep ) then return end
	if !Wep:IsWeapon() then return end
	if !Wep.MadCow or !Wep.RemiliaSpear then return end
	if !( Wep:GetWeaponViewModel() == "models/weapons/c_remilia_spear.mdl" ) then return end

	local pos = npc:GetPos()
		pos = pos + npc:GetUp() * 50

	npc:EmitSound( "weapons/remilia/DEAD.wav" )

	for i=1, 7 do
		local pointNum = math.random() * 100
		local points

		if pointNum < 5 then
			points = ents.Create("ent_touhou_points_pink")
		elseif pointNum < 10 then
			points = ents.Create("ent_touhou_points_green")
		elseif pointNum < 40 then
			points = ents.Create("ent_touhou_points_red")
		else
			points = ents.Create("ent_touhou_points_blue")
		end

		--points:SetAngles(self.Owner:EyeAngles())
		points:SetPos(pos)

		--points:SetPhysicsAttacker(self.Owner)
		points:Spawn()
		points:Activate()

		local phys = points:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity( Vector( 500 * ( math.random() - 0.5 ), 500 * ( math.random() - 0.5 ) , 500 * ( math.random() - 0.5 ) ) )
		end
	end

end
hook.Add( "OnNPCKilled", "RemiliaGivePoints", RemiliaGivePoints );


function SWEP:ESecondary()
	--[[ self.Weapon:EmitSound("windup.wav")
	self.Weapon:SetNextPrimaryFire(CurTime() + 0.7)
	self.Weapon:SetNextSecondaryFire(CurTime() + 0.7)

	self.Weapon:SendWeaponAnim(ACT_VM_RECOIL2)
	self.IdleTime = CurTime() + 1.5

	if CLIENT then return end
	timer.Simple(1.35, function() self.SpearTheGungnir(self) end) ]]

end

function SWEP:SpearTheGungnir()

	if (!self.Weapon) or (!self.Weapon:IsValid()) then return end
	if (!self.Owner) or (!self.Owner:Alive()) then return end

	local pp = self.Owner:GetShootPos()
	local tr = self.Owner:GetEyeTrace()

	local dist = (tr.HitPos - pp):Length()
	local delay = dist/8000

	local explosioneffect = ents.Create( "prop_combine_ball" )
		explosioneffect:SetPos(self.Owner:GetPos())
		explosioneffect:Spawn()
		explosioneffect:Fire( "explode", "", 0 )

	self.Weapon:EmitSound("weapons/remilia/BOMB.wav")

	if (SERVER) then
		for i=1, 8 do
			timer.Simple(0.02 * i, function()
				local spell = ents.Create("ent_danmaku_scarlet_shot")
				spell:SetAngles(self.Owner:EyeAngles())

				local pos = self.Owner:GetShootPos()
					pos = pos + self.Owner:GetForward() * 5
					pos = pos + self.Owner:GetRight() * 9
					pos = pos + self.Owner:GetUp() * -5
				spell:SetPos(pos)

				spell:SetOwner(self.Owner)
				spell:SetPhysicsAttacker(self.Owner)
				spell:Spawn()
				spell:Activate()

				local phys = spell:GetPhysicsObject()
				if IsValid(phys) then
					phys:SetVelocity(self.Owner:GetAimVector() * 99999999)
				end
			end)
		end

	end

	--play animations
	self.IdleTime = CurTime() + 0.8
	self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
	self.Owner:GetViewModel():SetPlaybackRate(2)
	self.Owner:SetAnimation(PLAYER_ATTACK1)

	--apply recoil
	self.Owner:ViewPunch( Angle(math.Rand(-4,-2),math.Rand(-2,2), 0))

	timer.Simple(delay,function() self.Disintegrate(self,tr) end)

end

function SWEP:Disintegrate(tr)

	self.GrazeTime = CurTime() + 0.5

	local fx = EffectData()
	fx:SetEntity(self.Owner)
	fx:SetOrigin(tr.HitPos)
	fx:SetNormal(tr.HitNormal)
	util.Effect("stridcan_expld",fx)

	if CLIENT then return end

	local splodepos = tr.HitPos + 3*tr.HitNormal

	for i=1, 20 do
		local spell = (math.random(0,2) > 1) and ents.Create("ent_danmaku_scarlet_small") or ents.Create("ent_danmaku_scarlet_medium")
		local angle = VectorRand():Angle()
		spell:SetAngles(angle)

		local pos = splodepos
		spell:SetPos(pos)

		spell:SetOwner(self.Owner)
		spell:SetPhysicsAttacker(self.Owner)
		spell:Spawn()
		spell:Activate()

		local phys = spell:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity(angle:Forward() * 500)
		end
	end
	--self.Owner:SetAnimation(PLAYER_ATTACK1)

	local dmg = DamageInfo()
	dmg:SetDamage( 99999999 )
	dmg:SetDamageType( DMG_DISSOLVE )
	dmg:SetAttacker( self.Owner )
	dmg:SetInflictor( self.Weapon )

	local en = ents.FindInSphere(splodepos, 350)

	local vaporizer = ents.Create("point_hurt")
	vaporizer:SetKeyValue("Damage",0)
	vaporizer:EmitSound("Weapon_Mortar.Impact")
	vaporizer:SetPos(splodepos)

	for k, v in pairs(en) do
		if v:IsValid() and v != self.Owner and not string.find(v:GetClass(), "ent_touhou_points") then
			dmg:SetDamageForce( ( v:GetPos() - splodepos ):GetNormalized() * 999999 )
			v:TakeDamageInfo( dmg )
		end
	end

	if not tr.Entity:IsValid() then return end
	if tr.Entity == self.Owner then return end

	if tr.Entity then

		dmg:SetDamageForce( ( tr.HitPos - self.Owner:GetShootPos() ) * 999999 )
		tr.Entity:TakeDamageInfo(dmg)

		dmg:SetDamageType( DMG_AIRBOAT )
		tr.Entity:TakeDamageInfo(dmg)

		tr.Entity:TakeDamage( 99999999, self.Owner, self.Weapon )

		if tr.Entity:GetOwner():IsValid() then
			if tr.Entity:GetOwner() ~= tr.Entity then
				tr.Entity:TakeDamageInfo(dmg)
			end
		end
	end

end

