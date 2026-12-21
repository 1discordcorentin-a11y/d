-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/cl_editor.lua
local minigames = DarkRP.Minigames
local levels = minigames.Levels
local codec = DarkRP.SceneDocument.Codec
local editor = DarkRP.MinigamesEditor
local editing = editor.Editing
local storage = editor.Storage
local PANEL = {}

local function safeName(name)
	return type(name) == "string" and #name >= 1 and #name <= 120 and name:match("^[a-zA-Z0-9_-]+$") ~= nil
end

local function newLevel(scenarioId)
	return {entities = {[1] = {name = "Level", parent = 0, components = {
		eventLevel = {version = 1, scenarioId = scenarioId, map = game.GetMap(), name = "New Level"},
	}}}}
end

function PANEL:AddLevelMenuActions()
	local menu, option = self.editorMenus.File:AddSubMenu("New...")
	menu:SetDeleteSelf(false)
	self.actionButtons.new = option
	for id, scenario in SortedPairs(minigames.scenarios) do
		if scenario.levelProfile and levels.GetLevelScenarioId(id) == id then
			menu:AddOption(id, function() self:ShowNewLevelDialog(id) end)
		end
	end
	nxui.StyleMenu(menu)

	for _, action in ipairs({
		{"File", "copy", "Copy"}, {"File", "reset", "Restore Initial Draft"},
		{"File", "close", "Close"},
		{"View", "resume", "Resume View"},
	}) do
		self:AddMenuAction(self.editorMenus[action[1]], action[2], action[3])
	end
	for index, action in ipairs({"new", "openSaved", "save", "saveAs", "export", "copy", "reset", "close"}) do
		self.actionButtons[action]:SetZPos(index)
	end
end

function PANEL:Init()
	self.viewport:SetMouseInputEnabled(false)
	self:AddLevelMenuActions()
	self.diagnostics = self.viewport:Add("NxLabel")
	self.diagnostics:Dock(BOTTOM)
	self.diagnostics:DockMargin(yscale(10), 0, yscale(10), yscale(8))
	self.diagnostics:SetTall(yscale(48))
	self.diagnostics:SetExpensiveShadow(yscale(1), color_black)
	self.diagnostics:SetWrap(true)
	self.diagnostics:SetAutoStretchVertical(true)
	self.diagnostics:SetMouseInputEnabled(false)
	self.diagnostics:SetText("")
end

function PANEL:SetLevel(scenarioId, definition, options)
	scenarioId = levels.GetLevelScenarioId(scenarioId)
	options = options or {}
	if options.codeLayer ~= nil then return false, "Level files do not allow a code layer" end
	local scenario = minigames.scenarios[scenarioId]
	if not safeName(scenarioId) or not scenario or not scenario.levelProfile then return false, "Scenario does not support scene levels" end
	local sceneName, path = storage.SceneTarget(scenarioId, options)
	if not sceneName then return false, path end
	definition = definition or newLevel(scenarioId)
	local normalized, reason = levels.ValidateDocument(scenarioId, definition, {draft = true, map = game.GetMap()})
	if not normalized then return false, reason end
	self.scenarioId = scenarioId
	vgui.GetControlTable("SceneViewEditor").SetScene(self, sceneName, normalized, {
		directory = "event_levels", dataOnlyExport = true, maxPolygonVertices = 64,
	})
	self.path = options.filename and path or nil
	self.initialPath, self.initialSceneName = self.path, sceneName
	self:RestoreSavedCamera(options.editorCamera)
	self:RefreshDiagnostics()
	return true
end

function PANEL:GetLevelDocument()
	return self.draft and codec.Decode(codec.Encode(self.draft))
end

function PANEL:RefreshDiagnostics()
	if not self.draft or not IsValid(self.diagnostics) then return end
	local valid, reason = self:ValidateDocument(self.draft)
	local text = "Structure invalid: " .. tostring(reason)
	if valid then
		local ready, reason = levels.ValidateDocument(self.scenarioId, self.draft, {map = game.GetMap()})
		text = ready and "Structure valid | Level complete" or ("Draft can be saved | Incomplete: " .. tostring(reason):match("^[^\r\n]*"))
	end
	self.diagnostics:SetText(text)
	self.diagnosticsDirty = nil
	self.nextDiagnostics = RealTime() + .25
end

function PANEL:Think()
	local eligible, reason = editor.CanUseEditor(LocalPlayer())
	if not eligible then
		if self:IsEditorVisible() then self:SuspendView(reason) end
		return
	end
	if not self.cameraSuspended then editor.EditorView.Tick(self) end
	if self.cameraSuspended then
		if self.diagnosticsDirty and RealTime() >= (self.nextDiagnostics or 0) then self:RefreshDiagnostics() end
		return
	end
	if self:HasHierarchicalFocus() then
		vgui.GetControlTable("SceneEditor").Think(self)
	else
		if self.flying then self:StopFlying() end
		if self.panning then self:StopPanning() end
		if self.numberDrag then self:FinishNumberDrag() end
		if self.gizmoDrag then self:FinishGizmo(true) end
	end
	if self.diagnosticsDirty and RealTime() >= (self.nextDiagnostics or 0) then self:RefreshDiagnostics() end
end

local function getPolygonCaps(entity)
	local scene = entity.scene
	for role, component in pairs(scene.definition.entities[entity.id].components) do
		local descriptor = editing.GetKind(scene.context.levelScenarioId, role)
		if descriptor and descriptor.getPolygonCaps then return descriptor.getPolygonCaps(component) end
	end
end

function PANEL:CreatePreview(draft, editing, onCreate)
	if not editor.EditorView.IsConfirmed(self) or self.cameraSuspended or not self:IsEditorVisible()
		or not editor.CanUseEditor(LocalPlayer()) or not editor.IsEditorPosition(self.camera and self.camera.origin) then return end
	editing.minigameLevelEditor = true
	editing.levelScenarioId = self.scenarioId
	editing.getPolygonCaps = getPolygonCaps
	return vgui.GetControlTable("SceneViewEditor").CreatePreview(self, draft, editing, onCreate)
end

function PANEL:Deactivate()
	if IsValid(self.duplicateDialog) then self.duplicateDialog:Remove() end
	self.duplicateDialog = nil
	local hadSession = editor.EditorView.Stop(self)
	if hadSession or vgui.GetControlTable("SceneEditor").IsEditorActive(self) then self.cameraSuspended = true end
	vgui.GetControlTable("SceneEditor").Deactivate(self)
	if IsValid(self.viewport) then self.viewport:SetMouseInputEnabled(false) end
	if self.preview then self.preview:Remove() end
	self.preview = nil
end

function PANEL:Activate()
	if self.cameraSuspended then return false end
	if not self.draft or not self:IsEditorVisible() or self.removing then return false end
	if not IsValid(self.viewport) or not self.viewport:IsVisible() then return false end
	local eligible, reason = editor.CanUseEditor(LocalPlayer())
	if not eligible then self:SuspendView(reason) return false end
	if not editor.IsEditorPosition(self.camera and self.camera.origin) then self:SuspendView("invalid_camera_position") return false end
	if not editor.EditorView.IsConfirmed(self) then
		local _, started = editor.EditorView.Begin(self)
		if started then self:SetStatus("Waiting for server PVS confirmation") end
		return false
	end
	if not self.preview and not self:Rebuild() then return false end
	self.viewport:SetMouseInputEnabled(true)
	return vgui.GetControlTable("SceneEditor").Activate(self, true)
end

function PANEL:IsEditorActive()
	if self.cameraSuspended or not editor.EditorView.IsConfirmed(self) then return false end
	local eligible, reason = editor.CanUseEditor(LocalPlayer())
	if not eligible then self:SuspendView(reason) return false end
	if not editor.IsEditorPosition(self.camera and self.camera.origin) then self:SuspendView("invalid_camera_position") return false end
	return vgui.GetControlTable("SceneEditor").IsEditorActive(self)
end

function PANEL:SuspendView(reason)
	local notify = not self.cameraSuspended
	self.cameraSuspended = true
	self:Deactivate()
	local explanation = reason == "pvs_confirmation_timeout" and "Server PVS confirmation timed out"
		or reason == "pvs_lease_expired" and "Server PVS confirmation expired"
		or reason == "stale_request" and "Server rejected an outdated editor request"
		or reason == "rate_limited" and "Editor opened too frequently; wait before retrying"
		or "Editor camera suspended"
	local message = explanation .. " (" .. tostring(reason) .. "); reopen or use Resume View"
	self:SetStatus(message)
	if notify then chat.AddText(Color(255, 100, 100), "[Scene Editor] " .. message) end
	if reason ~= "editor_inactive" and reason ~= "camera_ownership_changed" and reason ~= "rate_limited" then self:SetVisible(false) end
end

function PANEL:OnRemove()
	vgui.GetControlTable("SceneEditor").OnRemove(self)
	if editor.levelEditor ~= self then return end
	editor.levelEditor = nil
	if not self.draft then return end
	editor.retainedDraft = {
		scenarioId = self.scenarioId, document = self.draft, source = self.source,
		sceneName = self.sceneName, path = self.path, initialPath = self.initialPath, initialSceneName = self.initialSceneName,
		history = self.history, redoHistory = self.redoHistory, historyViews = self.historyViews,
		camera = self.camera, view = self:CaptureHistoryView(),
	}
end

function PANEL:ResumeView()
	local eligible, reason = editor.CanUseEditor(LocalPlayer())
	if not eligible then self:SuspendView(reason) return false, reason end
	if not self:IsEditorVisible() or not IsValid(self.viewport) or not self.viewport:IsVisible() then return false end
	self:MoveToFront()
	self:RequestFocus()
	self.cameraSuspended = nil
	return self:Activate()
end

function PANEL:ValidateDocument(draft)
	local normalized, reason = levels.ValidateDocument(self.scenarioId, draft, {draft = true, map = game.GetMap()})
	return normalized ~= nil, normalized and nil or reason
end

function PANEL:GetCreationKinds()
	return editing.GetCreationKinds(self.scenarioId, self.draft)
end

function PANEL:GetCreationLabel(kind)
	local descriptor = editing.GetKind(self.scenarioId, kind)
	return descriptor and descriptor.title or tostring(kind)
end

function PANEL:GetAvailableComponents() return {} end
function PANEL:ShowAddComponentMenu() end
function PANEL:AttachComponent() return false end
function PANEL:CanRemoveComponent() return false, "Delete the complete level object instead" end
function PANEL:DetachComponent() return false end

function PANEL:CommitSceneCandidate(candidate, selectionId)
	-- The generic rectangle constructor must acquire its consumer role before validation.
	if self.creatingArena then
		local data = candidate.entities[selectionId]
		if data and data.components.polygonVolume then data.components[self.creatingArena] = {} end
	end
	local accepted = vgui.GetControlTable("SceneViewEditor").CommitSceneCandidate(self, candidate, selectionId)
	if accepted then self.diagnosticsDirty = true end
	return accepted
end

function PANEL:AddComponent(kind, duplicateRef, parentId)
	if not table.iHasValue(self:GetCreationKinds(), kind) then return false end
	local descriptor = editing.GetKind(self.scenarioId, kind)
	if kind == "duplicate" and not duplicateRef then
		return editor.DuplicateLibrary.Select(self, function(ref) self:AddComponent(kind, ref, parentId) end)
	end
	if descriptor.polygon then
		if not editing.NextId(self.draft, 5) then self:SetStatus("Entity ID budget exceeded") return false end
		self.creatingArena = kind
		local ok, accepted, id = pcall(self.CreatePolygonVolume, self, parentId)
		self.creatingArena = nil
		if not ok then self:SetStatus(tostring(accepted)) return false end
		return accepted, id
	end
	local transform = {pos = self.camera.origin + self.camera.angles:Forward() * 100, ang = Angle(0, self.camera.angles.y, 0)}
	if parentId and parentId ~= 0 then transform = {pos = Vector(), ang = Angle()} end
	local candidate, id = editing.CreateCandidate(self.scenarioId, self.draft, kind, transform, duplicateRef)
	if not candidate then self:SetStatus(tostring(id)) return false end
	candidate.entities[id].parent = parentId or 0
	if not self:CommitSceneCandidate(candidate, id) then return false end
	return true, id
end

function PANEL:GetGatePointOwner(pointId)
	return editing.PointOwner(self.scenarioId, self.draft, pointId)
end

function PANEL:ReorderRole(id, newOrder)
	local candidate = editing.ReorderCandidate(self.scenarioId, self.draft, id, newOrder)
	if not candidate then return false end
	if candidate == self.draft then return true end
	return self:CommitSceneCandidate(candidate, id)
end

function PANEL:GetInspectorFields(target)
	local data, id, name, component = self:FindSceneTarget(target)
	if target == self.draft or target == self.draft.entities then return {}, {} end
	if name == "duplicate" and target == component then return {}, {} end
	if name == "eventLevel" then
		if target ~= component then return {}, {} end
		return {name = component.name}, {name = {label = "Level Name"}}
	end
	local descriptor = editing.GetKind(self.scenarioId, name)
	if descriptor and descriptor.fields then
		if target ~= component then return {}, {} end
		local fields = {order = component.order}
		for key, default in pairs(descriptor.fields) do fields[key] = component[key] or default end
		return fields, {
			order = {label = "Order", number = {min = 1, max = 64, interval = 1}},
		}
	end
	local fields, descriptors = vgui.GetControlTable("SceneViewEditor").GetInspectorFields(self, target)
	if name == "transform" then
		fields.attachment = nil
		if target == component and data.components.duplicate then
			fields.originalPosition, fields.originalAngles = nil, component.originalAngles == true
			descriptors.originalAngles = {label = "Use original angles"}
			fields.destructible, fields.stability = nil, nil
		end
	end
	if target == data and (data.components.eventLevel or self:GetGatePointOwner(id) or self:GetPolygonVertexOwner(id)) then fields.parent = nil end
	if descriptor and descriptor.ordered then descriptors.order = {label = "Order", number = {min = 1, max = 64, interval = 1}} end
	if target == component and descriptor and descriptor.inspector then
		for key, options in pairs(descriptor.inspector) do
			descriptors[key] = options
			if fields[key] == nil then fields[key] = options.default end
		end
	end
	return fields, descriptors
end

function PANEL:AddInspectorFields(parent, target)
	local data, entityId, name, component = self:FindSceneTarget(target)
	if name ~= "duplicate" or target ~= component then
		vgui.GetControlTable("SceneViewEditor").AddInspectorFields(self, parent, target)
		if name ~= "transform" or target ~= component or not data.components.duplicate then return end
		local field = parent:Add("NxCheckBoxLabel")
		field:Dock(TOP)
		field:DockMargin(SmallMargin, 0, SmallMargin, 0)
		field:SetText("Use original position")
		field:SetValue(target.originalPosition == true)
		field.OnChange = function(_, checked)
			if not self:Commit(target, "originalPosition", checked) then field:SetValue(target.originalPosition == true) end
		end
		field.Think = function()
			local entry = self.preview and self.preview.duplicateLibrary and self.preview.duplicateLibrary[data.components.duplicate.path]
			local enabled = target.originalPosition == true or (entry and entry.startPos ~= nil) or false
			if field.enabledOriginal == enabled then return end
			field.enabledOriginal = enabled
			field.Button:SetEnabled(enabled)
			field.Label:SetEnabled(enabled)
			field:SetText(enabled and "Use original position" or "Use original position (no source position available)")
		end
		field:Think()
		return
	end

	local button = parent:Add("NxButton")
	button:Dock(TOP)
	button:DockMargin(SmallMargin, 2, SmallMargin, 2)
	button:SetTall(yscale(32))
	button:SetText("Library: " .. component.path:match("[^/]+$"))
	button:SetTooltip(component.path)
	button.DoClick = function()
		editor.DuplicateLibrary.Select(self, function(ref)
			if not IsValid(button) then return end
			local candidate = table.Copy(self.draft)
			editing.SetDuplicateFile(candidate.entities[entityId], ref)
			if ref.path == component.path and ref.sha1 == component.sha1 and candidate.entities[entityId].name == data.name then return end
			self:CommitSceneCandidate(candidate, entityId)
		end)
	end

	local transform = data.components.transform
	for _, key in ipairs({"destructible", "stability"}) do
		local field = parent:Add("NxCheckBoxLabel")
		field:Dock(TOP)
		field:DockMargin(SmallMargin, 0, SmallMargin, 0)
		field:SetText(key == "destructible" and "Destructible" or "Stability")
		field:SetValue(transform[key] == true)
		field.OnChange = function(_, checked)
			if not self:Commit(transform, key, checked) then field:SetValue(transform[key] == true) end
		end
	end
end

function PANEL:GetComponentTransform(target)
	local pos, ang, posKey, angKey = vgui.GetControlTable("SceneViewEditor").GetComponentTransform(self, target)
	if posKey == "pos" and (target.originalPosition or target.originalAngles) and self.preview then
		local owner = self.preview:GetEntity(target)
		local duplicate = owner and owner:GetComponent("duplicate")
		if duplicate then pos, ang = duplicate:GetAnchor() end
	end
	return pos, ang, posKey, angKey
end

function PANEL:IsGizmoAxisAllowed(mode, axisId)
	local target = self:GetGizmoTarget()
	if target and (mode == "move" and target.originalPosition or mode == "rotate" and target.originalAngles) then return false end
	return vgui.GetControlTable("SceneViewEditor").IsGizmoAxisAllowed(self, mode, axisId)
end

function PANEL:WorldToComponent(target, pos, ang)
	local localPos, localAng = vgui.GetControlTable("SceneViewEditor").WorldToComponent(self, target, pos, ang)
	-- A rotation drag also commits position. Keep the inactive authored value untouched.
	return target.originalPosition and target.pos or localPos, target.originalAngles and target.ang or localAng
end

function PANEL:UpdateEditorObjects()
	vgui.GetControlTable("SceneViewEditor").UpdateEditorObjects(self)
	local objects = self.editorObjects
	if not objects or objects.duplicateAnchors then return end
	local getTransform = objects.GetTransform
	objects.duplicateAnchors = true
	objects.GetTransform = function(collection, object)
		local duplicate = object.entity:GetComponent("duplicate")
		if duplicate then return duplicate:GetAnchor() end
		return getTransform(collection, object)
	end
end

function PANEL:ValidateField(target, key, value)
	local data, id, name, component = self:FindSceneTarget(target)
	if data and target == data.components then return false, "Level components cannot be attached or detached" end
	if name == "eventLevel" and (target ~= component or key ~= "name") then return false, "Level identity is immutable" end
	local descriptor = editing.GetKind(self.scenarioId, name)
	if descriptor and descriptor.fields and descriptor.fields[key] == nil then return false, "Use the component's editing tools" end
	if descriptor and descriptor.ordered and key == "order" then return false, "Use atomic reorder" end
	if data and target == data and key == "parent" and self:GetGatePointOwner(id) ~= nil then return false, "Gate points must remain direct children of their owner" end
	local valid, message = self:ValidateSceneField(target, key, value)
	if not valid then return false, message end
	return editing.ValidateField(self.scenarioId, self.draft, target, key, value)
end

function PANEL:Commit(target, key, value, forceRebuild)
	local _, id, name, component = self:FindSceneTarget(target)
	local descriptor = editing.GetKind(self.scenarioId, name)
	if target == component and descriptor and descriptor.ordered and key == "order" then return self:ReorderRole(id, value) end
	local accepted, previewOK = vgui.GetControlTable("SceneViewEditor").Commit(self, target, key, value, forceRebuild)
	if self.editTransaction then self.editTransaction.polygonRejected = not accepted end
	if accepted then self.diagnosticsDirty = true end
	return accepted, previewOK
end

function PANEL:OnHistoryRestored()
	self.diagnosticsDirty = true
end

function PANEL:DeleteComponent(owner, key)
	if owner ~= self.draft.entities then self:SetStatus("Delete the complete level object instead") return false end
	local data = owner[key]
	if not data then return false end
	if self:GetPolygonVertexOwner(key) or data.components.polygonVolume then
		return vgui.GetControlTable("SceneViewEditor").DeleteComponent(self, owner, key)
	end
	local candidate, reason = editing.DeleteCandidate(self.scenarioId, self.draft, key)
	if not candidate then
		if reason then self:SetStatus(reason) end
		return false
	end
	return self:CommitSceneCandidate(candidate)
end

function PANEL:CanListSavedScene(name)
	local document, context = levels.Storage.Load(name)
	if document then return true, name .. " (" .. context.descriptor.scenarioId .. ")" end
end

function PANEL:CaptureHistoryView()
	local view = vgui.GetControlTable("SceneViewEditor").CaptureHistoryView(self)
	view.path = self.path
	view.sceneName = self.sceneName
	return view
end

function PANEL:RestoreHistory(snapshot)
	local view = self.historyViews[snapshot] or {}
	self.scenarioId = levels.GetLevelScenarioId(levels.GetDescriptor(snapshot).scenarioId)
	self.path, self.sceneName = view.path, view.sceneName or "level_" .. self.scenarioId
	vgui.GetControlTable("SceneEditor").RestoreHistory(self, snapshot)
end

function PANEL:ReplaceLevel(candidate, scenarioId, path, selectionId, sceneName)
	scenarioId = levels.GetLevelScenarioId(scenarioId)
	local normalized, reason = levels.ValidateDocument(scenarioId, candidate, {draft = true, map = game.GetMap()})
	if not normalized then self:SetStatus(tostring(reason)) return false end
	self:FinishNumberDrag()
	self:FinishGizmo()
	self:Checkpoint()
	self.sceneName = sceneName or (scenarioId == self.scenarioId and self.sceneName) or "level_" .. scenarioId
	self.scenarioId, self.path = scenarioId, path
	self.diagnosticsDirty = true
	return self:ApplySceneCandidate(normalized, selectionId)
end

function PANEL:ShowNewLevelDialog(scenarioId)
	if not self.draft then return false end
	self:CloseFileDialogs()
	local draft = self.draft
	self.fileDialog = nxui.DermaQuery("New Level?",
		"Start an empty draft for " .. scenarioId .. "? The current draft can be restored with Edit > Undo. Saved files are not changed.",
		"New", function()
			if not IsValid(self) or self.draft ~= draft then return end
			if not self:ReplaceLevel(newLevel(scenarioId), scenarioId, nil, 1) then return end
			self:SetStatus("New level draft. Save to choose a filename.")
		end, "Cancel")
	return self.fileDialog
end

function PANEL:RestoreSavedCamera(pose)
	if not pose or not self.camera then return end
	self.camera.origin = Vector(pose.x, pose.y, pose.z)
	self.camera.angles = Angle(pose.pitch, pose.yaw, pose.roll)
	self.cameraNavigation, self.cameraTransition, self.lastValidViewPosition = nil, nil, nil
end

function PANEL:LoadSavedScene(name)
	local candidate, context = levels.Storage.Load(name)
	if not candidate then self:SetStatus(tostring(context)) return false end
	self:FinishNumberDrag()
	self:FinishGizmo()
	local _, id = self:FindSceneTarget(self.selected)
	if not self:ReplaceLevel(candidate, context.descriptor.scenarioId, levels.Storage.Path(name), id) then return false end
	self:RestoreSavedCamera(context.editorCamera)
	self:SetStatus("Opened data/" .. self.path .. ".json")
	return true
end

function PANEL:Action(action)
	if action == "close" then self:Close() return true end
	if action == "resume" then return self:ResumeView() end
	if action == "new" then return self:ShowNewLevelDialog(self.scenarioId) end
	if action ~= "save" and action ~= "export" and action ~= "copy" and action ~= "load" and action ~= "reset" then
		return vgui.GetControlTable("SceneViewEditor").Action(self, action)
	end
	self:FinishNumberDrag()
	self:FinishGizmo()
	if action == "load" then
		return self:ShowSavedScenes()
	end
	if action == "reset" then
		local id = levels.GetLevelScenarioId(levels.GetDescriptor(self.source).scenarioId)
		local path = self.path
		if id ~= self.scenarioId then path = self.initialPath end
		if not self:ReplaceLevel(self.source, id, path, nil, self.initialSceneName) then return false end
		self:SetStatus("Restored the draft from when this editor was opened. Edit > Undo to reverse.")
		return true
	end
	if action == "save" and not self.path then return self:ShowSaveDialog() end
	if action == "export" and not self.path then self:SetStatus("Save the new draft before exporting Lua.") return false end
	local contents, reason = storage.Encode(self.scenarioId, self.draft, self.sceneName, action == "export", action == "save" and self.camera)
	if not contents then self:SetStatus(tostring(reason)) return false end
	if action == "copy" then SetClipboardText(contents) self:SetStatus("Copied level JSON") return true end
	local written, path = storage.Write(self.path, contents, action == "export")
	self:SetStatus(written and "Saved data/" .. path or path)
	return written
end

derma.DefineControl("MinigameLevelEditor", "Minigame level editor", PANEL, "SceneViewEditor")

function editor.OpenLevelEditor(scenarioId, definition, options)
	scenarioId = levels.GetLevelScenarioId(scenarioId)
	local pl = LocalPlayer()
	local eligible, eligibilityReason = editor.CanUseEditor(pl)
	if not eligible then return nil, eligibilityReason end
	local panel = editor.levelEditor
	local created = not IsValid(panel)
	local retained = created and definition == nil and editor.retainedDraft
	if retained then
		if levels.GetLevelScenarioId(retained.scenarioId) ~= scenarioId then return nil, "Retained draft belongs to another scenario" end
		definition, options = retained.document, {sceneName = retained.sceneName}
	end

	if created then panel = vgui.Create("MinigameLevelEditor") end
	if retained then panel.cameraSuspended = true end
	if created or definition ~= nil then
		local valid, reason = panel:SetLevel(scenarioId, definition, options)
		if not valid then
			if created then panel:Remove() end
			return nil, reason
		end
	elseif levels.GetLevelScenarioId(panel.scenarioId) ~= scenarioId then
		return nil, "An existing draft belongs to another scenario; explicitly supply a level to replace it"
	end
	if retained then
		panel.source, panel.path = retained.source, retained.path
		panel.initialPath, panel.initialSceneName = retained.initialPath, retained.initialSceneName
		panel.history, panel.redoHistory, panel.historyViews = retained.history, retained.redoHistory, retained.historyViews
		panel.camera = retained.camera
		panel:RestoreHistoryView(retained.view)
	end

	editor.retainedDraft = nil
	editor.levelEditor = panel
	panel:SetVisible(true)
	panel:MakePopup()
	panel:ResumeView()
	return panel
end

local LAUNCHER = {}

function LAUNCHER:Init()
	self:SetKeyboardInputEnabled(false)
	self:AddTitle(DarkRP.getPhrase("minigames_editor_title"))
	self:SetContentSize(yscale(500), yscale(220))
	for _, field in ipairs({{"scenario", "match_menu_scenario"}, {"level", "match_level_title"}}) do
		local label = self:Add("NxLabel")
		label:Dock(TOP)
		label:SetText(DarkRP.getPhrase(field[2]))
		label:SizeToContents()
		local combo = self:Add("NxComboBox")
		combo:Dock(TOP)
		combo:DockMargin(0, SmallMargin, 0, MediumMargin)
		combo:SetSortItems(false)
		self[field[1]] = combo
	end

	self.openButton = self:Add("NxButton")
	self.openButton:Dock(BOTTOM)
	self.openButton:SetTall(yscale(38))
	self.openButton:SetText(DarkRP.getPhrase("minigames_editor_open"))
	self.openButton:SetPrimaryMainColors()
	self.openButton:SetEnabled(false)
	self.openButton.DoClick = function() self:OpenSelection() end
	self.scenario.OnSelect = function(_, _, _, id) self:SelectScenario(id) end
	local retained = editor.levelEditor
	local preferred = IsValid(retained) and levels.GetLevelScenarioId(retained.scenarioId) or minigames.GetDefaultScenarioId()
	local selected
	for id, scenario in SortedPairs(minigames.scenarios) do
		if scenario.levelProfile and levels.GetLevelScenarioId(id) == id then
			local index = self.scenario:AddChoice(DarkRP.getPhrase("match_scenario_" .. id), id)
			if not selected or id == preferred then selected = index end
		end
	end
	if selected then self.scenario:ChooseOptionID(selected) end
end

function LAUNCHER:SelectScenario(id)
	self.scenarioId = id
	self.level:Clear()
	local retained = editor.levelEditor
	if IsValid(retained) and levels.GetLevelScenarioId(retained.scenarioId) == id then
		self.level:AddChoice(DarkRP.getPhrase("minigames_editor_resume"), {kind = "resume", panel = retained})
	end
	self.level:AddChoice(DarkRP.getPhrase("minigames_editor_new"), {kind = "new"})
	for _, entry in ipairs(levels.GetBuiltins(id, game.GetMap())) do
		self.level:AddChoice(DarkRP.getPhrase("minigames_editor_builtin", entry.name, entry.id), {kind = "builtin", id = entry.id})
	end
	for _, entry in ipairs(levels.Storage.List(id)) do
		self.level:AddChoice(entry.name .. " (" .. entry.filename .. ")", {kind = "file", filename = entry.filename})
	end
	self.level:ChooseOptionID(1)
	self.openButton:SetEnabled(true)
end

function LAUNCHER:OpenSelection()
	local _, selection = self.level:GetSelected()
	local id = self.scenarioId
	if not selection then return end

	local function open()
		if not IsValid(self) or self.scenarioId ~= id or self.level:GetOptionData(self.level:GetSelectedID()) ~= selection then return end
		local document, options, reason
		if selection.kind == "new" then
			document = newLevel(id)
		elseif selection.kind == "builtin" then
			document, reason = levels.ResolveSource(id, selection)
		elseif selection.kind == "file" then
			local context
			document, context = levels.Storage.Read(selection.filename, id)
			if document then options = {filename = selection.filename, editorCamera = context.editorCamera} else reason = context end
		elseif not IsValid(selection.panel) or selection.panel ~= editor.levelEditor then
			self:SelectScenario(id)
			return
		end

		local panel
		if selection.kind == "resume" or document then panel, reason = editor.OpenLevelEditor(id, document, options) end
		if not panel then notification.AddLegacy(tostring(reason), NOTIFY_ERROR, 5) return end
		self:Remove()
	end

	if selection.kind ~= "resume" and IsValid(editor.levelEditor) then
		if IsValid(self.confirmation) then self.confirmation:Remove() end
		self.confirmation = nxui.DermaQuery(DarkRP.getPhrase("minigames_editor_replace"), DarkRP.getPhrase("minigames_editor_replace_hint"),
			DarkRP.getPhrase("minigames_editor_open"), open, DarkRP.getPhrase("cancel"))
	else
		open()
	end
end

function LAUNCHER:OnRemove()
	if IsValid(self.confirmation) then self.confirmation:Remove() end
	local base = vgui.GetControlTable("NxGenericFrame")
	if base.OnRemove then base.OnRemove(self) end
end

derma.DefineControl("MinigameLevelLauncher", "Minigame level selection", LAUNCHER, "NxGenericFrame")

function editor.OpenLauncher()
	local eligible, reason = editor.CanUseEditor(LocalPlayer())
	if not eligible then notification.AddLegacy(tostring(reason), NOTIFY_ERROR, 5) return nil, reason end
	if IsValid(editor.launcher) then editor.launcher:Remove() end
	if IsValid(editor.levelEditor) then return editor.OpenLevelEditor(editor.levelEditor.scenarioId) end
	if editor.retainedDraft then return editor.OpenLevelEditor(editor.retainedDraft.scenarioId) end

	editor.launcher = vgui.Create("MinigameLevelLauncher")
	return editor.launcher
end

concommand.Add("mg_open_editor", function()
	editor.OpenLauncher()
end)

