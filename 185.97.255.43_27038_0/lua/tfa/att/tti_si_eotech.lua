-- oink.industries
-- lua source: lua/tfa/att/tti_si_eotech.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "45D Red Dot"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "A Red Dot Sight at a 45 degree angle alongside primary magnified optic.", TFA.AttachmentColors["="], "5% higher zoom", TFA.AttachmentColors["-"], "5% higher zoom time" }
ATTACHMENT.Icon = "entities/tti_si_eotech.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "45RD"
--ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["rail_sights"] = {
			["active"] = true
		},
		["sight_45rd"] = {
			["active"] = true,
			["ins2_sightanim_idle"] = "idle",
			["ins2_sightanim_iron"] = "zoom",
		},
		["sights_folded"] = {
			["active"] = false
		},
		["scope_ttieot"] = {
			["active"] = false,
			["ins2_sightanim_idle"] = "elcan_idle",
			["ins2_sightanim_iron"] = "elcan_zoom",
		},
		--["sight_eotech_lens"] = {
		--	["active"] = true
		--}
	},
	["WElements"] = {
		["rail_sights"] = {
			["active"] = true
		},
		["sight_45rd"] = {
			["active"] = true
		},
		["sights_folded"] = {
			["active"] = false
		},
		["scope_ttieot"] = {
			["active"] = false
		},
		--["sight_eotech_lens"] = {
		--	["active"] = true
		--}
	},
	["IronSightsPos"] = function( wep, val ) return wep.IronSightsPos_45RD or val end,
	["IronSightsAng"] = function( wep, val ) return wep.IronSightsAng_45RD or val end,
	["Secondary"] = {
		["IronFOV"] = function( wep, val ) return wep.Secondary.IronFOV_45RD or val * 0.95 end
	},
	["IronSightTime"] = function( wep, val ) return val * 1.05 end,
	["INS2_SightVElement"] = "sight_45rd",
	["INS2_SightSuffix"] = "C79"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

