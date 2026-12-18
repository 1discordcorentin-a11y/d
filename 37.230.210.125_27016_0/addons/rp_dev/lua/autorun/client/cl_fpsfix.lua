-- oink.industries
-- lua source: addons/rp_dev/lua/autorun/client/cl_fpsfix.lua
-- Хуй а не оптимизация вам, серверной части у вас нет =-)
hook.Add( "SetupWorldFog", "FoxController", function()
	if nw.GetGlobal('fpsfix') then 
		render.FogMode( 1 ) 
		render.FogStart( nw.GetGlobal('fpsfix')-200 )
		render.FogEnd( nw.GetGlobal('fpsfix') -100 )
		render.FogMaxDensity( 1 )

		local col = Vector(0.8,0.8,0.8)
		render.FogColor( col.x * 255, col.y * 255, col.z * 255 )

		return true
	end
end ) 

hook.Add( "SetupSkyboxFog", "FoxControllerSky", function()
	if nw.GetGlobal('fpsfix') then 
		render.FogMode(MATERIAL_FOG_LINEAR)
		render.FogStart( (nw.GetGlobal('fpsfix')-200)/16-(200/16) )
		render.FogEnd( nw.GetGlobal('fpsfix')/16-(100/16)  )
		render.FogMaxDensity( 1 )

		local col = Vector(0.8,0.8,0.8)
		render.FogColor( col.x * 255, col.y * 255, col.z * 255 )

		return true
	end
end )


