-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/cl_duplicates.lua
local editor = DarkRP.MinigamesEditor
local levels = DarkRP.Minigames.Levels
local wire = editor.DuplicateWire
local library = {}
editor.DuplicateLibrary = library
local pending, nextAllowed = {}, {}

local function finish(channel, records, reason)
	local job = pending[channel]
	pending[channel] = nil
	if job.current() then job.callback(records, reason, job.startPos, job.token) end
end

local function sendPage(job)
	if pending[job.channel] ~= job then return end
	if not job.current() then pending[job.channel] = nil return end
	local offset = #job.records
	net.Start(job.channel)
	net.WriteUInt(job.token, 32)
	if job.channel == wire.import then
		net.WriteUInt(job.ref.catalog, 32)
		net.WriteUInt(job.ref.index, 16)
	else
		net.WriteUInt(offset, 16)
		if offset == 0 and job.ref then
			net.WriteData(job.ref.path, #job.ref.path)
			net.WriteData(job.ref.sha1, 40)
		end
	end
	net.SendToServer()
	timer.Simple(offset == 0 and job.channel ~= wire.preview and 30 or 10, function()
		if pending[job.channel] == job and #job.records == offset then finish(job.channel, nil, "Library request timed out") end
	end)
end

local function request(channel, ref, current, callback)
	if pending[channel] and not pending[channel].current() then pending[channel] = nil end
	if pending[channel] or RealTime() < (nextAllowed[channel] or 0) then return false end
	nextAllowed[channel] = RealTime() + .7
	editor.duplicateRequestId = ((editor.duplicateRequestId or 0) + 1) % 4294967296
	local job = {channel = channel, token = editor.duplicateRequestId, ref = ref, records = {}, current = current, callback = callback}
	pending[channel] = job
	sendPage(job)
	return true
end

local function receive(channel, isPreview)
	net.Receive(channel, function()
		local token, job = net.ReadUInt(32), pending[channel]
		if not job or job.token ~= token then return end
		if not job.current() then pending[channel] = nil return end
		if not net.ReadBool() then return finish(channel, nil, net.ReadString()) end
		if channel == wire.import then
			local ref = {path = net.ReadString(), sha1 = net.ReadData(40)}
			if not levels.IsDuplicateReference(ref) then return finish(channel, nil, "Invalid library reference") end
			return finish(channel, ref)
		end
		local offset, total = net.ReadUInt(16), net.ReadUInt(16)
		if offset ~= #job.records or total > (isPreview and wire.maxParts or wire.maxPaths) or offset > total
			or (job.total and total ~= job.total) then return finish(channel, nil, "Invalid library page") end
		job.total = total
		if isPreview and offset == 0 and net.ReadBool() then job.startPos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat()) end
		for index = offset + 1, math.min(offset + wire.pageSize, total) do
			if isPreview then
				local className, model, material = net.ReadString(), net.ReadString(), net.ReadString()
				local pos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
				local ang = Angle(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
				job.records[index] = {class = className, model = model, material = material, pos = pos, ang = ang,
					skin = net.ReadUInt(16), color = net.ReadColor()}
			else
				local path = net.ReadString()
				if not levels.IsDuplicateLibraryPath(path) then return finish(channel, nil, "Invalid library path") end
				job.records[index] = path
			end
		end
		if #job.records == total then return finish(channel, job.records) end
		timer.Simple(.08, function() sendPage(job) end)
	end)
end
receive(wire.catalog, false)
receive(wire.preview, true)
receive(wire.import, false)

function library.GetPreview(scene, ref)
	scene.duplicateLibrary = scene.duplicateLibrary or {}
	local entry = scene.duplicateLibrary[ref.path]
	if entry then return entry end
	entry = {}
	if request(wire.preview, ref, function() return scene.valid end, function(parts, reason, startPos)
		entry.parts, entry.error, entry.startPos = parts, reason, startPos
	end) then
		scene.duplicateLibrary[ref.path] = entry
		return entry
	end
end

function library.Select(panel, onSelect)
	panel:CloseFileDialogs()
	local draft = panel.draft
	local dialog = vgui.Create("NxGenericFrame")
	panel.duplicateDialog, panel.fileDialog = dialog, dialog
	dialog:AddTitle("My Duplicate Library")
	local search = dialog:Add("NxTextEntry")
	search:Dock(TOP)
	search:DockMargin(0, 0, 0, SmallMargin)
	search.Input:SetPlaceholderText("Search by folder or filename")
	local pager = dialog:Add("EditablePanel")
	pager:Dock(BOTTOM)
	pager:DockMargin(0, SmallMargin, 0, 0)
	pager:SetTall(yscale(36))
	local ok = pager:Add("NxButton")
	ok:Dock(RIGHT)
	ok:SetWide(yscale(72))
	ok:SetText("OK")
	ok:SetPrimaryMainColors()
	ok:SetEnabled(false)
	local navigation = pager:Add("EditablePanel")
	local prev, more = navigation:Add("NxButton"), navigation:Add("NxButton")
	prev:Dock(LEFT) more:Dock(RIGHT)
	prev:SetWide(yscale(84)) more:SetWide(yscale(84))
	prev:SetText("Previous") more:SetText("Next")
	local status = navigation:Add("NxLabel")
	status:Dock(FILL)
	status:DockMargin(SmallMargin, 0, SmallMargin, 0)
	status:SetContentAlignment(5)
	status:SetText("Loading...")
	pager.PerformLayout = function(_, w, h)
		local width = math.min(yscale(320), w - 2 * (ok:GetWide() + SmallMargin))
		navigation:SetSize(width, h)
		navigation:CenterHorizontal()
	end
	local list = dialog:Add("NxListView")
	list:Dock(FILL)
	list:SetMultiSelect(false)
	list:AddColumn("Select a file and press OK, or double-click it")
	dialog:SetContentSize(yscale(680), yscale(390))
	dialog:Center()
	dialog:MakePopup()
	local function current()
		return IsValid(dialog) and IsValid(panel) and panel.fileDialog == dialog and panel.draft == draft
			and panel:IsEditorVisible() and editor.CanUseEditor(LocalPlayer())
	end
	local paths, page, catalogId = {}, 1
	local function refresh()
		local query, count = search.Input:GetValue():utf8lower(), 0
		ok:SetEnabled(false)
		list:Clear()
		for index, path in ipairs(paths) do
			if path:utf8lower():find(query, 1, true) then
				count = count + 1
				if count > (page - 1) * 50 and count <= page * 50 then
					local row = list:AddLine(path)
					row.duplicateIndex = index
				end
			end
		end
		local pages = math.max(1, math.ceil(count / 50))
		status:SetText(count == 0 and "No matching duplicates" or (page .. " / " .. pages))
		prev:SetEnabled(page > 1) more:SetEnabled(page < pages)
	end
	prev:SetEnabled(false) more:SetEnabled(false)
	prev.DoClick = function() page = page - 1 refresh() end
	more.DoClick = function() page = page + 1 refresh() end
	local function confirm(row)
		if not row or not row.duplicateIndex or not current() then return end
		local index = row.duplicateIndex
		status:SetText("Importing...")
		if not request(wire.import, {catalog = catalogId, index = index}, current, function(ref, reason)
			if not ref then status:SetText(reason) return end
			ref.name = paths[index]:match("[^/]+$"):usub(1, 128)
			dialog:Remove()
			onSelect(ref)
		end) then status:SetText("Import is busy; retry shortly") end
	end
	list.OnRowSelected = function() ok:SetEnabled(true) end
	list.DoDoubleClick = function(_, _, row) confirm(row) end
	ok.DoClick = function() confirm(list:GetSelected()[1]) end
	if not request(wire.catalog, nil, current, function(result, reason, _, token)
		if not result then status:SetText(reason) return end
		paths, catalogId = result, token
		search.Input.OnChange = function() page = 1 refresh() end
		refresh()
	end) then status:SetText("Library busy; reopen shortly") end
	return true
end

