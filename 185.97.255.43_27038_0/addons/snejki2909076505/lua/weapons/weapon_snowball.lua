-- oink.industries
-- lua source: addons/snejki2909076505/lua/weapons/weapon_snowball.lua
--hey guys
--I did everything in a hurry, so I'll finish the addon and fix the bugs later
AddCSLuaFile()

SWEP.Base                   = "weapon_ballbase"

if CLIENT then
	SWEP.PrintName			= "Snowball"
	SWEP.Author				= "Model&Code&Anim: ESSTX / Anim: NSTF"
	SWEP.Instructions		= "#esstx.ins"
	SWEP.Category 			= "Winter"
	SWEP.DrawAmmo 			= true
	SWEP.DrawWeaponInfoBox	= true
	SWEP.Slot				= 1
	SWEP.SlotPos			= 2
	SWEP.DrawCrosshair		= false
	local _cvLH = GetConVar("cl_sbw_lefthandedsnowball")
	SWEP.ViewModelFlip 		= _cvLH and _cvLH:GetBool() or false
end

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Weight					= 0
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= false

SWEP.ViewModel				= "models/weapons/winterland/v_snowball.mdl"
SWEP.WorldModel				= "models/weapons/winterland/p_snowball.mdl"

SWEP.Primary.ClipSize		= 5
SWEP.Primary.DefaultClip	= 5
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "snowball"

SWEP.Secondary.ClipSize 	= -1
SWEP.Secondary.DefaultClip 	= -1
SWEP.Secondary.Automatic 	= false
SWEP.Secondary.Ammo 		= "none"

SWEP.ThrowSound = "weapons/throw_snowball.wav"

SWEP.EventEquip = function(self)
	if SERVER then
		local playSnd = true
		if _G.SBWNeon and _G.SBWNeon.Global then playSnd = (_G.SBWNeon.Global.giveSound ~= false) end
		if playSnd then
			self.Weapon:EmitSound("effects/give_snowball.wav", 65)
		end
	end
end
SWEP.EventTake = function(self)
	self:SetClip1( self:Clip1() + 1 )
end
SWEP.EventTakePressed = function(self)
	if CLIENT then return end
	local cGSFG = GetConVar( "sv_sbw_grabsnowballfromgrass" ):GetBool()
	if(self:Clip1() < self:GetMaxClip1())then
		local tr = util.TraceLine( {
			start = self.Owner:GetShootPos(),
			endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector()*120,
			filter = self.Owner
		} )
		if StormFox2 then
			if(tr.MatType == 85)then
				if(StormFox2.Temperature.Get()<-3)then
					self:TakePressed()
				end
			end
		else
			if cGSFG then
				if(tr.MatType == 85)then
					if(self:Clip1() < self.Primary.DefaultClip) then
						self:TakePressed()
					end
				end
			else
				if(tr.MatType == 74)then
					if(self:Clip1() < self.Primary.DefaultClip) then
						self:TakePressed()
					end
				end
			end
		end
	end
end
SWEP.EventAttack = function(self)
	if SERVER and self:Clip1() < 5 then
		self:SetClip1(5)
	end
end
SWEP.EventThrow = function(self, Strength, Spread)
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if CLIENT then return end

	-- Анти-спам: не больше 6 активных снежков в полёте от одного игрока одновременно (0 лагов!)
	owner._SBWActiveBalls = owner._SBWActiveBalls or {}
	local alive = {}
	for i = 1, #owner._SBWActiveBalls do
		if IsValid(owner._SBWActiveBalls[i]) then alive[#alive + 1] = owner._SBWActiveBalls[i] end
	end
	while #alive >= 6 do
		local oldBall = table.remove(alive, 1)
		if IsValid(oldBall) then oldBall:Remove() end
	end
	owner._SBWActiveBalls = alive

	local prof = (_G.SBWNeon and _G.SBWNeon.GetProfileFor) and _G.SBWNeon.GetProfileFor(owner) or {}
	local ent = ents.Create( "snowball" )
	if not IsValid(ent) then return end

	ent.Thrower = owner
	ent.SBWProfile = table.Copy(prof)

	-- Бросок от правой руки (естественная траектория, не из центра лица!)
	local ang = owner:EyeAngles()
	local pos = owner:EyePos() + ang:Forward() * 18 + ang:Right() * 7 - ang:Up() * 5
	ent:SetPos( pos )
	ent:SetAngles( ang )
	ent:SetOwner( owner )
	ent:Spawn()
	owner._SBWActiveBalls[#owner._SBWActiveBalls + 1] = ent

	local phys = ent:GetPhysicsObject()
	if not IsValid(phys) then ent:Remove() return end

	local spdMult = math.Clamp(tonumber(prof.speedMult) or 1.0, 0.5, 2.0)
	local vel = owner:GetVelocity()
	local dir = owner:GetAimVector() * ((Strength + 750) * spdMult)

	local sp = Spread or 0
	if sp < 2 then sp = 0 else sp = math.random(-math.floor(sp), math.floor(sp)) end
	phys:SetVelocity(dir + (vel * 0.4) + Vector(sp, sp, 40))
end
SWEP.EventInspect = function(self)
	if CLIENT then
				timer.Create("particle_snowball_preview", self:SequenceDuration()-1.3, 1, function()
					if not IsValid(self) or not IsValid(self:GetOwner()) then return end
					local viewModel = self:GetOwner():GetViewModel()
					if not IsValid(viewModel) then return end
					local bone = viewModel:GetBoneMatrix(39)
					if(!bone)then return end
					--print(viewModel:GetBoneName(39 ))
					local posBone = bone:GetTranslation()
					local emitter = ParticleEmitter( posBone )
					for i = 1, 100 do
						local part = emitter:Add( "effects/splash"..math.random(2,4), posBone )
						if ( part ) then
							part:SetDieTime( 4 )
							part:SetStartAlpha( 255 )
							part:SetEndAlpha( 0 )
							part:SetStartSize( math.random(0.2, 0.6) )
							part:SetEndSize( 0 )
							part:SetGravity( Vector( 0, 0, math.random(-120, -30) ) )
							part:SetAngles( Angle( math.random(0, 360), math.random(0, 360), math.random(0, 360) ) )
							local randVec = VectorRand() * 10
							part:SetVelocity( Vector(randVec.x, randVec.y, randVec.z * 0.1) )
						end
					end
					emitter:Finish()
				end)
			end
end
