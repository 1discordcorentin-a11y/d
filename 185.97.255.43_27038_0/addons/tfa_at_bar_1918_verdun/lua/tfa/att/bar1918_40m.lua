-- oink.industries
-- lua source: addons/tfa_at_bar_1918_verdun/lua/tfa/att/bar1918_40m.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "40-Round Detachable Anti-Aircraft Discontinued Magazine"
ATTACHMENT.Description = {
                TFA.AttachmentColors["="], "s",
	TFA.AttachmentColors["+"], "Increases magazine capacity to 40 rounds." 
}
ATTACHMENT.Icon = "entities/bar1918_anticraft_40m.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "MAG+"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["mag"] = {
			["active"] = false,
		},
		["mag_ext"] = {
			["active"] = true,
		}
	},
	["WElements"] = {
		["mag"] = {
			["active"] = false,
		},
		["mag_ext"] = {
			["active"] = true,
		}
	},
	["Primary"] = {
		["ClipSize"] = function(wep, val)
			return wep.Primary.ClipSize_ExtRifle or 40
		end,
	},
}

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

