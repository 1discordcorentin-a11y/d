-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/basecard/cl_motion.lua
function BaseCardGame:cardLocalTransform(pose, now)
	local motion = pose.motion
	if not motion then return pose.pos, pose.ang, pose.card end
	local progress = math.Clamp(((now or SysTime()) - motion.start) / motion.duration, 0, 1)
	local fraction = progress * progress * (3 - 2 * progress)
	local pos = LerpVector(fraction, motion.pos, pose.pos)
	pos.z = pos.z + math.sin(progress * math.pi) * motion.arc
	local ang = LerpAngle(fraction, motion.ang, pose.ang)
	local card = pose.card
	if motion.card ~= pose.card then
		if motion.ang:Up():Dot(pose.ang:Up()) >= 0 then
			ang:RotateAroundAxis(ang:Forward(), math.sin(progress * math.pi) * 90)
		end
		if progress < .5 then card = motion.card end
	end

	return pos, ang, card
end

function BaseCardGame:updateCardMotion(now)
	for _, pose in ipairs(self.poses) do
		if pose.motion and now >= pose.motion.start + pose.motion.duration then pose.motion = nil end
		local lift = pose.hand and (pose.card == self.selectedCard and 1 or self.hover == pose and .4 or 0) or 0
		pose.lift = Lerp(math.min(1, FrameTime() * 16), pose.lift or 0, lift)
	end

	for index, pose in backipairs(self.cardGhosts or {}) do
		if now >= pose.expires then table.remove(self.cardGhosts, index) end
	end
end

