-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_fnd_m3a5_plas/cl_init.lua
include("shared.lua")
include("sh_tracks.lua")
include("cl_tankview.lua")
include("cl_attached_playermodels.lua")
include("sh_turret.lua")
include("cl_optics.lua")
include("sh_weapons_mgf.lua")
include("sh_weapons_mgl.lua")
include("sh_weapons_mgr.lua")

local switch = Material("lvs/weapons/change_ammo.png")
local AP = Material("lvs/weapons/ammo/us_120mm_ap.png")
local HE = Material("lvs/weapons/ammo/us_120mm_he.png")
function ENT:DrawWeaponIcon( PodID, ID, x, y, width, height, IsSelected, IconColor )
	local Icon = self:GetUseHighExplosive() and HE or AP

	surface.SetMaterial( Icon )
	surface.DrawTexturedRect( x, y, width, height )

	local ply = LocalPlayer()

	if not IsValid( ply ) or self:GetSelectedWeapon() ~= 1 then return end

	surface.SetMaterial( switch )
	surface.DrawTexturedRect( x + width + 5, y + 7, 24, 24 )

	local buttonCode = ply:lvsGetControls()[ "CAR_SWAP_AMMO" ]

	if not buttonCode then return end

	local KeyName = input.GetKeyName( buttonCode )

	if not KeyName then return end

	draw.DrawText( KeyName, "DermaDefault", x + width + 17, y + height * 0.5 + 7, Color(0,0,0,IconColor.a), TEXT_ALIGN_CENTER )
end

function ENT:OnSpawn()
	self:CreateBonePoseParameter( "suspension_left_1", self:LookupBone( "sus_l_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_2", self:LookupBone( "sus_l_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_3", self:LookupBone( "sus_l_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_4", self:LookupBone( "sus_l_5" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_5", self:LookupBone( "sus_l_6" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_6", self:LookupBone( "sus_l_7" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_1", self:LookupBone( "sus_r_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_2", self:LookupBone( "sus_r_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_3", self:LookupBone( "sus_r_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_4", self:LookupBone( "sus_r_5" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_5", self:LookupBone( "sus_r_6" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_6", self:LookupBone( "sus_r_7" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	
	self:CreateBonePoseParameter( "hatch_commander", self:LookupBone( "hatch" ), Angle(90,0,0), Angle(0,0,0), nil, nil )
end

function ENT:OnEngineActiveChanged( Active )
	if Active then
		--self:EmitSound( "engines/t72/engine_start.wav", 85, 100,  LVS.EngineVolume )
	else
		--self:EmitSound( "engines/t72/engine_stop.wav", 85, 100,  LVS.EngineVolume )
	end
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

