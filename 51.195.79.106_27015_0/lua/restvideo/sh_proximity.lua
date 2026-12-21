-- oink.industries
-- lua source: lua/restvideo/sh_proximity.lua
-- Shared distance policy; the client additionally tests visibility and delays departure.
local proximity = {}

function proximity.Distance(ent, position)
	local model = ent.GetModel and ent:GetModel()
	if model ~= ent.restVideoVolumeModel then
		ent.restVideoVolumeModel = model
		ent.restVideoVolumeOffset = nil
	end

	if not ent.restVideoVolumeOffset then
		local size = ent:OBBMaxs() - ent:OBBMins()
		local dimensions = {size[1], size[2], size[3]}
		table.sort(dimensions)
		ent.restVideoVolumeOffset = (dimensions[2] ^ 2 + dimensions[3] ^ 2) ^ .85 * .02
	end

	local offset = ent.restVideoVolumeOffset
	local distance = math.max(position:Distance(ent:WorldSpaceCenter()) - 50 - offset, 0)
	return distance, 350 + offset, 750 + offset
end

function proximity.InRange(ent, position)
	local distance, _, cutoff = proximity.Distance(ent, position)
	return distance <= cutoff
end

return proximity

