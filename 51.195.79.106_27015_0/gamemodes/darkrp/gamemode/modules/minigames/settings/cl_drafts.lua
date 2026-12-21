-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/settings/cl_drafts.lua
local minigames = DarkRP.Minigames
local codec = DarkRP.SceneDocument.Codec
local drafts = {}
minigames.Drafts = drafts
minigames.configurationDrafts = minigames.configurationDrafts or {}

function drafts.CopyLevel(value)
	return codec.Decode(codec.Encode(value))
end

function drafts.SetRules(draft, rules)
	draft.rules = table.Copy(rules)
	draft.rulesGeneration = (draft.rulesGeneration or 0) + 1
	draft.rulesEdited = true
end

function drafts.SupportsPK3(id)
	return id == "deathmatch" or id == "instagib"
end

function drafts.UploadPK3(draft, id, callback)
	local source = draft.source
	local generation, rules, revision = draft.sourceGeneration, draft.rulesGeneration, draft.revision
	if not drafts.SupportsPK3(id) then return callback(nil, "match_pk3_invalid") end
	minigames.PK3.Upload(draft.filename, source.bspPath, function(hash, path)
		if draft.sourceGeneration ~= generation or draft.rulesGeneration ~= rules or draft.revision ~= revision then
			return callback(nil, "match_pk3_changed")
		end
		if not hash and path then return callback(nil, "match_pk3_failed", path) end
		if path ~= source.bspPath or not minigames.PK3.ValidKey(hash, path) then return callback(nil, "match_pk3_invalid") end
		callback({kind = "pk3", hash = hash, bspPath = path})
	end)
end

function drafts.BuildRequest(draft, prepared)
	if type(draft.rules) ~= "table" then return nil, "settings_invalid_data" end
	local source = prepared or draft.source
	if source and source.kind == "pk3" and (not source.hash or not drafts.SupportsPK3(draft.rules.scenarioId)) then return nil, "settings_invalid_data" end
	return {rules = table.Copy(draft.rules), source = source and drafts.CopyLevel(source)}
end

local function setLevel(draft, source, document, diagnostic, filename)
	draft.document = document and drafts.CopyLevel(document)
	draft.source = source.kind == "builtin" and {kind = "builtin", id = source.id}
		or source.kind == "pk3" and {kind = "pk3", hash = source.hash, bspPath = source.bspPath}
		or {kind = "upload", document = draft.document}
	draft.diagnostic = diagnostic
	draft.filename = filename
	draft.bspChoices = nil
end

function drafts.SelectLevel(draft, source, document, diagnostic, filename)
	setLevel(draft, source, document, diagnostic, filename)
	draft.sourceGeneration = (draft.sourceGeneration or 0) + 1
	draft.levelEdited = true
end

function drafts.SourceIdentity(draft)
	local source = draft.source
	if source.kind == "builtin" then return "builtin:" .. source.id end
	if source.kind == "pk3" then return "pk3:" .. (draft.filename or source.hash) .. ":" .. source.bspPath end
	return draft.filename and "file:" .. draft.filename or "upload"
end

function minigames.GetConfigurationDraft(id)
	local draft = minigames.configurationDrafts[id]
	if not draft then
		local scenario = minigames.scenarios[id]
		draft = {source = scenario and scenario.defaultLevelId and {kind = "builtin", id = scenario.defaultLevelId} or nil}
		minigames.configurationDrafts[id] = draft
	end
	return draft
end

function minigames.ObserveConfiguration(draft, result, generation, future, rulesGeneration)
	local configuration = result.configuration
	if not configuration then return end

	if not future and draft.revision and draft.observedInstanceId == result.observedInstanceId
		and (configuration.revision - draft.revision) % 4294967296 >= 2147483648 then return false end

	-- A running round may seed future edits, but its revision cannot authorize Create.
	if not future then
		draft.revision = configuration.revision
		draft.observedInstanceId = result.observedInstanceId
		draft.ready = result.success == true
	end

	draft.catalog = result.catalog or draft.catalog
	if result.success and (result.operation == 1 or result.operation == 2) and rulesGeneration == (draft.rulesGeneration or 0) then
		draft.rulesEdited = false
	end

	if not draft.rulesEdited and (not future or not draft.rules) then draft.rules = table.Copy(configuration.rules) end

	local sameSelection = generation == nil or (draft.sourceGeneration or 0) == generation
	if not future or sameSelection and not draft.levelEdited then
		draft.level = configuration.level and drafts.CopyLevel(configuration.level)
	end
	local applied = sameSelection and result.success and result.operation == 2
	if applied then draft.levelEdited = false end
	if sameSelection and not draft.levelEdited and draft.level then
		local level = draft.level
		local filename
		if level.provenance.kind == "upload" and draft.filename and (applied or draft.document
			and codec.Export(draft.document) == codec.Export(level.document)) then filename = draft.filename end
		setLevel(draft, level.provenance, level.document, nil, filename)
	end
	return true
end

