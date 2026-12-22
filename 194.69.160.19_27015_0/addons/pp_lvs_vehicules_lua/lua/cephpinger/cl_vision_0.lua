-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/cl_vision.lua
local P = CEPHPINGER

P.Vision = P.Vision or false

local WHITE = CreateMaterial( "cephpinger_vision_white", "UnlitGeneric", {
	[ "$basetexture" ] = "color/white",
	[ "$model" ] = 1,
} )

local HEX = Material( "cephpinger/hud/hexgrid" )
local VIGNETTE = Material( "vgui/gradient-u" )

local GRADE = {
	[ "$pp_colour_addr" ] = 0.05,
	[ "$pp_colour_addg" ] = 0,
	[ "$pp_colour_addb" ] = 0,
	[ "$pp_colour_brightness" ] = -0.07,
	[ "$pp_colour_contrast" ] = 1.35,
	[ "$pp_colour_colour" ] = 0.15,
	[ "$pp_colour_mulr" ] = 0.35,
	[ "$pp_colour_mulg" ] = 0,
	[ "$pp_colour_mulb" ] = 0,
}

local function Pinger()
	local ply = LocalPlayer()

	if not IsValid( ply ) or not ply.lvsGetVehicle then return end

	local ent = ply:lvsGetVehicle()

	if not IsValid( ent ) or not ent.PG_Dead or ent:GetDriver() ~= ply or PPGM.EMP.LocalActive() then return end

	return ent
end

function P.VisionActive()
	return P.Vision and IsValid( Pinger() )
end

hook.Add( "Think", "cephpinger_vision_key", function()
	local ply = LocalPlayer()

	if not IsValid( ply ) or not ply.lvsKeyDown then return end

	local Down = ply:lvsKeyDown( "CEPH_VISION" ) and IsValid( Pinger() )

	if Down and not P._visionHeld then
		P.Vision = not P.Vision
		P.VisionT = RealTime()

		PPLVSAudio.Cue( P.Vision and "cephpinger/servo_up_01.wav" or "cephpinger/servo_down_01.wav" )
	end

	P._visionHeld = Down
end )

local function Glow( ent, Self )
	if ent == Self or ent:GetNoDraw() or ent:GetParent() == Self then return end

	if ent:IsPlayer() then
		if not ent:Alive() or ent:InVehicle() then return end

		return 1, 0.45, 0.15
	end

	if ent:IsNPC() or ent:IsNextBot() then
		if ent:Health() > 0 then return 1, 0.45, 0.15 end

		return
	end

	if ent.LVS and ent.GetEngineActive then
		if ent:GetEngineActive() then return 1, 0.8, 0.35 end

		return 0.55, 0.42, 0.2
	end
end

hook.Add( "PostDrawOpaqueRenderables", "cephpinger_vision", function( Depth, Sky )
	if Depth or Sky or not P.VisionActive() then return end

	local Self = Pinger()

	render.MaterialOverride( WHITE )
	render.SuppressEngineLighting( true )
	render.OverrideDepthEnable( true, false )
	render.DepthRange( 0, 0.9995 )

	for _, ent in ipairs( ents.FindInSphere( EyePos(), 7000 ) ) do
		if IsValid( ent ) then
			local r, g, b = Glow( ent, Self )

			if r then
				render.SetColorModulation( r, g, b )
				render.SetBlend( 1 )
				ent:DrawModel()
			end
		end
	end

	render.SetColorModulation( 1, 1, 1 )
	render.DepthRange( 0, 1 )
	render.OverrideDepthEnable( false, false )
	render.SuppressEngineLighting( false )
	render.MaterialOverride()
end )

hook.Add( "RenderScreenspaceEffects", "cephpinger_vision", function()
	if not P.VisionActive() then return end

	DrawColorModify( GRADE )
	DrawBloom( 0.6, 1.6, 5, 5, 1, 1, 1, 0.35, 0.25 )
end )

hook.Add( "HUDPaint", "cephpinger_vision_overlay", function()
	if not P.VisionActive() then return end

	local W, H = ScrW(), ScrH()
	local T = RealTime()
	local In = math.Clamp( ( T - ( P.VisionT or 0 ) ) / 0.35, 0, 1 )
	local Tile = 256 * ( H / 1080 ) * 0.75
	local U, V = W / Tile, H / Tile
	local Scroll = T * 0.015

	surface.SetMaterial( HEX )
	surface.SetDrawColor( 255, 60, 40, 16 * In )
	surface.DrawTexturedRectUV( 0, 0, W, H, Scroll, Scroll * 0.5, U + Scroll, V + Scroll * 0.5 )

	surface.SetMaterial( VIGNETTE )
	surface.SetDrawColor( 60, 0, 0, 200 * In )
	surface.DrawTexturedRect( 0, 0, W, H * 0.25 )
	surface.DrawTexturedRectUV( 0, H * 0.75, W, H * 0.25, 0, 1, 1, 0 )

	if In < 1 then
		surface.SetDrawColor( 255, 70, 50, 120 * ( 1 - In ) )
		surface.DrawRect( 0, H * In - 2, W, 4 )
	end
end )

