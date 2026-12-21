-- oink.industries
-- lua source: lua/autorun/sh_mobenix.lua
if game.GetMap()=="gm_mobenix_v3_final"then


































































 do
 hook.Add("InitPostEntity","MobenixPatcher",function()
RunConsoleCommand("r_flushlod")
end)
end
end
