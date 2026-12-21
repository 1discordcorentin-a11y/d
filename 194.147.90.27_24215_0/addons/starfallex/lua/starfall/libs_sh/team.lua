-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/team.lua





SF.RegisterLibrary("team")


return function(instance)


local team_library=instance.Libraries.team
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap



function team_library.getAllTeams()
return instance.Sanitize(team.GetAllTeams())
end




function team_library.getColor(ind)
return cwrap(team.GetColor(ind))
end




function team_library.getPlayers(ind)
return instance.Sanitize(team.GetPlayers(ind))
end





team_library.bestAutoJoinTeam=team.BestAutoJoinTeam






team_library.getName=team.GetName






team_library.getScore=team.GetScore






team_library.getJoinable=team.Joinable






team_library.getNumPlayers=team.NumPlayers






team_library.getNumDeaths=team.TotalDeaths






team_library.getNumFrags=team.TotalFrags






team_library.exists=team.Valid

end
