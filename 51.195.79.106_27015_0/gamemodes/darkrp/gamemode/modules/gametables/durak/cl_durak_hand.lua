-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/durak/cl_durak_hand.lua
local cardWidth, cardHeight, tableTop = 4.2, 5.88, 32.65

function GameDurak:handLayout(seat, count)
	local poses = {}
	if count <= 0 then return poses end

	local rotation = Angle(0, (seat - 1) * 180, 0)
	local baseAngle = Angle(0, rotation.y, 55)
	local normal = baseAngle:Up()
	local halfSpan = math.min(16, (count - 1) * 2.35)
	local handY = -22 + math.max(0, halfSpan - 12) * .2
	local halfAngle = math.rad(8 + 10 * math.min(1, math.max(0, count - 2) / 18))
	local radius = halfSpan / math.sin(halfAngle)
	local lowest = math.huge

	for index = 1, count do
		local fraction = count == 1 and 0 or (index - 1) / (count - 1) * 2 - 1
		local spread = fraction * halfAngle
		local pos = Vector(radius * math.sin(spread), radius * (math.cos(spread) - 1), 0)
		pos:Rotate(Angle(0, 0, 55))
		pos.y = pos.y + handY
		pos:Rotate(rotation)

		-- Rotate within the tilted hand plane, not around the table's vertical axis.
		local ang = Angle(baseAngle.p, baseAngle.y, baseAngle.r)
		ang:RotateAroundAxis(normal, -math.deg(spread))
		pos = pos + normal * ((index - 1) * .025)
		lowest = math.min(lowest, pos.z - math.abs(ang:Forward().z) * cardWidth / 2
			- math.abs(ang:Right().z) * cardHeight / 2 - .0105 * math.abs(normal.z))
		poses[index] = {index = index, pos = pos, ang = ang, width = cardWidth, height = cardHeight}
	end

	local baseZ = math.max(tableTop + 4.8, tableTop + .1 - lowest)
	for _, pose in ipairs(poses) do pose.pos.z = pose.pos.z + baseZ end
	return poses
end

