-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/core/sh_match.lua
local minigames = DarkRP.Minigames
local resources = assert(minigames.Resources, "Load match resources before Match")

if minigames.active then minigames.active:Finish("reload") end

minigames.nextId = minigames.nextId or 0
local Match = minigames.Match or class()
minigames.Match = Match
minigames.Scenario = minigames.Scenario or class()

-- Scenario behavior runs on the match, but cannot replace the manager's lifecycle API.
Match.meta.__index = function(match, key)
	local method = Match.methods[key]
	if method ~= nil then return method end
	local scenario = rawget(match, "scenario")
	if scenario then return scenario.methods[key] end
end

local function reportError(reason)
	local trace = debug.traceback(tostring(reason), 2)
	ErrorNoHalt("[Minigames] " .. trace .. "\n")
	return trace
end

function minigames._Call(callback, ...)
	if not callback then return true end

	return xpcall(callback, reportError, ...)
end

-- Both realms own local resources and IDs. Server participants/admission/gameplay are authoritative.
-- Client Prepare/Start run presentation only; players is not replicated and serverInstanceId identifies the mirrored round.
-- Gates (CanJoin, CanStart, OnPrepare, OnBeforeStart, OnStart) reject with false, reason.
-- CanStart is a side-effect-free eligibility check: refusal leaves registration and resources intact.
-- OnPlayerJoined is notification-only (false is ignored); reject admission in CanJoin.
-- OnFinish/OnPlayerLeft are best-effort cleanup: returns are ignored, errors do not stop other cleanup.
-- Constructors initialize fields only; world changes belong in OnPrepare.
function Match:constructor(scenario, scenarioId, serverInstanceId)
	minigames.nextId = minigames.nextId + 1
	self.id = minigames.nextId
	self.scenario, self.scenarioId = scenario, scenarioId
	if CLIENT then self.serverInstanceId = serverInstanceId end
	self.state = "created"
	self.players = {}
	resources.Initialize(self)
	if scenario then scenario.methods.constructor(self) end
end

Match._ResourceId = resources.NextId
Match.TrackEntity = resources.TrackEntity
Match.Timer = resources.Timer
Match.Hook = resources.Hook

function Match:IsActive()
	return minigames.active == self and self.state ~= "finishing" and self.state ~= "finished"
end

function Match:_Call(callback, ...)
	local success, result, reason = minigames._Call(callback, self, ...)
	if not success then self:Finish("error") end

	return success, result, reason
end

function Match:Start(requester)
	if not self:IsActive() or self.state ~= "registration" or self.starting then return false, "not_registering" end
	local placements = SERVER and self.levelRuntime and self.levelRuntime.duplicates
	if placements and #placements > 0 and (not IsValid(requester) or not requester:IsPlayer() or requester:IsBot()) then
		return false, "duplicate_requester_required"
	end

	self.starting = true
	if SERVER then
		local checked, ready, reason = self:_Call(minigames.ServerRoster.FilterStart, requester)
		if not checked or not self:IsActive() then self.starting = nil return false, "start_failed" end
		if ready == false then self.starting = nil return false, reason end
	end

	local prepareTerritory = SERVER and self.arena and minigames.AcquireTerritory
	local checked, eligible, eligibilityReason = self:_Call(self.CanStart, prepareTerritory ~= nil and prepareTerritory ~= false)
	if not checked or not self:IsActive() then self.starting = nil return false, "start_failed" end
	if eligible == false then self.starting = nil return false, eligibilityReason or "start_denied" end
	local pk3 = minigames.PK3
	if pk3 and pk3.Source(self) then
		if SERVER then
			local called, ready, reason = self:_Call(pk3.SyncRoster)
			if not called or not self:IsActive() then self.starting = nil return false, "start_failed" end
			if not ready then self.starting = nil return false, reason or "pk3_preparing" end
		end

		local called, spawned, reason = self:_Call(pk3.StartLevel)
		if not called or not self:IsActive() then self.starting = nil return false, "start_failed" end
		if not spawned then
			self.starting = nil
			self:Finish("start_failed", reason)
			return false, reason or "start_failed"
		end
	end

	-- OnBeforeStart may spawn bots. Finish pasting the level before creating any actors.
	if prepareTerritory then
		local called, acquired, reason = self:_Call(prepareTerritory)
		if not called or not self:IsActive() then self.starting = nil return false, "start_failed" end
		if not acquired then
			self.starting = nil
			self:Finish(reason or "start_failed")
			return false, reason or "start_failed"
		end
	end

	if placements and #placements > 0 then
		local called, spawned, reason = self:_Call(minigames.Duplicates and minigames.Duplicates.Spawn, placements, requester)
		if not called or not self:IsActive() then self.starting = nil return false, "start_failed" end

		if not spawned then
			self.starting = nil
			self:Finish("start_failed", reason)
			return false, reason or "start_failed"
		end
	end

	local prepared, allowed, prepareReason = self:_Call(self.OnBeforeStart)
	self.starting = nil
	if not prepared or not self:IsActive() then return false, "start_failed" end

	if allowed == false then
		self:Finish("start_failed", prepareReason)
		return false, prepareReason or "start_failed"
	end

	self.state = "running"
	local success, result, reason = self:_Call(self.OnStart)
	if not success or not self:IsActive() then return false, "start_failed" end

	if result == false then
		self:Finish("start_failed", reason)
		return false, reason or "start_failed"
	end

	if SERVER and minigames.PublishSettings and not minigames.PublishSettings(self) then
		self:Finish("settings_sync_failed")
		return false, "settings_sync_failed"
	end

	if SERVER then minigames.ServerRoster.Publish(self) end

	return true
end

function Match:AddPlayer(pl, skipBusStop)
	if not self:IsActive() or self.state ~= "registration" then return false, "not_registering" end
	if not IsValid(pl) or not pl:IsPlayer() then return false, "invalid_player" end
	if table.iHasValue(self.players, pl) then return false, "already_joined" end

	if SERVER then
		local allowed, reason = minigames.ServerRoster.CheckAdmission(pl, skipBusStop)
		if not allowed then return false, reason end
	end

	local success, allowed, reason = self:_Call(self.CanJoin, pl, false, SERVER)
	if not success or not self:IsActive() then return false, "join_failed" end
	if allowed == false then return false, reason or "join_denied" end
	if self.state ~= "registration" then return false, "not_registering" end
	if table.iHasValue(self.players, pl) then return false, "already_joined" end

	table.insert(self.players, pl)
	self:_Call(self.OnPlayerJoined, pl)

	if not self:IsActive() or not table.iHasValue(self.players, pl) then return false, "join_failed" end
	if SERVER and minigames.PK3 and minigames.PK3.Source(self) then
		local called, requested, reason = self:_Call(minigames.PK3.SyncPlayer, pl)
		if not called or not self:IsActive() then return false, "join_failed" end
		if not requested then
			self:RemovePlayer(pl, "join_failed")
			return false, reason or "join_failed"
		end
	end

	return true
end

function Match:RemovePlayer(pl, reason)
	if not table.iRemoveByValue(self.players, pl) then return false end

	if SERVER then minigames.ServerRoster.PlayerRemoved(self, pl, reason) end
	self:_Call(self.OnPlayerLeft, pl, reason or "left")
	return true
end

function Match:Finish(reason, detailReason, affectedPlayer)
	if not self:IsActive() then return false end

	local previousState = self.state
	self.state = "finishing"
	self.finishReason = reason or "finished"
	if SERVER then minigames._Call(minigames.ServerRoster.ReportFinish, self, previousState, detailReason, affectedPlayer) end

	if CLIENT and self.releaseModelLighting then
		minigames._Call(self.releaseModelLighting)
		self.releaseModelLighting = nil
	end

	resources.RemoveCallbacks(self)
	minigames._Call(self.OnFinish, self, self.finishReason)

	local players = self.players
	self.players = {}

	for index, pl in backipairs(players) do
		table.remove(players, index)
		if SERVER then minigames.ServerRoster.ClearIdentity(pl) end
		minigames._Call(self.OnPlayerLeft, self, pl, self.finishReason)
	end

	resources.RemoveEntities(self)
	if SERVER and self.territory then minigames._Call(minigames.ReleaseTerritory, self) end
	self.state = "finished"
	minigames.active = nil
	if minigames.ReleaseConfiguration then minigames._Call(minigames.ReleaseConfiguration, self) end
	if minigames.ConfigurationContextChanged then minigames.ConfigurationContextChanged() end

	return true
end

