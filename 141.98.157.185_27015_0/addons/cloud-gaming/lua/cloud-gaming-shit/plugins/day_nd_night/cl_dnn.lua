-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/day_nd_night/cl_dnn.lua
local skybox = CreateClientConVar("cg_skybox", 0, true)

cvars.AddChangeCallback("cg_skybox", function(_, _, new)
	RunConsoleCommand("r_3dsky", new)
end, "DayNight.SkyboxSetting")

net.Receive( "daynight_lightmaps", function( len )
	local redownload = net.ReadBool()
	render.RedownloadAllLightmaps(redownload)
end );

hook.Add( "InitPostEntity", "daynightFirstJoinLightmaps", function()
	timer.Simple(1, function()
		render.RedownloadAllLightmaps(true);
	end)
	RunConsoleCommand("r_3dsky", skybox:GetString())
end );

concommand.Add("fix_lighting_1", function()
	render.RedownloadAllLightmaps(true);
end)

concommand.Add("fix_lighting_2", function()
	render.RedownloadAllLightmaps(true, true);
end)

Dev.Command("_shadow", function(ply)
	local ent = LocalPlayer():GetEyeTrace().Entity
	print(ent)
	ent.RenderOverride = function(s)
		render.SuppressEngineLighting(true)
		s:DrawModel()
		render.SuppressEngineLighting(false)
	end
end)
