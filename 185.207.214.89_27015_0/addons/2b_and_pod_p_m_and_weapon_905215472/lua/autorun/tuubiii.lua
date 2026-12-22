-- oink.industries
-- lua source: addons/2b_and_pod_p_m_and_weapon_905215472/lua/autorun/tuubiii.lua
local function AddValidHands( name, model )

	player_manager.AddValidHands( name, model, 0, "0000000" )

end

list.Set( "PlayerOptionsModel", "No. 2 Type-B", "models/player/Tuubiii.mdl" )
player_manager.AddValidModel( "No. 2 Type-B", "models/player/Tuubiii.mdl" )
AddValidHands( "No. 2 Type-B", "models/player/tuubiii_hands.mdl" )
