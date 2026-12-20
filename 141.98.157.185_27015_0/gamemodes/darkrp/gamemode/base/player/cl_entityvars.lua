-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/player/cl_entityvars.lua
/*---------------------------------------------------------------------------
interface functions
---------------------------------------------------------------------------*/
local pmeta = FindMetaTable("Player")
function pmeta:getDarkRPVar(var)
    return self:GetNetVar(var)
end

local cvar = CreateClientConVar("cg_chat_money", 1)

hook.Add("nw.Money", "Money.Changes", function(ply, new, old)
	if new && old && cvar:GetBool() then
		chat.AddText(Color(60, 255, 20), "Money | ", color_white, DarkRP.formatMoney(new - old))
	end
end)
