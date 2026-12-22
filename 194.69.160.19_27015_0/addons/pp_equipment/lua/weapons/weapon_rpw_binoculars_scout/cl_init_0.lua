-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpw_binoculars_scout/cl_init.lua
include( "shared.lua" )

language.Add("weapon_rpw_binoculars_scout", "Scout Binoculars")

surface.CreateFont( "rangefinderscout", {
	font = "Arial",
	extended = false,
	size = 32,
	weight = 600,
	blursize = 2,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

SWEP.PrintName 				= "Jumelles de Reconnaissance"
SWEP.Slot 					= 0
SWEP.SlotPos 				= 1
SWEP.DrawAmmo 				= false
SWEP.DrawCrosshair 			= false
SWEP.ViewModelFlip 			= false

SWEP.WepSelectIcon 			= surface.GetTextureID("vgui/swepicons/weapon_rpw_binoculars_scout")
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon 		= false

SWEP.ViewModelFOV			= 65

function SWEP:DrawHUD()
	if self:IsRPWOpticsVisible(LocalPlayer()) then

		local w = ScrW()
		local h = ScrH()



		local man = "Aucune"

		local target = LocalPlayer():GetEyeTraceNoCursor().Entity
		if IsValid(target) and target:GetClass() ~= "player" then
			man = Localize(target:GetClass(), "Objet")
		end

		local hud = PP and PP.UI and PP.UI.HUD
		if hud and hud.WeaponTargetReadout then
			hud.WeaponTargetReadout("Cible", man)
			return
		end

		draw.Text({
			text = "Cible : "..man,
			font = "rangefinderscout",
			pos = {w/2, h/2},
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_TOP,
			color = Color(0,0,0,255)
		})

	end
end


