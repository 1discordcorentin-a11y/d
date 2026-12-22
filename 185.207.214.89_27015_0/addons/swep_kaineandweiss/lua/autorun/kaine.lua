-- oink.industries
-- lua source: addons/swep_kaineandweiss/lua/autorun/kaine.lua
local function AddValidHands( name, model )

	player_manager.AddValidHands( name, model, 0, "0000000" )

end

list.Set( "PlayerOptionsModel", "Kaine", "models/player/Kaine.mdl" )
player_manager.AddValidModel( "Kaine", "models/player/Kaine.mdl" )
AddValidHands( "Kaine", "models/player/kaine_hands.mdl" )
