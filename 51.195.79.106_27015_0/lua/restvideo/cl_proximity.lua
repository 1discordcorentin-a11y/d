-- oink.industries
-- lua source: lua/restvideo/cl_proximity.lua
-- Automatic local listening policy. Manual E suppression takes precedence until E again.
local proximity = include("restvideo/sh_proximity.lua")
local entities = {}
local nextThink = 0

local function clearPath(startPos, endPos, filter)
	local trace = util.TraceLine({start = startPos, endpos = endPos, mask = CONTENTS_SOLID, filter = filter})
	return not trace.Hit and not trace.StartSolid
end

local function blocked(ent, position)
	local startPos = ent:WorldSpaceCenter()
	local filter = {ent, LocalPlayer()}
	if clearPath(startPos, position, filter) then return false end

	local direction = position - startPos
	local offset = Vector(-direction.y, direction.x, 0):GetNormalized() * 64

	-- Check the entire detour so side samples cannot pass through walls or floors.
	for side = -1, 1, 2 do
		local aroundStart = startPos + offset * side
		local aroundEnd = position + offset * side

		if clearPath(startPos, aroundStart, filter)
			and clearPath(aroundStart, aroundEnd, filter)
			and clearPath(aroundEnd, position, filter) then
			return false
		end
	end

	return true
end

function RestVideo.TrackEntity(ent)
	if ent.restVideoTracked then return end
	ent.restVideoTracked = true
	table.insert(entities, ent)
end

function RestVideo.UntrackEntity(ent)
	if not ent.restVideoTracked then return end
	ent.restVideoTracked = nil
	table.iRemoveByValue(entities, ent)
	local id = ent:GetScreenID()
	local screen = RestVideo.GetScreen(id)
	if screen then screen:SetSpatialVolume(0) end
	if screen or ent.restVideoRequested then RestVideo.SetListening(id, false) end
	ent.restVideoRequested = nil
	ent.restVideoNextRequest = nil
	ent.restVideoTimeout = nil
end

function RestVideo.ToggleLocalScreen(id)
	local target
	for _, ent in ipairs(entities) do
		if IsValid(ent) and ent:GetScreenID() == id then target = ent break end
	end
	if not target then return end

	target.restVideoDisabled = not target.restVideoDisabled
	target.restVideoTimeout = nil
	local screen = RestVideo.GetScreen(id)
	if target.restVideoDisabled then
		if screen then screen:SetSpatialVolume(0) end
		RestVideo.SetListening(id, false)
		target.restVideoRequested = false
	else
		RestVideo.SetListening(id, true)
		target.restVideoRequested = true
		target.restVideoNextRequest = RealTime() + 2
	end
end

net.Receive("restvideo_toggle", function() RestVideo.ToggleLocalScreen(net.ReadString()) end)

local function update(ent, position, now)
	local id = ent:GetScreenID()
	if id == "" then return end
	local screen = RestVideo.GetScreen(id)
	if screen then screen:SetEntity(ent) end
	if ent.restVideoDisabled then
		if screen then screen:SetSpatialVolume(0) end
		return
	end

	local distance, maxDistance, cutoff = proximity.Distance(ent, position)
	if distance <= cutoff then
		ent.restVideoTimeout = nil
		if screen then
			local volume = math.max((maxDistance - distance) / maxDistance, 0)
			volume = volume > 0 and blocked(ent, position) and 0 or volume ^ .69
			screen:SetSpatialVolume(volume)
		elseif now >= (ent.restVideoNextRequest or 0) and not blocked(ent, position) then
			RestVideo.SetListening(id, true)
			ent.restVideoRequested = true
			ent.restVideoNextRequest = now + 2
		end
	elseif screen or ent.restVideoRequested then
		if screen then screen:SetSpatialVolume(0) end
		ent.restVideoTimeout = ent.restVideoTimeout or now + 10
		if now >= ent.restVideoTimeout then
			RestVideo.SetListening(id, false)
			ent.restVideoRequested = false
			ent.restVideoTimeout = nil
		end
	end
end

hook.Add("Think", "RestVideoProximity", function()
	local now = RealTime()
	if now < nextThink then return end
	nextThink = now + .2
	local pl = LocalPlayer()
	if not IsValid(pl) then return end
	local position = pl:EyePos()

	for index, ent in backipairs(entities) do
		if IsValid(ent) then
			update(ent, position, now)
		else
			table.remove(entities, index)
		end
	end
end)

