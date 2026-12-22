-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/config/es2_meta.lua
local presentation = PPGM.Library.Presentation
escore2.addon = presentation:Addon("escore2")
escore2.addon:SetName("escoreboard2")
escore2.addon:SetBranch("release")
escore2.addon:SetVersion("1.1.8")
escore2.addon:SetDescription("Tableau des scores moderne et personnalisable pour Garry's Mod")
escore2.addon:SetColor(Color(255,0,200))
escore2.addon:SetSortOrder(-3)

if CLIENT then
	escore2.addon:SetThumbnail(escore2:GetMaterial("escore2_logo.png"))
end

