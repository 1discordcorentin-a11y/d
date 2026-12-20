-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/waypoints/cl_waypoint.lua
Cloud.Waypoint = {}

local convar = CreateClientConVar("cg_waypoints", 1, true)
local waypoints = {}

local function AddHook()
	hook.Add("HUDPaint", "Cloud.Waypoint", function()
		local plyPos = LocalPlayer():GetPos()
		for posi, msg in pairs(waypoints) do
			local dist = math.Round(plyPos:DistToSqr(posi) / 10000)
			if dist < 10 then
				Cloud.Waypoint.Remove(msg)
			end
			local point = posi:ToScreen()
			draw.DrawText(msg, "Default", point.x, point.y - 25, color_white, TEXT_ALIGN_CENTER)
			draw.DrawText("Distance: " .. dist .. "m", "Default", point.x, point.y -15, color_white, TEXT_ALIGN_CENTER)
		end
	end)
end

local function NoCurrentWaypoints()
	return table.Count(waypoints) < 1
end

function Cloud.Waypoint.Remove(msg)
	for k, v in pairs(waypoints) do
		if v == msg then
			waypoints[k] = nil
		end
	end
	if NoCurrentWaypoints() then
		hook.Remove("HUDPaint", "Cloud.Waypoint")
	end
end
concommand.Add("clear_waypoints", function()
	table.Empty(waypoints)
	hook.Remove("HUDPaint", "Cloud.Waypoint")
end)

function Cloud.Waypoint.Create(pos, msg, time)
	if NoCurrentWaypoints() then
		AddHook()
	end
	waypoints[pos] = msg
	if time then
		timer.Simple(time, function()
			waypoints[pos] = nil
			if NoCurrentWaypoints() then
				hook.Remove("HUDPaint", "Cloud.Waypoint")
			end
		end)
	end
end

net.Receive("Waypoint.Create", function()
	local multiple = net.ReadBit() == 1
	if !convar:GetBool() then return end
	if multiple then
		local positions = net.ReadTable()
		local msg = net.ReadString()
		for k, pos in ipairs(positions) do
			Cloud.Waypoint.Create(pos, msg, 300)
		end
	else
		Cloud.Waypoint.Create(net.ReadVector(), net.ReadString(), 300)
	end
end)

net.Receive("Waypoint.Remove", function()
	Cloud.Waypoint.Remove(net.ReadString())
end)
