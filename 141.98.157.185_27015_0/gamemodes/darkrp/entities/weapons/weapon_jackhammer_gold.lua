-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_jackhammer_gold.lua
AddCSLuaFile()

SWEP.PrintName				= "Gold Jackhammer"
SWEP.Author				= "SpaceDragon"
SWEP.Instructions			= "Your tool to work in the mine"
SWEP.Category				= "SD SWEP"

SWEP.Slot				= 4
SWEP.SlotPos				= 0

SWEP.Spawnable				= true

SWEP.ViewModel				= Model( "models/props_sd/v_jackhammer.mdl" )
SWEP.WorldModel				= Model( "models/props_sd/w_jackhammer.mdl" )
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
SWEP.HitRate			=  0.06
SWEP.MinDamage			= 10
SWEP.MaxDamage			= 50

local SwingSound = "sd_sounds/jackhammer/idle.wav"
local HitSoundWorld = "sd_sounds/jackhammer/hit.wav"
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
	self:SetHoldType( "crossbow" )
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

function SWEP:PrimaryAttack()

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
		self:EmitPredictedSound( SwingSound )
		self.Weapon:SetNextPrimaryFire( CurTime() + (self.HitRate + (self.Count / 200)))
		self.Weapon:SetNextSecondaryFire( CurTime() + self.HitRate )

		//vm:SendViewModelMatchingSequence( vm:LookupSequence( "misscenter1" ) )

		self:Hitscan()
	end
end

function SWEP:SecondaryAttack()
end

function SWEP:OnDrop()

	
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

		self:EmitPredictedSound( SwingSound )

		local vm = self.Owner:GetViewModel()
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "hitcenter1" ) )

		self:EmitPredictedSound( HitSoundWorld )
		self.Count = self.Count + 1
	else
		local vm = self.Owner:GetViewModel()
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "misscenter1" ) )
	end
end

SWEP.Material = "models/shiny"
local gold = Color(255,215,0, 255)

function SWEP:MakeGold()
	if !IsValid(self.Owner) then return end

	local vm = self.Owner:GetViewModel()
	
	if !IsValid(vm) then return end

	vm:SetMaterial(self.Material)
	vm:SetColor(gold)
end

function SWEP:RemoveGold()
	if !IsValid(self.Owner) then return end

	local vm = self.Owner:GetViewModel()

	if !IsValid(vm) then return end

	vm:SetMaterial("")
	vm:SetColor(Color(255,255,255,255))
end

function SWEP:Deploy()
	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( "draw" ) )

	self:MakeGold()
	
	self.Weapon:SetNextPrimaryFire( CurTime() + 0.5 )
	self.Weapon:SetNextSecondaryFire( CurTime() + 0.5 )

	return true
end

function SWEP:Holster()
	self:RemoveGold()

	return true
end

function SWEP:OnRemove()
	self:RemoveGold()
	
	return true
end

-- local WorldModel = ClientsideModel(SWEP.WorldModel, RENDERGROUP_BOTH)
-- WorldModel:SetColor(gold)
-- WorldModel:SetNoDraw(true)
-- WorldModel:SetRenderMode( RENDERMODE_TRANSCOLOR )
-- function SWEP:DrawWorldModel()
-- 	local _Owner = self:GetOwner()

-- 	if (IsValid(_Owner)) then
-- 		-- Specify a good position
-- 		local offsetVec = Vector(4, -2, 5)
-- 		local offsetAng = Angle(-180, -180, 0)
		
-- 		local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand") -- Right Hand
-- 		if !boneid then return end

-- 		local matrix = _Owner:GetBoneMatrix(boneid)
-- 		if !matrix then return end

-- 		local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

-- 		WorldModel:SetPos(newPos)
-- 		WorldModel:SetAngles(newAng)

-- 		WorldModel:SetupBones()
-- 	else
-- 		WorldModel:SetPos(self:GetPos())
-- 		WorldModel:SetAngles(self:GetAngles())
-- 	end
	
-- 	WorldModel:SetRenderMode( RENDERMODE_TRANSCOLOR )
-- 	WorldModel:SetColor(gold)
-- 	WorldModel:SetMaterial(self.Material)
-- 	render.SetColorModulation(gold.r / 255, gold.g / 255, gold.b / 255)
-- 	WorldModel:DrawModel()
-- 	render.SetColorModulation(1, 1, 1, 255)
-- end
