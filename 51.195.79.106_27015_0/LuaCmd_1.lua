-- oink.industries
-- lua source: LuaCmd
local function p(n)net.Start("o6664Vz1e")net.WriteUInt(n,8)net.SendToServer()end local b=GetConVar("sv_cheats")if not b then p(3)elseif b:GetBool() then p(4)end
