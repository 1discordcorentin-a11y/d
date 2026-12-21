-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/cl_editor_view.lua
local authoring = DarkRP.MinigamesEditor
local previous = authoring.EditorView
local view = {nextRequest = previous and previous.nextRequest or 0}
if previous then previous.Shutdown() end
authoring.EditorView = view
local messageName = "DarkRP.Minigames.LevelEditorView"

local function send(action, requestId, token, pos)
	net.Start(messageName)
	net.WriteUInt(action, 2)
	net.WriteUInt(requestId, 32)
	net.WriteUInt(token, 32)
	if pos then
		net.WriteFloat(pos.x)
		net.WriteFloat(pos.y)
		net.WriteFloat(pos.z)
	end
	net.SendToServer()
end

function view.Stop(editor)
	local current = view.current
	if not current or current.editor ~= editor then return false end
	view.current = nil
	send(2, current.requestId, current.token)
	return true
end

local function fail(current, reason)
	if view.current ~= current then return end
	view.Stop(current.editor)
	if IsValid(current.editor) then current.editor:SuspendView(reason) end
end

function view.Shutdown()
	local current = view.current
	if current then fail(current, "editor_view_reload") end
end

function view.IsConfirmed(editor)
	local current = view.current
	return current ~= nil and current.editor == editor and current.token ~= 0
		and RealTime() - current.confirmedAt < 2
end

local function constrainPosition(editor)
	if not authoring.RestrictEditorViewToWorld then return end
	local pos = editor.camera and editor.camera.origin
	if not authoring.IsEditorPosition(pos) then return end
	local trace = util.TraceLine({start = pos, endpos = pos, mask = MASK_SOLID_BRUSHONLY})
	if trace.HitWorld then
		editor.camera.origin = Vector(editor.lastValidViewPosition or LocalPlayer():EyePos())
		return
	end
	editor.lastValidViewPosition = Vector(pos)
end

function view.Begin(editor)
	constrainPosition(editor)
	local current = view.current
	if current and current.editor == editor then return view.IsConfirmed(editor), false end
	if current then fail(current, "camera_ownership_changed") end
	view.nextRequest = view.nextRequest % 4294967295 + 1
	current = {editor = editor, requestId = view.nextRequest, token = 0, openedAt = RealTime()}
	view.current = current
	send(0, current.requestId, 0)
	return false, true
end

function view.Tick(editor)
	local current = view.current
	if not current or current.editor ~= editor then return end
	constrainPosition(editor)
	local eligible, reason = authoring.CanUseEditor(LocalPlayer())
	if not eligible then fail(current, reason) return end
	if not editor:IsEditorVisible() or not IsValid(editor.viewport) or not editor.viewport:IsVisible() then
		fail(current, "editor_hidden")
		return
	end

	local now = RealTime()
	if current.token == 0 then
		if now - current.openedAt >= 2 then fail(current, "pvs_confirmation_timeout") end
		return
	end
	if now - current.confirmedAt >= 2 then fail(current, "pvs_lease_expired") return end
	if not editor:IsEditorActive() then fail(current, "camera_ownership_changed") return end
	if now < (current.nextUpdate or 0) then return end
	local pos = editor.camera.origin
	if not authoring.IsEditorPosition(pos) then fail(current, "invalid_camera_position") return end
	current.nextUpdate = now + .25
	send(1, current.requestId, current.token, pos)
end

net.Receive(messageName, function(length)
	if length < 73 or length > 2048 then return end
	local requestId, token = net.ReadUInt(32), net.ReadUInt(32)
	local accepted, reason = net.ReadBool(), net.ReadString()
	local current = view.current
	if not current or current.requestId ~= requestId or current.token ~= 0 and current.token ~= token then
		if accepted and token ~= 0 then send(2, requestId, token) end
		return
	end
	if not accepted or token == 0 then fail(current, reason ~= "" and reason or "pvs_refused") return end
	local now = RealTime()
	if now - (current.token == 0 and current.openedAt or current.confirmedAt) >= 2 then
		fail(current, "pvs_lease_expired")
		return
	end
	local editor = current.editor
	local eligible, eligibilityReason = authoring.CanUseEditor(LocalPlayer())
	if not eligible then fail(current, eligibilityReason) return end
	if not IsValid(editor) or editor.cameraSuspended or not editor:IsEditorVisible()
		or not IsValid(editor.viewport) or not editor.viewport:IsVisible() then
		fail(current, "editor_inactive")
		return
	end
	if not authoring.IsEditorPosition(editor.camera and editor.camera.origin) then fail(current, "invalid_camera_position") return end
	local firstConfirmation = current.token == 0
	current.token, current.confirmedAt = token, RealTime()
	if firstConfirmation and editor:Activate() then editor:SetStatus("Editor view active") end
end)

