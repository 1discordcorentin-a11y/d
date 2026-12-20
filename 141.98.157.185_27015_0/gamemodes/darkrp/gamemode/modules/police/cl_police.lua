-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/cl_police.lua
local cvar = CreateClientConVar("cg_chat_wanted", 1)

hook.Add("nw.PlayerWanted", "DarkRP.NotifyWanted", function(ply, is_wanted)
	if IsValid(ply) && is_wanted && cvar:GetBool() then
		DarkRP.NotifyWithName(ply:Nick() .. " is now a wanted fugitive!", "CP")
	end
end)
