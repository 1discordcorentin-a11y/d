-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/sh_util.lua
function Cloud.FindPlayer(info, begin)
	if not info or info == "" then return nil end
	local pls = player.GetAll()

	for k = 1, #pls do
		local v = pls[k]
		if !IsValid(v) then continue end
		if tonumber(info) == v:UserID() then
			return v
		end

		if info == v:SteamID() then
			return v
		end

		if info == v:SteamID64() then
			return v
		end
	
		local findname = string.find(string.lower(v:SteamName()), string.lower(tostring(info)), 1, true) 
		if (begin and findname and findname == 1) or (!begin and findname) then
			return v
		end

		findname = string.find(string.lower(v:Name()), string.lower(tostring(info)), 1, true)
		if (begin and findname and findname == 1) or (!begin and findname) then
			return v
		end
	end
	return nil
end

function Cloud.FindPlayers(info, begin, pls)
	if not info or info == "" then return nil end
	pls = (istable(pls) and pls) or player.GetAll()
	local found = {}

	for k = 1, #pls do
		local v = pls[k]
		if !IsValid(v) then continue end
		if tonumber(info) == v:UserID() then
			table.insert(found, v)
		end

		if info == v:SteamID() then
			table.insert(found, v)
		end

		if info == v:SteamID64() then
			table.insert(found, v)
		end
	
		local findname = string.find(string.lower(v:SteamName()), string.lower(tostring(info)), 1, true) 
		if (begin and findname and findname == 1) or (!begin and findname) then
			table.insert(found, v)
			return found
		end

		findname = string.find(string.lower(v:Name()), string.lower(tostring(info)), 1, true)
		if (begin and findname and findname == 1) or (!begin and findname) then
			table.insert(found, v)
			return found
		end
	end
	return found
end

function Cloud.GetCPs()
	local pls = player.GetAll()
	local cps = {}
	for k = 1, #pls do
		local v = pls[k]
		if !IsValid(v) then continue end
		if v:isCP() then
			if SERVER && Cloud.Events.PlayerExists(v) then continue end
			table.insert(cps, v)
		end
	end
	return cps
end

function Cloud.NameAndSteamID(ply)
	return ply:Nick() .. " (" .. ply:SteamID64() .. ")"
end

function table.Filter(tab, callback)
	local i, e, c = 0, #tab, 1

	if (e == 0) then
		goto abort
	end

	::startfilter::
	i = i + 1
	if callback(tab[i]) then
		tab[c] = tab[i]
		c = c + 1
	end

	if (i < e) then
		goto startfilter
	end

	i = c - 1
	::startprune::
	i = i + 1
	tab[i] = nil

	if (i < e) then
		goto startprune
	end

	::abort::

	return tab
end

local Vector 				= Vector
local ents_FindInSphere 	= ents.FindInSphere
local util_PointContents 	= util.PointContents

local badpoints = {
	[CONTENTS_SOLID] 		= true,
	[CONTENTS_MOVEABLE] 	= true,
	[CONTENTS_LADDER]		= true,
	[CONTENTS_PLAYERCLIP] 	= true,
	[CONTENTS_MONSTERCLIP] 	= true,
}

local function isempty(pos, area)
	if badpoints[util_PointContents(pos)] then
		return false
	end
	local entities = ents_FindInSphere(pos, area)
	for i = 1, #entities do
		if (entities[i]:GetClass() == 'prop_physics') or (entities[i]:IsPlayer() and entities[i]:Alive()) then
			return false
		end
	end
	return true
end

function util.FindEmptyPos(pos, area, steps) -- credit https://github.com/SuperiorServers/dash
	pos = Vector(pos.x, pos.y, pos.z)
	area = area or 35

	if isempty(pos, area) then
		return pos
	end

	for i = 1, (steps or 6) do
		local step = (i * 50)
		if isempty(Vector(pos.x + step, pos.y, pos.z), area) then
			pos.x = pos.x + step
			return pos
		elseif isempty(Vector(pos.x, pos.y + step, pos.z), area) then
			pos.y = pos.y + step
			return pos
		elseif isempty(Vector(pos.x, pos.y, pos.z + step), area) then
			pos.z = pos.z + step
			return pos
		end
	end
	
	return pos
end

if CLIENT then
	function Cloud.CreateFrame(w, h, title)
		local frame = vgui.Create("dank_ui.frame")
		frame:SetSize(w, h)
		frame:Center()
		frame:SetTitle(title)
		return frame
	end
end

