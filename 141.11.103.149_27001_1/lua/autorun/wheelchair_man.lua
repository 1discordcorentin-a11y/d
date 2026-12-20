-- oink.industries
-- lua source: lua/autorun/wheelchair_man.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
	
end

AddPlayerModel( "wheelchair man", "models/player/group02/wheelchair_man.mdl" )

