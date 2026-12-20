-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/fishing/cl_area.lua
local red = Color(255, 0, 0, 30) 
local ang = Angle(0,0,0)
local zone_id
local function AddHook()
	hook.Add("PostDrawTranslucentRenderables", "Fishing.Zone", function( bDepth, bSkybox )
		if bSkybox then return end
		if !zone_id then
			hook.Remove("PostDrawTranslucentRenderables", "Fishing.Zone")
			return
		end
		local zone = Fishing.Zones[zone_id].zone
		local pos1 = Vector(zone.x1, zone.y1, zone.z1)
		if LocalPlayer():GetPos():DistToSqr(pos1) > 15000000 then return end
		local size = Vector(zone.x2 - zone.x1, zone.y2 - zone.y1, 20)
		local center = pos1 + size / 2
		render.SetColorMaterial()
		render.DrawBox(center, ang, -size/2 , size/2, red)
	end )
end

local blue = Color(40, 176, 255)
net.Receive("Fishing.Zone", function()
	zone_id = net.ReadUInt(4)
	local time = 2000
	if net.ReadBit() == 1 then
		time = net.ReadUInt(11)
	end
	AddHook()
	timer.Simple(time, function()
		hook.Remove("PostDrawTranslucentRenderables", "Fishing.Zone")
		zone_id = nil
	end)
	chat.AddText(blue, "Fishing | ", color_white, "New fishing zone active!")
end)
