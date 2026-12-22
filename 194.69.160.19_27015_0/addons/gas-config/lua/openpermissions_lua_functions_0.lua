-- oink.industries
-- lua source: addons/gas-config/lua/openpermissions_lua_functions.lua
return {
	["example_function"] = function(ply, permission_id)
		if (ply:SteamID() == "STEAM_0:1:40314158" or ply:SteamID64() == "76561198112561190") then
			return true
		elseif (ply:SteamID() == "STEAM_0:1:7099") then
			return false
		else
			return
		end
	end,
}

