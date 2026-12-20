-- oink.industries
-- lua source: addons/tfa_jw_tti_shared_parts/lua/tfa/att/tti_si_c79.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "TTI EOTech"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "A EOTech Variable Optic can fast focus Eyepiece allows quick and easy reticle focusing.", TFA.AttachmentColors["="], "3.4x zoom", TFA.AttachmentColors["-"], "20% higher zoom time",  TFA.AttachmentColors["-"], "5% slower aimed walking" }
ATTACHMENT.Icon = "entities/tti_si_c79.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "TTIEOT"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_ttieot"] = {
			["active"] = true,
			["ins2_sightanim_idle"] = "elcan_idle",
			["ins2_sightanim_iron"] = "elcan_zoom",
		}
	},
	["WElements"] = {
		["scope_ttieot"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function( wep, val ) return 3.4 end
	},
	["IronSightsPos"] = function( wep, val ) return wep.IronSightsPos_TTIEOT or val end,
	["IronSightsAng"] = function( wep, val ) return wep.IronSightsAng_TTIEOT or val end,
	["Secondary"] = {
		["IronFOV"] = function( wep, val ) return wep.Secondary.IronFOV_TTIEOT or val end
	},
	["INS2_SightVElement"] = "scope_ttieot",
	["INS2_SightSuffix"] = "C79"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
