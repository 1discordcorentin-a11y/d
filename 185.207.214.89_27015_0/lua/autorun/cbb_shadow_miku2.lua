-- oink.industries
-- lua source: lua/autorun/cbb_shadow_miku2.lua
--Add Playermodel
player_manager.AddValidModel( "Tda Hatsune Miku Shadow (v2)", "models/captainbigbutt/vocaloid/shadow_miku_append.mdl" )
player_manager.AddValidHands( "Tda Hatsune Miku Shadow (v2)", "models/captainbigbutt/vocaloid/c_arms/shadow_miku_append.mdl", 0, "00000000" )


-- Send this to clients automatically so server hosts don't have to
if SERVER then
--	resource.AddWorkshop("312489252")
end
