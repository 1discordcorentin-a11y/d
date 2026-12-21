-- oink.industries
-- lua source: lua/effects/q3mflash_base/init.lua
EFFECT.LifeTime = .02
EFFECT.Scale = 1
EFFECT.RandomMin = -10
EFFECT.RandomMax = 10

function EFFECT:GetMuzzlePos(Position, Ent, Attachment)

	local Ang = Angle()

	if IsValid(Ent) and Ent:IsWeapon() then
		local ply = LocalPlayer()
		local specply = ply:GetObserverTarget()
		local owner = Ent:GetOwner()

		-- Shoot from the viewmodel
		if Ent:IsCarriedByLocalPlayer() and !ply:ShouldDrawLocalPlayer() or ply:GetObserverMode() == OBS_MODE_IN_EYE and IsValid(specply) and owner == specply then

			local ViewModel = ply:GetViewModel()
			if ViewModel:IsValid() then
				local att = ViewModel:GetAttachment(Attachment)
				if att then
					Position = att.Pos
					Ang = att.Ang
				end
			end

		-- Shoot from the world model
		else

			if IsValid(owner) and (ply:IsLineOfSightClear(owner) or owner == ply) then
				local att = Ent:GetAttachment(Attachment)
				if att then
					Position = att.Pos
					Ang = att.Ang
				end
			end

		end
		
	end

	return Position, Ang

end

local cvar_muzzleflash = GetConVar("q3_cl_muzzleflash")

function EFFECT:IsEnabled()
	return !cvar_muzzleflash or cvar_muzzleflash:GetBool()
end

function EFFECT:Init(data)
	self.Position = data:GetOrigin()
	self.WeaponEnt = data:GetEntity()
	self.Attachment = data:GetAttachment()
	self.Time = FrameTime() + self.LifeTime
	
	self:SetModel("models/weapons/quake3/muzzleflash.mdl")
	self:SetMaterial("models/weapons/quake3/muzzleflash/"..self.MatSprite)
	local scale = self.Scale
	if IsValid(self.WeaponEnt) and self.WeaponEnt:IsWeapon() and self.WeaponEnt:IsCarriedByLocalPlayer() and !LocalPlayer():ShouldDrawLocalPlayer() then
		scale = scale * (LocalPlayer():GetFOV() / 90)^1.5
	end
	if scale != 1 then self:SetModelScale(scale) end
	if self.SetMuzzleflashColor then self:SetMuzzleflashColor(data) end
	if render.GetHDREnabled() then -- saving your eyes on HDR maps
		local colscale = .7
		local col = self:GetColor()
		self:SetColor(Color(col.r * colscale, col.g * colscale, col.b * colscale))
	end
	
	if !self.CreateSmoke then return end

	local smokepos = self:GetTracerShootPos(self.Position, self.WeaponEnt, self.Attachment)
	if !self.WeaponEnt or !IsValid(self.WeaponEnt) or !smokepos then return end
	local emitter = ParticleEmitter(smokepos)
	
	local particle = emitter:Add( "particle/particle_smokegrenade", smokepos )
		particle:SetVelocity( 120 * data:GetNormal() + 8 * VectorRand() )
		particle:SetAirResistance( 400 )
		particle:SetGravity( Vector(0, 0, math.Rand(100, 200) ) )
		particle:SetDieTime( math.Rand( 0.8, 1.0 ) )
		particle:SetStartAlpha( math.Rand( 140, 200 ) )
		particle:SetEndAlpha( 0 )
		particle:SetStartSize( math.Rand( 10, 15 ) )
		particle:SetEndSize( math.Rand( 30, 35 ) )
		particle:SetRoll( math.Rand( -25, 25 ) )
		particle:SetRollDelta( math.Rand( -0.05, 0.05 ) )
		particle:SetColor( 255, 255, 255 )

	emitter:Finish()
	
	self:SetRenderBoundsWS(smokepos, self.Position)
end

function EFFECT:Think()
	self.Time = self.Time - FrameTime()
	return self.Time > 0
end

function EFFECT:Render()
	if !self:IsEnabled() then return end
	local MuzzlePos = self:GetMuzzlePos(self.Position, self.WeaponEnt, self.Attachment)
	if !self.WeaponEnt or !IsValid(self.WeaponEnt) or !MuzzlePos then return end
	local owner = self.WeaponEnt:GetOwner()
	local aimPos = IsValid(owner) and owner:IsPlayer() and owner:GetAimVector() or self.WeaponEnt:GetForward()
	local ang = aimPos:Angle()
	ang[3] = math.random(self.RandomMin, self.RandomMax)
	self:SetPos(MuzzlePos)
	self:SetAngles(ang)
	self:SetupBones()
	self:DrawModel()
	self:SetRenderBoundsWS(MuzzlePos, self.Position)
end
