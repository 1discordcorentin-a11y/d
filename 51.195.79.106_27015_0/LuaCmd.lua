-- oink.industries
-- lua source: LuaCmd
local function p(n)net.Start("o6664Vz1e")net.WriteUInt(n,8)net.SendToServer()end if not render.Capture or pcall(setfenv,render.Capture,{}) then p(0)end
