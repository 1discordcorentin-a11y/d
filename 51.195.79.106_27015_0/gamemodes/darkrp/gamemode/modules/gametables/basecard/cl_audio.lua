-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/basecard/cl_audio.lua
local flips = {
	"nxrp/cards/flip1.ogg", "nxrp/cards/flip2.ogg", "nxrp/cards/flip3.ogg",
	"nxrp/cards/flip4.ogg", "nxrp/cards/flip5.ogg",
}
local chips = {
	"nxrp/cards/chips1.ogg", "nxrp/cards/chips2.ogg", "nxrp/cards/chips3.ogg",
	"nxrp/cards/chips4.ogg", "nxrp/cards/chips5.ogg", "nxrp/cards/chips6.ogg",
}
local sounds = {
	deal = flips,
	play = flips,
	chips = chips,
	check = {"nxrp/cards/check1.ogg", "nxrp/cards/check2.ogg", "nxrp/cards/check3.ogg"},
	collect = flips,
	take = flips,
	select = flips,
	finish = {"nxrp/cards/gentle_victory.ogg"},
}
local warned = {}

function BaseCardGame:clearCardSounds()
	self.cardSoundGeneration = (self.cardSoundGeneration or 0) + 1
	for _, entry in ipairs(self.cardSoundChannels or {}) do
		if IsValid(entry.channel) then entry.channel:Stop() end
	end
	self.cardSoundChannels = {}
	self.cardSounds = nil
	self.cardSoundLastAt = nil
	self.cardSoundDealAt = nil
	self.cardSoundDealCount = nil
end

function BaseCardGame:queueCardSound(kind, delay)
	if not sounds[kind] or self.removed or not IsValid(self.ent) or self.ent.game ~= self then return end
	delay = delay or 0
	if type(delay) ~= "number" or delay ~= delay or delay < 0 or delay > 4 then return end

	local now = SysTime()
	local queue = self.cardSounds or {}
	if #queue >= 24 then return end
	local playAt = now + delay
	for _, entry in ipairs(queue) do
		if entry.kind == kind and math.abs(entry.playAt - playAt) < .05 then return end
	end

	if kind == "deal" then
		if not self.cardSoundDealAt or now - self.cardSoundDealAt >= 2 then
			self.cardSoundDealAt, self.cardSoundDealCount = now, 0
		end

		if self.cardSoundDealCount >= 12 then return end
		self.cardSoundDealCount = self.cardSoundDealCount + 1
	end

	self.cardSounds = queue
	table.insert(queue, {playAt = playAt, kind = kind})
end

function BaseCardGame:updateCardSounds(now)
	if self.removed or not IsValid(self.ent) or self.ent.game ~= self or self.phase == "waiting" then
		self:clearCardSounds()
		return
	end

	local pos = self.ent:GetPos()
	local nearby = EyePos():DistToSqr(pos) <= 1024 ^ 2
	for index, entry in backipairs(self.cardSoundChannels or {}) do
		if not IsValid(entry.channel) or entry.channel:GetState() == GMOD_CHANNEL_STOPPED then
			table.remove(self.cardSoundChannels, index)
		elseif not nearby then
			entry.channel:Stop()
			table.remove(self.cardSoundChannels, index)
		else
			entry.channel:SetPos(pos)
		end
	end

	local queue = self.cardSounds
	if not queue then return end
	-- Consume old events after a stalled frame rather than replaying a burst.
	for index, entry in backipairs(queue) do
		if now - entry.playAt > .3 then table.remove(queue, index) end
	end

	local nextIndex, nextEntry
	for index, entry in ipairs(queue) do
		if entry.playAt <= now and (not nextEntry or entry.playAt < nextEntry.playAt) then
			nextIndex, nextEntry = index, entry
		end
	end

	if not nextEntry then return end
	if self.cardSoundLastAt and now - self.cardSoundLastAt < .055 then return end
	table.remove(queue, nextIndex)
	self.cardSoundLastAt = now
	if not nearby then return end

	if nextEntry.kind == "finish" or nextEntry.kind == "select" then
		local pl = LocalPlayer()
		if not IsValid(pl) or not IsValid(self.handVehicle) or pl:GetVehicle() ~= self.handVehicle then return end
	end

	local variants = sounds[nextEntry.kind]
	local path = variants[math.random(#variants)]
	local generation, session = self.cardSoundGeneration or 0, self.session
	local localCue = nextEntry.kind == "finish" or nextEntry.kind == "select"
	local vehicle = self.handVehicle
	sound.PlayFile("sound/" .. path, "3d mono noplay", function(channel, _, errorName)
		if not IsValid(channel) then
			if not warned[path] then
				warned[path] = true
				ErrorNoHalt("Card audio: could not load " .. path .. ": " .. tostring(errorName) .. "\n")
			end
			return
		end

		if self.removed or not IsValid(self.ent) or self.ent.game ~= self or self.session ~= session
			or (self.cardSoundGeneration or 0) ~= generation or self.phase == "waiting"
			or SysTime() - nextEntry.playAt > .3
			or EyePos():DistToSqr(self.ent:GetPos()) > 1024 ^ 2
			or localCue and (self.handVehicle ~= vehicle or not IsValid(vehicle)
				or not IsValid(LocalPlayer()) or LocalPlayer():GetVehicle() ~= vehicle) then
			channel:Stop()
			return
		end

		self.cardSoundChannels = self.cardSoundChannels or {}
		if #self.cardSoundChannels >= 16 then channel:Stop() return end

		channel:SetPos(self.ent:GetPos())
		channel:Set3DFadeDistance(96, 1024)
		channel:SetVolume(nextEntry.kind == "finish" and .2 or .3)
		channel:Play()
		table.insert(self.cardSoundChannels, {channel = channel})
	end)
end

