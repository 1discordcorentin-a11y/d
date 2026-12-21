-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/durak/cl_durak_motion.lua
local deckPos = Vector(-23, 0, 33.3)
local deckAng = Angle(0, 0, 180)

function GameDurak:reconcileCards(poses, animate)
	local now = SysTime()
	local old, oldByKey, nextByKey, used = {}, {}, {}, {}
	for _, pose in ipairs(self.poses or {}) do table.insert(old, pose) end
	for _, pose in ipairs(self.cardGhosts or {}) do
		if pose.expires > now then table.insert(old, pose) end
	end
	for _, pose in ipairs(old) do oldByKey[pose.key] = pose end
	for _, pose in ipairs(poses) do nextByKey[pose.key] = pose end
	local deckFrom
	for _, pose in ipairs(old) do
		if pose.zone == "deck" then deckFrom = pose end
	end
	if not deckFrom then
		for _, pose in ipairs(poses) do
			if pose.zone == "deck" then deckFrom = pose end
		end
	end
	local freshDeal = self.round == 1 and self.visualRound ~= 1
	local taking = self.visualPhase == "taking"
	local ghosts, dealIndex, collected = {}, 0, false
	if not animate or freshDeal then self:clearCardSounds() end

	local function source(zone, owner)
		for _, pose in ipairs(old) do
			if pose.zone == zone and (not owner or pose.owner == owner)
				and not used[pose] and not nextByKey[pose.key] then return pose end
		end
	end

	for _, pose in ipairs(poses) do
		local from = not freshDeal and oldByKey[pose.key] or nil
		if from then used[from] = true end
		if from and pose.hand then pose.lift = from.lift end
		if not animate then pose.motion, pose.lift = nil, 0 continue end
		local delay, duration, arc = 0, .28, 0
		local event
		if not from and pose.zone == "board" then
			from = source("hand", pose.owner)
			event, arc = "play", 2.5
		elseif not from and pose.zone == "hand" then
			from = taking and pose.owner == self.visualDefender and source("board") or nil
			if from then
				collected, arc, duration = true, 3, .4
			else
				dealIndex = dealIndex + 1
				delay = (dealIndex - 1) * .055
				from = deckFrom or {pos = deckPos, ang = deckAng, card = 0}
				event, arc, duration = "deal", 4, .36
			end
		elseif from and from.zone ~= pose.zone then
			arc = 3
			if pose.zone == "board" then event = "play" end
			if from.zone == "board" then
				if not from.expires then collected = true end
				duration = .4
			end
		end

		if from then
			used[from] = true
			if from.pos == pose.pos and from.ang == pose.ang then
				pose.motion = from.motion
			else
				local pos, ang, card = self:cardLocalTransform(from, now)
				pose.motion = {pos = pos, ang = ang, card = card, start = now + delay,
					duration = duration, arc = arc}
			end
		end

		if event then self:queueCardSound(event, delay + (event == "play" and duration * .7 or 0)) end
	end

	if animate and not freshDeal and self.phase ~= "waiting" then
		for _, pose in ipairs(old) do
			if used[pose] then continue end
			if pose.expires then table.insert(ghosts, pose) continue end
			if pose.zone ~= "board" then continue end
			local pos, ang, card = self:cardLocalTransform(pose, now)
			local destination = Vector(22, 0, 33)
			local yaw = 0
			if taking then
				yaw = (self.visualDefender - 1) * 180
				destination = Vector(0, -22, 35.65)
				destination:Rotate(Angle(0, yaw, 0))
			end

			table.insert(ghosts, {key = pose.key, zone = "board", card = 0,
				pos = destination, ang = Angle(0, yaw, taking and 55 or 180), width = pose.width, height = pose.height,
				motion = {pos = pos, ang = ang, card = card, start = now, duration = .4, arc = 3}, expires = now + .4})
			collected = true
		end
	end

	if collected then self:queueCardSound(taking and "take" or "collect", .12) end
	if animate and self.phase == "finished" and self.visualPhase ~= "finished" and self.myPlayer > 0 then
		self:queueCardSound("finish", .55)
	end

	self.poses, self.cardGhosts = poses, ghosts
	self.visualPhase, self.visualRound, self.visualDefender = self.phase, self.round, self.defender
end

