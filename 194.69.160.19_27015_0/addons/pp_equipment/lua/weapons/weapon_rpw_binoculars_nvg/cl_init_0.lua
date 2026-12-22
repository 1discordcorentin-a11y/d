-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpw_binoculars_nvg/cl_init.lua
include( "shared.lua" )

language.Add("weapon_rpw_binoculars_nvg", "NV Binoculars")

surface.CreateFont( "rangefindernvg", {
	font = "Arial",
	extended = false,
	size = 32,
	weight = 600,
	blursize = 1,
	scanlines = 2,
	antialias = false,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

SWEP.PrintName 				= "Jumelles NVG"
SWEP.Slot 					= 0
SWEP.SlotPos 				= 1
SWEP.DrawAmmo 				= false
SWEP.DrawCrosshair 			= false
SWEP.ViewModelFlip 			= false

SWEP.WepSelectIcon 			= surface.GetTextureID("vgui/swepicons/weapon_rpw_binoculars_nvg")
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon 		= false

SWEP.ViewModelFOV			= 65

hook.Remove("Think", "PP_RPW_NVGBinocularsLight")
hook.Remove("RenderScreenspaceEffects", "PP_RPW_NVGBinocularsEffects")

function SWEP:DrawHUD()
	if self:IsRPWOpticsVisible(LocalPlayer()) then
		local w = ScrW()
		local h = ScrH()
		local nvon = self:GetNWBool( "nvon", true )


		local tr = self.Owner:GetEyeTrace()
		local range = (math.ceil(10*(tr.StartPos:Distance(tr.HitPos)*0.024))/10)
		local zoom = math.ceil((90/self.Owner:GetFOV())*10)/10
		local hud = PP and PP.UI and PP.UI.HUD
		if hud and hud.EquipmentHint and hud.WeaponTargetReadout then
			local distance = tr.HitSky and "Hors portée" or string.format("%.1f m", range)
			local mode = nvon and "Vision nocturne active" or "Vision nocturne coupée"
			hud.WeaponTargetReadout("Distance", distance)
			local detail = string.format("Zoom · %.1f×\n%s", zoom, mode)
			hud.EquipmentHint("jumelles_nvg", detail, nil, "nvg", self.PrintName, nvon and "success" or "secondary")
			return
		end

		if tr.HitSky then
			range = "-"
		else
			range = range.."m"
		end

		surface.SetTextColor( 255, 255, 255, 255 )

		surface.SetFont( "rangefindernvg" )
		surface.SetTextPos( (w*0.165), (h/2) + 16 )
		surface.DrawText( "RANGE: "..range )


		surface.SetTextPos( (w*0.165), (h/2) + 42 )
		surface.DrawText( "ZOOM: "..zoom.."x" )

		local text = "NV OFF"
		if (nvon) then
			text = "PASSIVE NV"
		end

		surface.SetTextPos( (w*7/10), (h*2)/3 )
		surface.DrawText( text )
	end
end


