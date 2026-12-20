-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/player_model/sh_load.lua
PlayerModel = PlayerModel || {Registered={}}

Cloud.IncludeSV("sv_player_model.lua")
Cloud.IncludeCL("cl_player_model.lua")

function PlayerModel.Register(mdl, check)
	PlayerModel.Registered[mdl] = check
end

PlayerModel.Register("models/player/Suits/male_03_shirt_tie.mdl", function(ply)
	return !ply:isCP() && !ply:isTerrorist()
end)

PlayerModel.Register("models/player/Suits/male_01_shirt_tie.mdl", function(ply)
	return !ply:isCP() && !ply:isTerrorist()
end)
