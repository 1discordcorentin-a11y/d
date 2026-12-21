-- oink.industries
-- lua source: lua/autorun/showpos.lua
if CLIENT then
	DRAWPOS = DRAWPOS or {}

	net.Receive("showpos", function()
		DRAWPOS = {}

		while true do
			local class = net.ReadUInt(2)
			if class == 0 then break end

			if class == 1 then -- pos
				table.insert(DRAWPOS, {point = net.ReadVector()})
			elseif class == 2 then -- pos+ang
				local point = net.ReadVector()
				local ang = net.ReadAngle()
				table.insert(DRAWPOS, {point = point})
				table.insert(DRAWPOS, {dir = {point, ang:Forward()}})
			elseif class == 3 then -- box
				table.insert(DRAWPOS, {box = {net.ReadVector(), net.ReadVector()}})
			end
		end
	end)

	local color1 = HSVToColor(150, 1, 1)
	local color2 = HSVToColor(300, 1, 1)
	hook.Add("PostDrawTranslucentRenderables", "showpos", function(a, b)
		if a or b then return end

		for obj in ivalues(DRAWPOS) do
			if obj.dir then
				render.DrawLine(obj.dir[1], obj.dir[1] + obj.dir[2] * 20, color2)
			end
			if obj.box then
				local center = (obj.box[1] + obj.box[2]) / 2
				local min = obj.box[1] - center
				local max = obj.box[2] - center
				render.DrawWireframeBox(center, angle_zero, min, max)
			end
		end
	end)
	hook.Add("HUDPaint", "showpos", function(a, b)
		for obj in ivalues(DRAWPOS) do
			if obj.point then
				local pos = obj.point:ToScreen()
				surface.SetDrawColor(color1)
				local l = 8
				surface.DrawLine(pos.x - l, pos.y, pos.x + l, pos.y)
				surface.DrawLine(pos.x, pos.y - l, pos.x, pos.y + l)
				-- surface.DrawRect(pos.x - l, pos.y - 1, l * 2, 2)
				-- surface.DrawRect(pos.x - 1, pos.y - l, 2, l * 2)
			end
			-- if obj.dir then
			-- 	local pos1 = obj.dir[1]:ToScreen()
			-- 	local pos2 = (obj.dir[1] + obj.dir[2] * 800):ToScreen()
			-- 	local ang = math.atan2(pos2.y - pos1.y, pos2.x - pos1.x)
			-- 	surface.SetDrawColor(color2)
			-- 	local l = 32
			-- 	surface.DrawLine(pos1.x, pos1.y, pos1.x + math.cos(ang) * l, pos1.y + math.sin(ang) * l)
			-- end
		end
	end)

	function showpos(list, tar)
		if not istable(list) then list = {list} end

		DRAWPOS = {}

		for pos in values(list) do
			table.insert(DRAWPOS, {point = pos})
		end
	end

	function showposang(list, tar)
		if not (istable(list) and istable(list[1])) then list = {list} end

		DRAWPOS = {}

		for posang in values(list) do
			table.insert(DRAWPOS, {point = posang[1]})
			table.insert(DRAWPOS, {dir = {posang[1], isvector(posang[2]) and posang[2] or posang[2]:Forward()}})
		end
	end

	function showbox(list, tar)
		if not (istable(list) and istable(list[1])) then list = {list} end

		DRAWPOS = {}

		for box in values(list) do
			table.insert(DRAWPOS, {box = box})
		end
	end
end

if SERVER then
	util.AddNetworkString("showpos")

	function showpos(list, tar)
		if not istable(list) then list = {list} end

		net.Start("showpos")
		for pos in values(list) do
			net.WriteUInt(1, 2)
			net.WriteVector(pos)
		end
		net.WriteUInt(0, 2)
		net.Send(tar or me)
	end

	function showposang(list, tar)
		if not (istable(list) and istable(list[1])) then list = {list} end

		net.Start("showpos")
		for posang in values(list) do
			net.WriteUInt(2, 2)
			net.WriteVector(posang[1])
			net.WriteAngle(isvector(posang[2]) and posang[2]:Angle() or posang[2])
		end
		net.WriteUInt(0, 2)
		net.Send(tar or me)
	end

	function showbox(list, tar)
		if not (istable(list) and istable(list[1])) then list = {list} end

		net.Start("showpos")
		for box in values(list) do
			net.WriteUInt(3, 2)
			net.WriteVector(box[1])
			net.WriteVector(box[2])
		end
		net.WriteUInt(0, 2)
		net.Send(tar or me)
	end
end
