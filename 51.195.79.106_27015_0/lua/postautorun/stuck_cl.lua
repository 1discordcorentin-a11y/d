-- oink.industries
-- lua source: lua/postautorun/stuck_cl.lua
chat.AddTemplate("unstuck.wait", function(time)
	return Translate("misc.unstuck_wait1"), ray.colors.orange, time, ray.colors.white, Translate("misc.unstuck_wait2")
end)

chat.AddTemplate("unstuck.moved", function(ply)
	return ply, color_white, Translate("misc.was_unstuck")
end)

chat.AddTemplate("unstuck.vehicle", function(ply)
	return Translate("misc.cant_unstuck_vehicle")
end)

