-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_c1_vtol_cargo_h/cl_init.lua
include("shared.lua")

ENT.SignalSprite = Material( "sprites/light_glow02_add" )
ENT.LightMaterial = Material( "effects/lvs/laat_spotlight" )
ENT.GlowMaterial = Material( "sprites/light_glow02_add" )
local mat = Material( "sprites/light_glow02_add" )

function ENT:OnFrame()
	local HeldEntity = self:GetHeldEntity()

	local IsHeld = IsValid( HeldEntity )

	if IsHeld ~= self._oldHeldEntity then
		self._oldHeldEntity = IsHeld

		if IsHeld then
			self:BuildFilter()
		else
			self:ResetFilters()
		end
	end

	local FT = RealFrameTime()

	self:AnimLandingGear( FT )
	self:AnimControlSurfaces( FT )
end

function ENT:AnimLandingGear( frametime )
	self._smLandingGear = self._smLandingGear and self._smLandingGear + ((1 - self:GetLandingGear()) - self._smLandingGear) * frametime * 2 or 0
	local gExp = self._smLandingGear ^ 5.5
	
	self:ManipulateBoneAngles( self:LookupBone( "gear_f_01" ), Angle( 0,0,-95 * self._smLandingGear) )
	self:ManipulateBoneAngles( self:LookupBone( "gear_f_02" ), Angle( 0,0,45 * self._smLandingGear) )
	self:ManipulateBonePosition( self:LookupBone( "gear_b" ), Vector( 0,6 * self._smLandingGear,48 * self._smLandingGear ) )
	
	--self:ManipulateBoneAngles( self:LookupBone( "wing_l_02" ), Angle( -89 * self._smLandingGear,0,0 ) )
	--self:ManipulateBoneAngles( self:LookupBone( "wing_r_02" ), Angle( 89 * self._smLandingGear,0,0 ) )
end

function ENT:AnimControlSurfaces( frametime )
	local FT = frametime * 5

	local Steer = self:GetSteer()		
	local ThrottleZero = self:GetThrottle() <= 0.7
	
	local VelL = self:WorldToLocal( self:GetPos() + self:GetVelocity() * 0.08 )
	
	local Pitch = -Steer.y * 30
	local Yaw = -Steer.z * 20
	
	local EngineMain = self:GetThrottle() * -85
	local EngineSecond = self:GetThrottle() * 65
	
	self.smPitch = self.smPitch and self.smPitch + (Pitch - self.smPitch) * FT or 0
	self.smYaw = self.smYaw and self.smYaw + (Yaw - self.smYaw) * FT or 0
	
	self:ManipulateBoneAngles( self:LookupBone( "engine_f" ) , Angle( 0,0,EngineMain - 0 ) )
	self:ManipulateBoneAngles( self:LookupBone( "engine_b" ) , Angle( 0,0,EngineMain - 0 ) )
	--self:ManipulateBoneAngles( self:LookupBone( "wing_r_01" ) , Angle( 0,0,EngineMain - 0 ) )
	
	if self:GetEngineActive() then
	if ThrottleZero then
		local Roll = -Steer.x * 20
		self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
		self:ManipulateBoneAngles( self:LookupBone( "eng_f_l" ), Angle( 0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "eng_b_l" ), Angle( 0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "eng_f_r" ), Angle( 0,0,-self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "eng_b_r" ), Angle( 0,0,-self.smRoll) )
	else
		local Roll = Steer.x * 10
		self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
		self:ManipulateBoneAngles( self:LookupBone( "eng_f_l" ), Angle( 0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "eng_b_l" ), Angle( 0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "eng_f_r" ), Angle( 0,0,-self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "eng_b_r" ), Angle( 0,0,-self.smRoll) )
	end
	end
	
	--self:ManipulateBoneAngles( self:LookupBone( "Wing_mid" ), Angle( 0,0,self.smPitch) )
	
	--self:ManipulateBoneAngles( self:LookupBone( "Wing_L1" ), Angle( 0,0,-self.smRoll ) )
	--self:ManipulateBoneAngles( self:LookupBone( "Wing_R1" ), Angle( 0,0,self.smRoll ) )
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
	render.DrawSprite( SpotLight.Pos + Dir * -1, 20, 20, Color( 255, 255, 200, 255) )

	render.SetMaterial( self.LightMaterial )
	render.DrawBeam( SpotLight.Pos, SpotLight.Pos + Dir * 100, 50, 0, 0.95, Color( 255, 255, 200, 50) ) 

	if IsValid( self.projector ) then
		self.projector:SetPos( SpotLight.Pos )
		self.projector:SetAngles( SpotLight.Ang )
		self.projector:Update()
	end

	return false
end

local suspension=Material("cable/cable2")
local cableTint=Color(175,181,189)
local hangers={
	{Vector(-105,-27,12),Vector(-46,-40,91)},
	{Vector(-105,27,12),Vector(-46,40,91)},
	{Vector(-25,-27,10),Vector(44,-40,94)},
	{Vector(-25,27,10),Vector(44,40,94)}
}
function ENT:PostDrawTranslucent()
	local cargo=self:GetHeldEntity()
	if not IsValid(cargo) or cargo:IsDormant() then return end
	if cargo:GetClass()~="lvs_spidertank" and cargo.Base~="lvs_spidertank" then return end
	render.SetMaterial(suspension)
	for _,pair in ipairs(hangers) do
		local upper=self:LocalToWorld(pair[1])
		local lower=cargo:LocalToWorld(pair[2])
		render.DrawBeam(upper,lower,3.8,0,upper:Distance(lower)/36,cableTint)
	end
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

