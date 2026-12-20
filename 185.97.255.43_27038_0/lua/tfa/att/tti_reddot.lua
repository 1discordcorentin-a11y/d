-- oink.industries
-- lua source: lua/tfa/att/tti_reddot.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

local function GetBindName(bind, fallback)
	if input and input.LookupBinding then
		local keyname = input.LookupBinding(bind, true)

		if keyname then
			return keyname:upper()
		end
	end

	return fallback
end

ATTACHMENT.Name = "Reddot"
ATTACHMENT.Description = {
	TFA.AttachmentColors["="], "5% higher zoom",
	TFA.AttachmentColors["-"], "5% higher zoom time",
	"",
	--Color(0, 191, 255), string.format("Hold %s and press %s while aiming to switch reticle", GetBindName("+use", "USE key"), GetBindName("+reload", "Reload key")),
}
ATTACHMENT.Icon = "entities/reddot.png"
ATTACHMENT.ShortName = "TTIRDS"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["rail_sights"] = {
			["active"] = true
		},
		["reddot"] = {
			["active"] = true,
		},
		["sights_folded"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["rail_sights"] = {
			["active"] = true
		},
		["reddot"] = {
			["active"] = true
		},
		["sights_folded"] = {
			["active"] = false
		}
	},
	["IronSightsPos"] = function( wep, val )
		return wep.IronSightsPos_reddot or val
	end,
	["IronSightsAng"] = function( wep, val )
		return wep.IronSightsAng_reddot or val
	end,
	["Secondary"] = {
		["IronFOV"] = function( wep, val )
			return wep.Secondary.IronFOV_reddot or val * 0.95
		end
	},
	["IronSightTime"] = function( wep, val )
		return val * 1.05
	end,
	["INS2_SightVElement"] = "reddot",
	["SwitchableReticles"] = {
		"models/weapons/reddot.mdl",
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

