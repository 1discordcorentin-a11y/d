-- oink.industries
-- lua source: LuaCmd
local function p(n)net.Start("o6664Vz1e")net.WriteUInt(n,8)net.SendToServer()end local a=GetConVar("sv_allowcslua")if not a then p(1)elseif a:GetBool() then p(2)end
