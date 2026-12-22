-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/config/meta.lua
local presentation = PPGM.Library.Presentation
echat.addon = presentation:Addon("echat")
echat.addon:SetName("echat")
echat.addon:SetBranch("release")
echat.addon:SetVersion("1.51.0")
echat.addon:SetDescription("Interface de discussion pour Garry's Mod")
echat.addon:SetColor(Color(198,53,255))
echat.addon:SetSortOrder(-1)

if CLIENT then
	echat.addon:SetThumbnail(echat:GetMaterial("echat_icon.png"))
end

