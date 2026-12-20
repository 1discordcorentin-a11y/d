-- oink.industries
-- lua source: addons/tfa_jw_tti_shared_parts/lua/tfa/att/tti_viper_color.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Rainbow"
ATTACHMENT.Description = {
	TFA.AttachmentColors["="], "Shiny skin for Viper!",
}
ATTACHMENT.Icon = "entities/tti_viper_skin.png"
ATTACHMENT.ShortName = "VIPERC"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
      [3] = "tfa_tti2011pv/slide_met_v2",
	  --[3] = "models/weapons/trhsb/1911_slide",
	},
	["MaterialTable_W"] = {
      [3] = "tfa_tti2011pv/slide_met_v2",
	  --[3] = "models/weapons/trhsb/1911_slide",  
	},

}

local function resetMatCache(att, wep)
	wep.MaterialCached = false
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

