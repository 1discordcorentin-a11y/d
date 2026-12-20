-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/logging/cl_init.lua
/*---------------------------------------------------------------------------
Log a message to console
---------------------------------------------------------------------------*/
local function AdminLog(l, ply)
    local colour = color_white
    local text = DarkRP.deLocalise(net.ReadString() .. "\n")

    MsgC(Color(255, 0, 0), "[" .. GAMEMODE.Name .. "] ", colour, text)

    hook.Call("DarkRPLogPrinted", nil, text, colour)
end
net.Receive("DRPLogMsg", AdminLog)
