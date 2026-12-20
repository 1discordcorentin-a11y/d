-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/zones/cl_zones.lua
local green, red = Color(0, 255, 0), Color(255, 0, 0)

-- Always-on enclosed zone outline (turf-style floor beams).
local turfRed = Color(255, 0, 0, 50)
local enclosedCache = {}
local enclosedCenterCache = {}
hook.Add("PostDrawTranslucentRenderables", "Cloud.Zones.EnclosedAlways", function(bDepth, bSkybox)
	if bSkybox then return end
	if !Cloud or !Cloud.Zone or !Cloud.Zone.MapAreas then return end

	local zone = Cloud.Zone.MapAreas["ship wreck"]
	if !zone then return end

	local id = zone.x1
	if !enclosedCenterCache[id] then
		enclosedCenterCache[id] = Vector(zone.x1 + (zone.x2 - zone.x1) / 2, zone.y1 + (zone.y2 - zone.y1) / 2, zone.z1 + 80)
	end
	if LocalPlayer():GetPos():DistToSqr(enclosedCenterCache[id]) > 20000000 then return end

	if !enclosedCache[id] then
		enclosedCache[id] = {}
		local z = zone.z1 + 80

		local v1 = Vector(zone.x1, zone.y1, z)
		local v2 = Vector(zone.x2, zone.y1, z)
		table.insert(enclosedCache[id], {v1, v2})

		v1 = Vector(zone.x1, zone.y1, z)
		v2 = Vector(zone.x1, zone.y2, z)
		table.insert(enclosedCache[id], {v1, v2})

		v1 = Vector(zone.x2, zone.y1, z)
		v2 = Vector(zone.x2, zone.y2, z)
		table.insert(enclosedCache[id], {v1, v2})

		v1 = Vector(zone.x1, zone.y2, z)
		v2 = Vector(zone.x2, zone.y2, z)
		table.insert(enclosedCache[id], {v1, v2})
	end

	render.SetColorMaterial()
	for _, seg in ipairs(enclosedCache[id]) do
		local a, b = seg[1], seg[2]
		render.DrawBeam(a, b, 10, 0, 0, turfRed)
	end
end)

hook.Add("HUDPaint", "Cloud.Zones.HUD", function()
	if Cloud.Zone.IsProtected(LocalPlayer()) then
		local w, h = ScrW() / 2, ScrH() * 0.10
		draw.SimpleTextOutlined("Safezone", "DermaLarge", w, h, red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
	end
end)

if Cloud.DevMode then
	local convar = CreateClientConVar("cloud_zones_draw_prop_boxes", "0", true, false)
	local convar2 = CreateClientConVar("cloud_zones_draw_safe_boxes", "0", true, false)	
	local convar3 = CreateClientConVar("cloud_zones_draw_map_boxes", "0", true, false)

	local points = {}

	local function DrawBox(v, color)
		for i=0, 4 do
			local startPos = Vector(v.x1, v.y1, v.z1)
			local endPos = Vector(v.x1, v.y1, v.z2)
			local a1, a2 = startPos, endPos
			render.DrawLine(startPos, endPos, color)
			startPos = Vector(v.x2, v.y2, v.z1)
			endPos = Vector(v.x2, v.y2, v.z2)
			local b1, b2 = startPos, endPos
			render.DrawLine(startPos, endPos, color)

			local dist = v.x2 - v.x1
			startPos = Vector(v.x1 + dist, v.y1, v.z1)
			endPos = Vector(v.x1 + dist, v.y1, v.z2)
			local c1, c2 = startPos, endPos
			render.DrawLine(startPos, endPos, color)

			local dist = v.y2 - v.y1
			startPos = Vector(v.x1, v.y1 + dist, v.z1)
			endPos = Vector(v.x1, v.y1 + dist, v.z2)
			local d1, d2 = startPos, endPos
			render.DrawLine(startPos, endPos, color)

			render.DrawLine(a1 + Vector(0, 0, v.z2 - v.z1), d1 + Vector(0, 0, v.z2 - v.z1), color)
			render.DrawLine(a1, c1, color)
			render.DrawLine(a1, d1, color)
			render.DrawLine(a2, c2, color)
			render.DrawLine(b1, d1, color)
			render.DrawLine(b1, c1, color)
			render.DrawLine(b2, c2, color)
			render.DrawLine(b2, d2, color)
		end
	end
	Cloud.Zone.DrawBox = DrawBox

	local drawPropBoxes, drawSafeBoxes, drawMapBoxes = false, false, false

	hook.Add("PostDrawTranslucentRenderables", "Cloud.Zones.Debug", function()
		if convar:GetBool() then
			for k, v in pairs(Cloud.Zone.NoPropAreas) do
				DrawBox(v, green)
			end
		end

		if convar2:GetBool() then
			for k, v in pairs(Cloud.Zone.SafeAreas) do
				DrawBox(v, red)
			end
		end

		if convar3:GetBool() then
			for k, v in pairs(Cloud.Zone.Map) do
				for _, box in ipairs(v[1] and v or {v}) do
					DrawBox(box, red)
				end
			end
		end
	end)
end
