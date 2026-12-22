-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr_us_tank_gauss/cl_init.lua
include("shared.lua")
include("sh_tracks.lua")
include("cl_tankview.lua")
include("cl_attached_playermodels.lua")
include("sh_turret.lua")
include("cl_optics.lua")
include("mg_loadouts.lua")

ENT.SignalSprite = Material( "sprites/light_glow02_add" )
ENT.LightMaterial = Material( "effects/lvs/laat_spotlight" )
ENT.GlowMaterial = Material( "sprites/light_glow02_add" )
local mat = Material( "sprites/light_glow02_add" )

ENT.LVSHudPaintFuelText = PPLVSVehicles.Fuel

function ENT:OnSpawn()
	self:CreateBonePoseParameter( "suspension_left_1", self:LookupBone( "sus_l_1" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_2", self:LookupBone( "sus_l_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_3", self:LookupBone( "sus_l_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_4", self:LookupBone( "sus_l_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_5", self:LookupBone( "sus_l_5" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_6", self:LookupBone( "sus_l_6" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_1", self:LookupBone( "sus_r_1" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_2", self:LookupBone( "sus_r_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_3", self:LookupBone( "sus_r_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_4", self:LookupBone( "sus_r_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_5", self:LookupBone( "sus_r_5" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_6", self:LookupBone( "sus_r_6" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	
	self:CreateBonePoseParameter( "hatch_commander", self:LookupBone( "hatch" ), Angle(0,0,-103), Angle(0,0,0), nil, nil )
end

function ENT:OnEngineActiveChanged( Active )
	if Active then
	else
	end
end

function ENT:OnFrame()
	local FT = RealFrameTime()

	self:AimTurret()
	self:HandleWeaponLoadout()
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
		thelamp:SetBrightness( 5 ) 
		thelamp:SetTexture( "effects/flashlight/soft" )
		thelamp:SetColor( Color(255,255,255) ) 
		thelamp:SetEnableShadows( true ) 
		thelamp:SetFarZ( 2500 ) 
		thelamp:SetNearZ( 75 ) 
		thelamp:SetFOV( 75 )
		self.projector = thelamp
	end

	local Dir = SpotLight.Ang:Forward()

	render.SetMaterial( self.GlowMaterial )
	render.DrawSprite( SpotLight.Pos + Dir * 0, 20, 20, Color( 255, 255, 200, 255) )

	render.SetMaterial( self.LightMaterial )
	render.DrawBeam( SpotLight.Pos, SpotLight.Pos + Dir * 180, 50, 0, 0.95, Color( 255, 255, 200, 50) ) 

	if IsValid( self.projector ) then
		self.projector:SetPos( SpotLight.Pos )
		self.projector:SetAngles( SpotLight.Ang )
		self.projector:Update()
	end

	return false
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

