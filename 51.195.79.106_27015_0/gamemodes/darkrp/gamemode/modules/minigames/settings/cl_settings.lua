-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/settings/cl_settings.lua
local minigames = DarkRP.Minigames
local settings = minigames.Settings
settings.configurationRequestId = settings.configurationRequestId or 0
settings.configurationPending = settings.configurationPending or {}
local pending = settings.configurationPending
local nextRecovery = 0

local function finish(request, result)
	if pending[request.requestId] ~= request then return end
	pending[request.requestId] = nil
	if request.callback then request.callback(result) end
end

function minigames.HasUncertainCreate()
	return not not settings.uncertainCreate
end

function minigames.RequestConfiguration(operation, id, instanceId, revision, payload, callback, test)
	if type(operation) ~= "number" or operation % 1 ~= 0 or operation < 0 or operation > 3 or
		type(id) ~= "string" or #id > 64 or id:find("%z") or
		type(instanceId) ~= "number" or instanceId < 0 or instanceId > 4294967295 or instanceId % 1 ~= 0 or
		type(revision) ~= "number" or revision < 0 or revision > 4294967295 or revision % 1 ~= 0 then
		return nil, "settings_invalid_data"
	end

	if operation == 3 and settings.uncertainCreate then return nil, "settings_create_uncertain" end
	local count = 0
	for _, request in pairs(pending) do
		count = count + 1
		if operation == 3 and request.operation == 3 then return nil, "settings_create_pending" end
	end
	if count >= 32 then return nil, "settings_too_many_requests" end

	local bytes
	if operation ~= 0 then
		local ok
		ok, bytes = pcall(sfs.encode, payload)
		if not ok or type(bytes) ~= "string" or type(payload) ~= "table" then return nil, "settings_invalid_data" end
		if #bytes == 0 or #bytes > 32768 then return nil, "settings_too_large" end
	end

	repeat settings.configurationRequestId = (settings.configurationRequestId + 1) % 4294967296 until not pending[settings.configurationRequestId]
	local requestId = settings.configurationRequestId
	local request = {
		requestId = requestId, operation = operation, scenarioId = id, instanceId = instanceId,
		revision = revision, callback = callback, expires = RealTime() + 10,
		observesUncertainCreate = settings.uncertainCreate,
	}
	pending[requestId] = request
	net.Start("DarkRP.Minigames.Settings")
	net.WriteUInt(requestId, 32)
	net.WriteUInt(operation, 2)
	net.WriteString(id)
	net.WriteUInt(instanceId, 32)
	net.WriteUInt(revision, 32)
	if operation == 3 then net.WriteBool(test or false) end
	if bytes then net.WriteUInt(#bytes, 16) net.WriteData(bytes, #bytes) end
	net.SendToServer()
	return requestId
end

hook.Add("Think", "DarkRP.Minigames.ConfigurationTimeout", function()
	for _, request in pairs(pending) do
		if RealTime() >= request.expires then
			if request.operation == 3 then settings.uncertainCreate = request.requestId end
			finish(request, {
				success = false, reason = "settings_timeout", requestId = request.requestId, operation = request.operation,
				scenarioId = request.scenarioId, instanceId = request.instanceId, revision = request.revision, readOnly = false,
			})
		end
	end
end)

ray.netb.Receive("DarkRP.Minigames.Settings", function(readData)
	local result = {
		requestId = net.ReadUInt(32), operation = net.ReadUInt(2), scenarioId = net.ReadString(),
		instanceId = net.ReadUInt(32), revision = net.ReadUInt(32), observedInstanceId = net.ReadUInt(32),
		success = net.ReadBool(), reason = net.ReadString(), readOnly = net.ReadBool(),
	}
	local request = pending[result.requestId]
	local bytes = readData()
	if not request or pending[result.requestId] ~= request or RealTime() >= request.expires or
		request.operation ~= result.operation or request.scenarioId ~= result.scenarioId or request.instanceId ~= result.instanceId then return end
	if type(bytes) ~= "string" or #bytes > 262144 then return end
	local ok, data = pcall(sfs.decode, bytes, 262144)
	if not ok or type(data) ~= "table" then return end
	if data.catalog ~= nil and type(data.catalog) ~= "table" then return end
	if data.configuration then
		local configuration = minigames.ValidateConfiguration(result.scenarioId, data.configuration)
		if not configuration or configuration.revision ~= result.revision then return end
		result.configuration = configuration
	elseif result.success then
		return
	end

	result.catalog = data.catalog
	if request.operation == 3 or request.operation == 0 and request.observesUncertainCreate and
		request.observesUncertainCreate == settings.uncertainCreate and (result.success or result.reason == "settings_context_changed") then
		settings.uncertainCreate = false
	end
	finish(request, result)
end)

local function readIdentity(pl)
	return pl:GetNWString("match_scenario", ""), pl:GetNWInt("match_instance", 0), pl:GetNWInt("match_settings_revision", 0)
end

local function retired(instanceId)
	return instanceId <= (settings.closedInstanceId or 0) or instanceId < (settings.latestInstanceId or 0)
end

function minigames.GetClientIdentity(pl)
	local id, instanceId, revision = readIdentity(pl)
	if instanceId <= 0 then
		if id == "" then return "", 0, 0 end
		return
	end
	if id == "" or retired(instanceId) then return end

	local mirror = settings.mirror
	local matches = mirror and mirror.id == instanceId
	if matches and mirror.scenarioId ~= id then return end
	return id, instanceId, revision, matches
end

function minigames.EnsureClientSettings(id, instanceId, revision)
	if retired(instanceId) then return false end
	local mirror = settings.mirror
	if mirror and mirror.id == instanceId and mirror.scenarioId == id and
		(not revision or revision == 0 or mirror.revision == revision) then return true end
	if RealTime() < nextRecovery then return false end

	nextRecovery = RealTime() + 1
	net.Start("DarkRP.Minigames.SettingsSync")
	net.WriteUInt(instanceId, 32)
	net.WriteUInt(revision or 0, 32)
	net.SendToServer()
	return false
end

function minigames.CloseClientSettings(instanceId, nextInstanceId)
	if not instanceId or instanceId <= 0 then return end
	if nextInstanceId and nextInstanceId > instanceId then
		settings.closedInstanceId = math.max(settings.closedInstanceId or 0, instanceId)
	else
		settings.pausedInstanceId = instanceId
	end
	if settings.mirror and settings.mirror.id == instanceId then settings.mirror = nil end
end

ray.netb.Receive("DarkRP.Minigames.SettingsSync", function(readData)
	local instanceId = net.ReadUInt(32)
	local id = net.ReadString()
	local revision = net.ReadUInt(32)
	local bytes = readData()
	if type(bytes) ~= "string" or #bytes > 32768 or #id > 64 or instanceId == 0 then return end
	if retired(instanceId) then return end

	local pl = LocalPlayer()
	if IsValid(pl) then
		local currentScenario, currentId, currentRevision = readIdentity(pl)
		if settings.pausedInstanceId == instanceId and currentId ~= instanceId then return end
		if currentId > instanceId or currentId == instanceId and
			(currentScenario ~= id or currentRevision > 0 and revision < currentRevision) then return end
	end

	local mirror = settings.mirror
	if mirror and (mirror.id > instanceId or mirror.id == instanceId and
		(mirror.scenarioId ~= id or mirror.revision > revision)) then return end
	local ok, data = pcall(sfs.decode, bytes, 32768)
	if not ok then return end

	local configuration = minigames.ValidateConfiguration(id, data)
	if not configuration or configuration.revision ~= revision then return end
	settings.mirror = {id = instanceId, scenarioId = id, configuration = configuration, revision = revision}
	settings.latestInstanceId = math.max(settings.latestInstanceId or 0, instanceId)
	if settings.pausedInstanceId == instanceId then settings.pausedInstanceId = nil end
end)

