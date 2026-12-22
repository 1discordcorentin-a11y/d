-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ah50_wings_mg/cl_init.lua
include("shared.lua")
include( "sh_mainweapons.lua" )
include("cl_attached_playermodels.lua")

ENT.SignalSprite = Material( "sprites/light_glow02_add" )
ENT.LightMaterial = Material( "effects/lvs/laat_spotlight" )
ENT.GlowMaterial = Material( "sprites/light_glow02_add" )
local mat = Material( "sprites/light_glow02_add" )

function ENT:CalcViewOverride( ply, pos, angles, fov, pod )
	if pod == self:GetDriverSeat() then

		if pod:GetThirdPersonMode() then
			pos = pos + self:GetUp() * 0 + self:GetRight() * 0 + self:GetForward() * 0, angles, fov
		end

		return pos, angles, fov
	end

	return pos, angles, fov
end

local angle_zero = Angle(0,0,0)

function ENT:DamageFX()
	self.nextDFX1 = self.nextDFX1 or 0
	self.nextDFX2 = self.nextDFX2 or 0

	if self.nextDFX1 < CurTime() then
		self.nextDFX1 = CurTime() + 0.05

		local HP = self:GetHP()
		local MaxHP = self:GetMaxHP()

		if HP > MaxHP * 0.5 then return end

		local effectdata = EffectData()
			effectdata:SetOrigin( self:LocalToWorld( Vector(-66,17,103) ) )
			effectdata:SetNormal( self:GetUp() )
			effectdata:SetMagnitude( math.Rand(0.5,1.5) )
			effectdata:SetEntity( self )
		util.Effect( "lvs_exhaust_fire", effectdata )
	end
	
	if self.nextDFX2 < CurTime() then
		self.nextDFX2 = CurTime() + 0.05

		local HP = self:GetHP()
		local MaxHP = self:GetMaxHP()

		if HP > MaxHP * 0.25 then return end

		local effectdata = EffectData()
			effectdata:SetOrigin( self:LocalToWorld( Vector(-66,-17,103) ) )
			effectdata:SetNormal( self:GetUp() )
			effectdata:SetMagnitude( math.Rand(0.5,1.5) )
			effectdata:SetEntity( self )
		util.Effect( "lvs_exhaust_fire", effectdata )
	end
end

function ENT:OnFrame()
	self:AnimRotor()
	self:DamageFX()
end

function ENT:AnimRotor()
	local RPM = self:GetThrottle() * 2500

	self.RPM = self.RPM and (self.RPM + RPM * RealFrameTime() * 0.5) or 0
	
	self:ManipulateBoneAngles( self:LookupBone( "rot_top" ), Angle( self.RPM,0,0) )
	self:ManipulateBoneAngles( self:LookupBone( "rot_bott" ), Angle( -self.RPM,0,0) )
	self:InvalidateBoneCache()
end

function ENT:RemoveLight()
	if IsValid( self.projector ) then
		self.projector:Remove()
		self.projector = nil
	end
end

function ENT:OnRemoved()
	self:RemoveLight()
end

function ENT:PreDrawTranslucent()
	if not self:GetLightsEnabled() then 
		self:RemoveLight()

		return false
	end

	local SpotLight = self:GetAttachment( self:LookupAttachment( "light" ) )
	if not SpotLight then return end

	if not IsValid( self.projector ) then
		local thelamp = ProjectedTexture()
		thelamp:SetBrightness( 10 ) 
		thelamp:SetTexture( "effects/flashlight/soft" )
		thelamp:SetColor( Color(255,255,255) ) 
		thelamp:SetEnableShadows( true ) 
		thelamp:SetFarZ( 3500 ) 
		thelamp:SetNearZ( 75 ) 
		thelamp:SetFOV( 75 )
		self.projector = thelamp
	end

	local Dir = SpotLight.Ang:Forward()

	render.SetMaterial( self.GlowMaterial )
	render.DrawSprite( SpotLight.Pos + Dir * -1, 45, 45, Color( 255, 255, 200, 255) )

	render.SetMaterial( self.LightMaterial )
	render.DrawBeam( SpotLight.Pos, SpotLight.Pos + Dir * 100, 70, 0, 0.95, Color( 255, 255, 200, 50) )

	if IsValid( self.projector ) then
		self.projector:SetPos( SpotLight.Pos )
		self.projector:SetAngles( SpotLight.Ang )
		self.projector:Update()
	end

	return false
end

function ENT:PostDrawTranslucent()
	self:PreDrawTranslucent()
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

