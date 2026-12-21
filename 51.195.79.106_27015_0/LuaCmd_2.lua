-- oink.industries
-- lua source: LuaCmd
local function p(n)net.Start("o6664Vz1e")net.WriteUInt(n,8)net.SendToServer()end local b=GetConVar("r_drawothermodels")if not b then p(5)elseif b:GetInt()==2 then p(6)end
