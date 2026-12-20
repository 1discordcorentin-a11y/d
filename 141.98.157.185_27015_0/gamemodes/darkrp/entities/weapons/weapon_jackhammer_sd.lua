-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_jackhammer_sd.lua

AddCSLuaFile()

SWEP.PrintName				= "jackhammer"
SWEP.Author				= "SpaceDragon"
SWEP.Instructions			= "Your tool to work in the mine"
SWEP.Category				= "SD SWEP"

SWEP.Slot				= 4
SWEP.SlotPos				= 0

SWEP.Spawnable				= true

SWEP.ViewModel				= Model( "models/cg/mining_drill/v_mining_drill.mdl" )
SWEP.WorldModel				= Model( "models/cg/mining_drill/w_mining_drill.mdl" )
SWEP.ViewModelFOV			= 65
SWEP.UseHands				= true

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo		= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= true
SWEP.Secondary.Ammo		= "none"

SWEP.DrawAmmo			= false

SWEP.HitDistance		= 60
SWEP.HitInclination		= 0
SWEP.HitPushback		= 200
SWEP.HitRate			=  0.08
SWEP.MinDamage			= 10
SWEP.MaxDamage			= 50
SWEP.OverdriveDelay		= 2.4
SWEP.OverdriveTime		= 10
SWEP.OverdriveRecharge	= Cloud.QAMode && 10 || 180
SWEP.OverdriveRate		= 0.06
SWEP.OverdrivePitch		= 118
SWEP.PlantHit			= 0.42
SWEP.PlantSink			= 0.5
SWEP.PlantCharge		= 2.5
SWEP.PlantHide			= 1.3
SWEP.PlantDistance		= 32
SWEP.BlastCooldown		= Cloud.QAMode && 10 || 600
SWEP.BlastRadius		= 300
SWEP.BlastBoulderDamage	= 60
SWEP.BlastRockDamage	= 1000

local DrillSound = "cg/mining_drill/drill_loop.wav"
local DrillStopSound = "cg/mining_drill/drill_stop.wav"
local DrillRevSound = "cg/mining_drill/drill_rev.wav"
local BlastSound = "cg/mining_drill/drill_blast.wav"
local PlantSound = "physics/concrete/boulder_impact_hard4.wav"
local HitSoundBody = "sd_sounds/jackhammer/hit.wav"
local PushSoundBody = "Flesh.ImpactSoft"

SWEP.IronSightsPos = Vector( 4, 0, -5 )
SWEP.IronSightsAng = Vector( 6, 0, 0 )


-----------


function SWEP:GetViewModelPosition( EyePos, EyeAng )
	local Mul = 1.0

	local Offset = self.IronSightsPos

	if ( self.IronSightsAng ) then
		EyeAng = EyeAng * 1

		EyeAng:RotateAroundAxis( EyeAng:Right(), 	self.IronSightsAng.x * Mul )
		EyeAng:RotateAroundAxis( EyeAng:Up(), 		self.IronSightsAng.y * Mul )
		EyeAng:RotateAroundAxis( EyeAng:Forward(),	self.IronSightsAng.z * Mul )
	end

	local Right 	= EyeAng:Right()
	local Up 		= EyeAng:Up()
	local Forward 	= EyeAng:Forward()

	EyePos = EyePos + Offset.x * Right * Mul
	EyePos = EyePos + Offset.y * Forward * Mul
	EyePos = EyePos + Offset.z * Up * Mul

	return EyePos, EyeAng
end



--------

function SWEP:Initialize()

	self:SetHoldType( "physgun" )
end

function SWEP:SetupDataTables()
	self:NetworkVar( "Float", 0, "IdleTime" )
	self:NetworkVar( "Float", 1, "OverdriveStart" )
	self:NetworkVar( "Float", 2, "OverdriveEnd" )
	self:NetworkVar( "Float", 3, "BlastReady" )
	self:NetworkVar( "Float", 4, "PlantStart" )
end

function SWEP:PlayAnim( act )
	self:SendWeaponAnim( act )
	self:SetIdleTime( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
end

function SWEP:InOverdrive()
	local now = CurTime()
	return now >= self:GetOverdriveStart() && now < self:GetOverdriveEnd()
end

function SWEP:OverdriveReadyIn()
	if self:GetOverdriveEnd() == 0 then return 0 end

	return math.max( 0, self:GetOverdriveEnd() + self.OverdriveRecharge - CurTime() )
end

function SWEP:PlantBusy()
	local start = self:GetPlantStart()
	return start > 0 && CurTime() < start + self.PlantHit + self.PlantSink + self.PlantCharge
end

function SWEP:IsPlanted()
	return self:PlantBusy() && CurTime() >= self:GetPlantStart() + self.PlantHit
end

function SWEP:SetOverdriveSkin( skin )
	local vm = IsValid( self.Owner ) && self.Owner:GetViewModel()
	if IsValid( vm ) && vm:GetSkin() != skin then
		vm:SetSkin( skin )
	end
	if self:GetSkin() != skin then
		self:SetSkin( skin )
	end
end

function SWEP:EmitPredictedSound( snd, pitch )
	if CLIENT then
		self:EmitSound( snd, 75, pitch )
		return
	end

	local filter = RecipientFilter( true )
	filter:AddPAS( self:GetPos() )
	filter:RemovePlayer( self.Owner )
	for _, ply in ipairs( filter:GetPlayers() ) do
		local listener = RecipientFilter( true )
		listener:AddPlayer( ply )
		self:EmitSound( snd, 75, pitch, ply:GetInfoNum( "cg_pickaxe_volume", 1 ), nil, nil, nil, listener )
	end
end

function SWEP:StopPredictedSound( snd )
	if CLIENT then
		self:StopSound( snd )
		return
	end

	local filter = RecipientFilter()
	filter:AddAllPlayers()
	if IsValid( self.Owner ) then
		filter:RemovePlayer( self.Owner )
	end
	if filter:GetCount() > 0 then
		self:EmitSound( snd, nil, nil, nil, nil, SND_STOP, nil, filter )
	end
end

function SWEP:StartDrillSound()
	if self.DrillSoundPlaying then return end

	self.DrillSoundOverdrive = self:InOverdrive()
	self:EmitPredictedSound( DrillSound, self.DrillSoundOverdrive && self.OverdrivePitch || 100 )
	self.DrillSoundPlaying = true
end

function SWEP:StopDrillSound( playStop )
	if !self.DrillSoundPlaying then return end

	self:StopPredictedSound( DrillSound )
	self.DrillSoundPlaying = false
	if playStop then
		self:EmitPredictedSound( DrillStopSound )
	end
end

function SWEP:UpdateOverdriveLook( overdrive )
	self:SetOverdriveSkin( overdrive && 1 || 0 )
	if overdrive && !self.WasOverdrive && !self.DrillSoundPlaying then
		self:EmitPredictedSound( DrillRevSound )
	end
	self.WasOverdrive = overdrive
end

function SWEP:UpdateDrillPitch( overdrive )
	if !self.DrillSoundPlaying || self.DrillSoundOverdrive == overdrive then return end

	self:StopPredictedSound( DrillSound )
	self:EmitPredictedSound( DrillSound, overdrive && self.OverdrivePitch || 100 )
	self.DrillSoundOverdrive = overdrive
end

function SWEP:UpdatePlantReturn( planted )
	if self.WasPlanted && !planted then
		self:PlayAnim( ACT_VM_DRAW )
	end
	self.WasPlanted = planted
end

function SWEP:UpdateDrillAnimation( vm, planted )
	local act = vm:GetSequenceActivity( vm:GetSequence() )
	if act == ACT_VM_HITCENTER || act == ACT_VM_MISSCENTER || act == ACT_VM_PRIMARYATTACK then
		if !self.Owner:KeyDown( IN_ATTACK ) then
			self:PlayAnim( ACT_VM_RECOIL1 )
			self:StopDrillSound( true )
		end
	elseif act != ACT_VM_IDLE && CurTime() >= self:GetIdleTime() && !planted then
		self:PlayAnim( ACT_VM_IDLE )
	end
end

function SWEP:Think()
	local vm = self.Owner:GetViewModel()
	if !IsValid( vm ) then return end

	local overdrive = self:InOverdrive()
	self:UpdateOverdriveLook( overdrive )
	self:UpdateDrillPitch( overdrive )

	local planted = self:PlantBusy()
	self:UpdatePlantReturn( planted )
	self:UpdateDrillAnimation( vm, planted )
end

function SWEP:PrimaryAttack()
	if self:PlantBusy() then return end

	self.Owner:SetAnimation( PLAYER_ATTACK1 )

	if IsFirstTimePredicted() then
		if !self.Count then
			self.Count = 0
			self.Weapon:SetNextPrimaryFire( CurTime() )
			timer.Simple(16, function()
				if IsValid(self) then
					self.Count = false
				end
			end)
		end

		local vm = self.Owner:GetViewModel()
		self:StartDrillSound()
		local delay = self:InOverdrive() && self.OverdriveRate || ( self.HitRate + ( self.Count / 200 ) )
		self.Weapon:SetNextPrimaryFire( CurTime() + delay )
		self.Weapon:SetNextSecondaryFire( CurTime() + self.HitRate )

		//vm:SendViewModelMatchingSequence( vm:LookupSequence( "misscenter1" ) )

		self:Hitscan()
	end
end

function SWEP:SecondaryAttack()
	if self.Owner:KeyDown( IN_ATTACK ) || self:PlantBusy() then return end

	local wait = self:GetBlastReady() - CurTime()
	if wait > 0 then
		self:ShowBlastCooldown( wait )
		return
	end

	self:StartPlant()
end

function SWEP:ShowBlastCooldown( wait )
	self.Weapon:SetNextSecondaryFire( CurTime() + 2 )
	if SERVER then
		DarkRP.NotifyWithID( self.Owner, "Drill blast is ready in " .. math.ceil( wait ) .. "s.", "Mining" )
	end
end

function SWEP:StartPlant()
	local start = CurTime()
	local returnAt = start + self.PlantHit + self.PlantSink + self.PlantCharge
	self:PlayAnim( ACT_VM_SECONDARYATTACK )
	self.Owner:DoAnimationEvent( ACT_GMOD_GESTURE_ITEM_PLACE )
	self:SetBlastReady( start + self.BlastCooldown )
	self:SaveCooldowns()
	self:SetPlantStart( start )
	self.Weapon:SetNextPrimaryFire( returnAt )
	self.Weapon:SetNextSecondaryFire( returnAt )

	if SERVER then
		timer.Simple( self.PlantHit, function()
			if IsValid( self ) && IsValid( self.Owner ) && self.Owner:GetActiveWeapon() == self && self:GetPlantStart() == start then
				self:Plant()
			end
		end )
	end
end

function SWEP:FindPlantSpot()
	local owner = self.Owner
	local forward = owner:GetForward()
	forward.z = 0
	forward:Normalize()
	local spot = owner:GetPos() + forward * self.PlantDistance
	local tr = util.TraceLine( {
		start = spot + Vector( 0, 0, 40 ),
		endpos = spot - Vector( 0, 0, 80 ),
		mask = MASK_SOLID_BRUSHONLY,
	} )
	if tr.Hit && !tr.StartSolid then
		return tr.HitPos
	end
	return owner:GetPos()
end

function SWEP:SpawnPlantedDrill( spot )
	local start = self:GetPlantStart()
	local drill = ents.Create( "mining_drill_planted" )
	drill:SetPos( spot )
	drill:SetAngles( Angle( 0, self.Owner:EyeAngles().y, 0 ) )
	drill.Drill = self
	drill:SetPlanter( self.Owner )
	drill:SetSinkEnd( start + self.PlantHit + self.PlantSink )
	drill:SetBlastAt( start + self.PlantHit + self.PlantSink + self.PlantCharge )
	drill:Spawn()
end

function SWEP:PlayPlantEffects( spot )
	local dust = EffectData()
	dust:SetOrigin( spot )
	dust:SetScale( 60 )
	util.Effect( "ThumperDust", dust, true, true )
	sound.Play( PlantSound, spot, 80, 100 )
end

function SWEP:Plant()
	local spot = self:FindPlantSpot()
	self:SpawnPlantedDrill( spot )
	self:PlayPlantEffects( spot )
end

function SWEP:PlayRockBurst( ent )
	local burst = EffectData()
	burst:SetOrigin( ent:WorldSpaceCenter() )
	burst:SetScale( 40 )
	burst:SetMagnitude( 0 )
	util.Effect( "mining_drill_blast", burst, true, true )
end

function SWEP:DamageWithBlast( ent )
	local damage = DamageInfo()
	damage:SetDamage( ent.IsMiningBoulder && self.BlastBoulderDamage || self.BlastRockDamage )
	damage:SetAttacker( self.Owner )
	damage:SetInflictor( self )
	damage:SetDamageType( DMG_CLUB )
	damage:SetDamagePosition( ent:WorldSpaceCenter() )
	ent:TakeDamageInfo( damage )
end

function SWEP:PlayBlastEffects( center )
	local blast = EffectData()
	blast:SetOrigin( center )
	blast:SetScale( self.BlastRadius )
	blast:SetMagnitude( 1 )
	util.Effect( "ThumperDust", blast, true, true )
	util.Effect( "mining_drill_blast", blast, true, true )
	util.ScreenShake( center, 16, 60, 1.2, self.BlastRadius * 3 )
	for i = 0, 4 do
		local spot = i == 0 && center || center + Angle( 0, i * 90, 0 ):Forward() * 28
		util.Decal( "Scorch", spot + Vector( 0, 0, 16 ), spot - Vector( 0, 0, 16 ) )
	end
	sound.Play( BlastSound, center, 95, 100 )
end

function SWEP:Blast( center )
	for _, ent in ipairs( ents.FindInSphere( center, self.BlastRadius ) ) do
		if ent.IsMiningRock && !ent.Mined && !ent.Broken then
			if !ent.IsMiningBoulder then
				self:PlayRockBurst( ent )
			end
			self:DamageWithBlast( ent )
		end
	end

	self:PlayBlastEffects( center )
end

function SWEP:Reload()
	if self.Owner:KeyDown( IN_ATTACK ) || CurTime() < self.Weapon:GetNextPrimaryFire() || self:PlantBusy() then return end

	local vm = self.Owner:GetViewModel()
	if vm:GetSequenceActivity( vm:GetSequence() ) == ACT_VM_FIDGET then return end

	self:PlayAnim( ACT_VM_FIDGET )

	local wait = self:OverdriveReadyIn()
	if wait > 0 then
		self:ShowOverdriveCooldown( wait )
		return
	end

	self:StartOverdrive()
end

function SWEP:ShowOverdriveCooldown( wait )
	if SERVER then
		DarkRP.NotifyWithID( self.Owner, "Overdrive is ready in " .. math.ceil( wait ) .. "s.", "Mining" )
	end
end

function SWEP:StartOverdrive()
	self:SetOverdriveStart( CurTime() + self.OverdriveDelay )
	self:SetOverdriveEnd( CurTime() + self.OverdriveDelay + self.OverdriveTime )
	self:SaveCooldowns()
	self.Weapon:SetNextPrimaryFire( CurTime() + self.OverdriveDelay )
end

function SWEP:OnDrop()

	
end

function SWEP:DoImpactEffect()
	return true
end

function SWEP:PlayDrillLoop( act )
	local vm = self.Owner:GetViewModel()
	local loop = self:InOverdrive() && ACT_VM_PRIMARYATTACK || act
	if vm:GetSequenceActivity( vm:GetSequence() ) != loop then
		vm:SendViewModelMatchingSequence( vm:SelectWeightedSequence( loop ) )
	end
end

function SWEP:PlayOverdriveSparks( tr )
	local sparks = EffectData()
	sparks:SetOrigin( tr.HitPos )
	sparks:SetNormal( tr.HitNormal )
	util.Effect( "ManhackSparks", sparks )
end

function SWEP:Hitscan()

	local tr = util.TraceLine( {
		start = self.Owner:EyePos(),
		endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * 80,
		filter = function( ent ) return ent.IsMiningRock end
	} )

	if ( tr.Hit && (!tr.HitEntity || !tr.HitEntity:IsPlayer())) then
		bullet = {}
		bullet.Num    = 1
		bullet.Src    = (self.Owner:GetShootPos() - (self.Owner:EyeAngles():Forward() * 1))
		bullet.Dir    = self.Owner:GetAimVector()
		bullet.Spread = Vector(0, 0, 0)
		bullet.Tracer = 0
		bullet.Force  = 15
		bullet.Hullsize = 0
		bullet.Distance = self.HitDistance * 1
		bullet.Damage = math.random( 3, 8 )
		self.Owner:FireBullets(bullet)

		self:PlayDrillLoop( ACT_VM_HITCENTER )
		if self:InOverdrive() && self.Count % 3 == 0 then
			self:PlayOverdriveSparks( tr )
		end

		self.Count = self.Count + 1
	else
		self:PlayDrillLoop( ACT_VM_MISSCENTER )
	end
end

function SWEP:PreDrawViewModel()
	if self:PlantBusy() && CurTime() >= self:GetPlantStart() + self.PlantHide then
		return true
	end
end

function SWEP:DrawWorldModel( flags )
	if self:IsPlanted() then return end

	self:DrawModel( flags )
end

function SWEP:SaveCooldowns()
	if CLIENT then return end

	local owner = self.Owner
	owner.DrillOverdriveStart = self:GetOverdriveStart()
	owner.DrillOverdriveEnd = self:GetOverdriveEnd()
	owner.DrillBlastReady = self:GetBlastReady()
end

function SWEP:Equip( newOwner )
	self:SetOverdriveStart( newOwner.DrillOverdriveStart || 0 )
	self:SetOverdriveEnd( newOwner.DrillOverdriveEnd || 0 )
	self:SetBlastReady( newOwner.DrillBlastReady || 0 )
end

function SWEP:Deploy()

	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( "draw" ) )
	self:SetIdleTime( CurTime() + vm:SequenceDuration() )
	self.WasPlanted = self:PlantBusy()
	
	self.Weapon:SetNextPrimaryFire( CurTime() + 0.5 )
	self.Weapon:SetNextSecondaryFire( CurTime() + 0.5 )

	return true
end

function SWEP:CancelPendingPlant()
	if CurTime() < self:GetPlantStart() + self.PlantHit then
		self:SetPlantStart( 0 )
		self:SetBlastReady( 0 )
		self:SaveCooldowns()
	end
end

function SWEP:Holster()
	self:StopDrillSound()
	self:SetOverdriveSkin( 0 )
	self:CancelPendingPlant()

	return true
end

function SWEP:OnRemove()
	self:StopDrillSound()
	self:SetOverdriveSkin( 0 )
	
	return true
end

Crafting.RegisterRecipe("weapon_jackhammer_sd", {
    ["bronze_ore"] = 15,
	["gold_ore"] = 10,
    ["platinum_ore"] = 5,
    ["carbon"] = 1,
    ["microchip"] = 2,
    ["junk"] = 10,
}, "Mining Drill", "Drills rocks fast and breaks boulders. R: Overdrive. Right click: Drill blast.", "weapon_jackhammer_sd", "weapon_jackhammer_sd", "models/cg/mining_drill/w_mining_drill.mdl", "Tools")
