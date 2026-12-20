-- oink.industries
-- lua source: addons/tfa_at_jw_tti_tr_1_ultralight/lua/tfa/att/tti_suppressor_t1.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "TTI Suppressor"
ATTACHMENT.Description = { 
	TFA.AttachmentColors["="], "a muzzle device that suppresses acoustic intensity; a.k.a. a suppressor for this reason.", 
	TFA.AttachmentColors["+"], "Less firing noise.",
	TFA.AttachmentColors["-"], "+0.496 kg to weapon weight.",	
	TFA.AttachmentColors["+"], "10% less vertical recoil.",
	TFA.AttachmentColors["+"], "10% less spread.",
}
ATTACHMENT.Icon = "entities/ins2_att_br_supp.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "TTISUPP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["suppressor_monster556"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["suppressor_monster556"] = {
			["active"] = true
		}
	},
	--["ViewModelBoneMods"] = {
	--	["A_Muzzle_Supp"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 4.5), angle = Angle(0, 0, 0) },
	--},
	["MuzzleAttachmentMod"] = function(wep,stat) return wep.MuzzleAttachmentSilenced or stat end,
	["Weight"] = function(wep,stat) return stat + (0.496 * 10), true end,
	--["Ergonomics"] = function(wep,stat) return stat - 16, true end,
	["Primary"] = {
		["KickUp"] = function(wep,stat) return stat * 0.9 end,
		["KickDown"] = function(wep,stat) return stat * 0.9 end,
		["Spread"] = function(wep,stat) return stat * 0.9 end,
		["IronAccuracy"] = function(wep,stat) return stat * 0.9 end,
		["Sound"] = function(wep,stat) return wep.Primary.SilencedSound or stat end
	},
	--["MuzzleFlashEnabled"] = false,
	["MuzzleFlashEffect"] = "tfa_muzzleflash_silenced",
	["MuzzleAttachmentMod"] = function(wep,stat) return wep.MuzzleAttachmentSilenced or stat end,
	["Silenced"] = true,
}
	
function ATTACHMENT:Attach(wep)
	wep.Silenced = true
	wep:SetSilenced(wep.Silenced)
end

function ATTACHMENT:Detach(wep)
	wep.Silenced = false
	wep:SetSilenced(wep.Silenced)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

