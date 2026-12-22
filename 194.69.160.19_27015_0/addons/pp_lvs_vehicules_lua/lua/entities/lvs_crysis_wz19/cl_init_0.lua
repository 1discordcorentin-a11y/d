-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis_wz19/cl_init.lua
include("shared.lua")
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

function ENT:DamageFX()
	self.nextDFX1 = self.nextDFX1 or 0
	self.nextDFX2 = self.nextDFX2 or 0

	if self.nextDFX1 < CurTime() then
		self.nextDFX1 = CurTime() + 0.05

		local HP = self:GetHP()
		local MaxHP = self:GetMaxHP()

		if HP > MaxHP * 0.45 then return end

		local effectdata = EffectData()
			effectdata:SetOrigin( self:LocalToWorld( Vector(-6,48,82) ) )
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
			effectdata:SetOrigin( self:LocalToWorld( Vector(-6,-48,82) ) )
			effectdata:SetNormal( self:GetUp() )
			effectdata:SetMagnitude( math.Rand(0.5,1.5) )
			effectdata:SetEntity( self )
		util.Effect( "lvs_exhaust_fire", effectdata )
	end
end

function ENT:OnFrame()
	local FT = RealFrameTime()
	self:AnimRotor(FT)
	self:DamageFX()
	self:AnimLandingGear(FT)
	self:AnimSideDoor( FT )
	self:AnimControlSurfaces( FT )
end

function ENT:AnimSideDoor( FT )
	local SideDoorUp = self:GetDoorSide() and 80 or 0	
	local RateB = 55 * FT
	
	self.smB = self.smB and self.smB + math.Clamp(SideDoorUp - self.smB,-RateB,RateB) or 0
	
	if not self.SideDoorUpL then
		self.SideDoorUpL = self:LookupBone( "hatch_l_up" ) 
	else
		self:ManipulateBoneAngles( self.SideDoorUpL, Angle( 1.1,self.smB,-1.2) )
	end
	if not self.SideDoorUpR then
		self.SideDoorUpR = self:LookupBone( "hatch_r_up" ) 
	else
		self:ManipulateBoneAngles( self.SideDoorUpR, Angle( 0,-self.smB,0) )
	end
	
	local SideDoorDown = self:GetDoorSide() and 165 or 0
	local RateA = 100 * FT
	
	self.smA = self.smA and self.smA + math.Clamp(SideDoorDown - self.smA,-RateA,RateA) or 0

	if not self.SideDoorDownL then
		self.SideDoorDownL = self:LookupBone( "hatch_l_down" ) 
	else
		self:ManipulateBoneAngles( self.SideDoorDownL, Angle( 2.7,-self.smA,-0.7) )
	end
	if not self.SideDoorDownR then
		self.SideDoorDownR = self:LookupBone( "hatch_r_down" ) 
	else
		self:ManipulateBoneAngles( self.SideDoorDownR, Angle( 0,self.smA,0) )
	end	
end

function ENT:AnimLandingGear( frametime )
	self._smLandingGear = self._smLandingGear and self._smLandingGear + ((1 - self:GetLandingGear()) - self._smLandingGear) * frametime * 2 or 0
	local Hatch = self._smLandingGear ^ 5.5
	local Gear = self._smLandingGear
	
	--self:ManipulateBoneAngles( self:LookupBone( "hatch_l" ), Angle( 90 * (1 - Hatch),0,0) )
	--self:ManipulateBoneAngles( self:LookupBone( "hatch_r" ), Angle( -90 * (1 - Hatch),0,0) )
	
	self.LandGearF = self:LookupBone( "gear_f" )
	self.LandGearL = self:LookupBone( "gear_l" )
	self.LandGearR = self:LookupBone( "gear_r" )
	
	self:ManipulateBoneAngles( self.LandGearF, Angle( 0,0,-95 * Gear) )
	self:ManipulateBoneAngles( self.LandGearL, Angle( 0,20 * Gear,0) )
	self:ManipulateBonePosition( self.LandGearL, Vector( -25 * Gear,0,40 * Gear) )
	self:ManipulateBoneAngles( self.LandGearR, Angle( 0,-20 * Gear,0) )
	self:ManipulateBonePosition( self.LandGearR, Vector( 25 * Gear,0,40 * Gear) )
	
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_l_01" ), Angle( 80 * Gear,0,0) )
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_l_02" ), Angle( 45 * Gear,-0.8 * Gear,-0.45 * Gear) )
	
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_r_01" ), Angle( 75.2 * Gear,0,0) )
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_r_02" ), Angle( -45 * Gear,0.8 * Gear,-0.45 * Gear) )
	
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_f_01" ), Angle( 0,91 * Gear,-0.5 * Gear) )
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_f_02" ), Angle( 0,-91 * Gear,-0.5 * Gear) )
	
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_f_03" ), Angle( 5 * (1 - Hatch),-100 * (1 - Hatch),-5 * (1 - Hatch)) )
	self:ManipulateBoneAngles( self:LookupBone( "g_hatch_f_04" ), Angle( -5 * (1 - Hatch),100 * (1 - Hatch),-5 * (1 - Hatch)) )
	
	--self.LandGearL = self:LookupBone( "gear_l" )
	
	--self:ManipulateBonePosition( self.LandGearL, Vector( 0,32 * self._smLandingGear,20 * self._smLandingGear) )
	--self:ManipulateBoneAngles( self.LandGearL, Angle( 0,0,30 * self._smLandingGear) )
	--self:ManipulateBonePosition( self:LookupBone( "gear_l_sus" ), Vector( 0,10 * self._smLandingGear,0) )
	--self:ManipulateBoneAngles( self:LookupBone( "gearl_hatchl" ), Angle( 110 * (1 - gExp),0,0) )
end

function ENT:AnimRotor()
	local RPM = self:GetThrottle() * 4500

	self.RPM = self.RPM and (self.RPM + RPM * RealFrameTime() * 0.5) or 0

	local Rot1 = Angle(self.RPM,0,0)
	Rot1:Normalize() 
	
	local Rot2 = Angle(0,0,-self.RPM * 1)
	Rot2:Normalize() 

	self:ManipulateBoneAngles( self:LookupBone( "rotor_m" ) , Rot1 )
	self:ManipulateBoneAngles( self:LookupBone( "rotor_t" ) , Rot2 )
end

function ENT:AnimControlSurfaces( frametime )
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
		thelamp:SetBrightness( 15 ) 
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
	render.DrawSprite( SpotLight.Pos + Dir * -1, 20, 20, Color( 255, 255, 200, 255) )

	render.SetMaterial( self.LightMaterial )
	render.DrawBeam( SpotLight.Pos, SpotLight.Pos + Dir * 180, 60, 0, 0.95, Color( 255, 255, 200, 50) ) 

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

