-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/nxdupe/nxdupe_cl.lua
-- local TOOL = me:GetTool("adv_duplicator")

local function pathCheck(path)
	local len = path:ulen()
	if len > dupeshare.PathMaxLen then
		AdvDupeClient.Error(("Path too long!\n`%s`\n%d / %d"):format(path, len, dupeshare.PathMaxLen))
		return true
	end
end

local function enteredName(text)
	return (text:Trim():gsub("%.[Tt][Xx][Tt]$", ""))
end

local function childPath(folder, name)
	return folder == "" and name or folder .. "/" .. name
end

local function validName(name)
	if name ~= "" and name ~= "." and name ~= ".." and not name:find("[%c/\\:]") then return true end
	AdvDupeClient.Error("Enter a valid name without path separators")
end

function TOOL:LeftClick(trace)
	return true
end

function TOOL:Deploy()
end

local function uploadFile(folder, relativePath)
	if not LocalPlayer():IsSuperAdmin() then return end

	local filename = relativePath:match("([^/]+)$")
	if not filename or #filename <= 4 or filename:sub(-4):lower() ~= ".txt" or relativePath:sub(1, 1) == "/"
	or relativePath:find('[%c\\:*?"<>|]') or relativePath:find("//", 1, true) then
		return AdvDupeClient.Error("Select a dupe under data/adv_duplicator/")
	end

	for part in relativePath:gmatch("[^/]+") do
		if part:find("[. ]$") then return AdvDupeClient.Error("Invalid local path") end
	end

	local dupeName = filename:sub(1, -5)
	local destinationPath = childPath(folder, dupeName)
	if pathCheck(destinationPath) then return end

	local handle = file.Open(dupeshare.BaseDir .. "/" .. relativePath, "rb", "DATA")
	if not handle then return AdvDupeClient.Error("Could not open the local file") end

	local size = handle:Size()
	local bytes = size > 0 and size <= dupeshare.MaxFileSize and handle:Read(size)
	handle:Close()
	if size > dupeshare.MaxFileSize then return AdvDupeClient.Error("Dupe file is too large") end
	if not bytes or #bytes ~= size then return AdvDupeClient.Error("Local file is empty or unreadable") end

	AdvDupeClient.FileTransfer.Send(nil, destinationPath, bytes):Then(function(sent)
		if not sent then AdvDupeClient.Error("Could not send the file. Try again after the current transfer.") end
	end)
	return true
end

local function selectUploadFile(folder)
	local frame = vgui.Create("DFrame")
	frame:SetTitle("Upload dupe to /" .. folder)
	frame:SetSize(math.min(640, ScrW() - 24), math.min(440, ScrH() - 24))
	frame:Center()
	frame:MakePopup()

	local upload = frame:Add("DButton")
	upload:Dock(BOTTOM)
	upload:SetText("Upload selected dupe")
	upload:SetEnabled(false)

	local browser = frame:Add("DFileBrowser")
	local showFolder = browser.ShowFolder
	function browser:ShowFolder(path)
		showFolder(self, path)
		if not IsValid(self.Files) then return end

		for _, row in ipairs(self.Files:GetLines()) do
			-- DFileBrowser builds click paths from GetColumnText(1); change only the label.
			local filename = row:GetColumnText(1)
			row.Columns[1]:SetText((filename:gsub("%.[tT][xX][tT]$", "")))
		end
	end

	browser:Dock(FILL)
	browser:SetPath("DATA")
	browser:SetBaseFolder(dupeshare.BaseDir)
	browser:SetCurrentFolder(dupeshare.BaseDir)
	browser:SetFileTypes("*.txt")
	browser:SetOpen(true)

	local root = dupeshare.BaseDir .. "/"
	local function submit(path)
		if path:sub(1, #root) == root and uploadFile(folder, path:sub(#root + 1)) then frame:Close() end
	end

	local selectedRow, selectedPath
	function browser:OnSelect(path, row)
		selectedRow, selectedPath = row, path
	end
	function upload:Think() self:SetEnabled(IsValid(selectedRow)) end
	function upload:DoClick() if IsValid(selectedRow) then submit(selectedPath) end end
	function browser:OnDoubleClick(path) submit(path) end
end

function TOOL.BuildCPanel(CPanel)
	CPanel:AddControl("Header", {Text = "#Tool.adv_duplicator.name", Description = "#Tool.adv_duplicator.desc"})

	local filetree = vgui.Create("DTree")

	CPanel:Button("Refresh").DoClick = function()
		filetree:RequestRefresh()
	end

	CPanel:AddItem(filetree)
	filetree:SetTall(400)
	filetree.fldr = {}

	CPanel.status = CPanel:Help("")

	--if AdvDupeClient.FileLoaded or AdvDupeClient.Copied then
		CPanel:NumSlider("Height Offset:", "adv_duplicator_height", -1024, 1024, 0)
		CPanel:NumSlider("Angle Offset:", "adv_duplicator_angle", -180, 180, 0)
	--end
	CPanel:CheckBox("Limited Ghost", "adv_duplicator_LimitedGhost")
	--if AdvDupeClient.HasStartPos then
		CPanel:CheckBox("Paste at Original Location", "adv_duplicator_worldOrigin")
	--end
	CPanel:CheckBox("Paste at Original Angles", "adv_duplicator_worldAngles")

	local paster = vgui.Create("DForm")
	CPanel:AddItem(paster)
	paster:SetLabel("Paster Settings")
	paster:SetExpanded(false)

	paster:NumSlider("Spawn Delay", "adv_duplicator_delay", 0, 100, 1)
	paster:NumSlider("Automatic Undo Delay", "adv_duplicator_undo_delay", 0, 100, 1)
	paster:NumSlider("Range", "adv_duplicator_range", 0, 1000, 0)
	paster:CheckBox("Show Beam", "adv_duplicator_show_beam")

	local ctrl = vgui.Create("CtrlNumPad")
	ctrl:SetConVar1("adv_duplicator_pasterkey")
	ctrl:SetConVar2("adv_duplicator_pasterundo_key")
	ctrl:SetLabel1("#Spawn Key")
	ctrl:SetLabel2("#Undo Key")
	paster:AddItem(ctrl)


	local function saveInFolder(folder)
		ray.StringRequest("Save", "Enter file name:", function(filename)
			filename = enteredName(filename)
			if validName(filename) then filetree:RequestSave(childPath(folder, filename)) end
		end)
	end

	local folder_DoRightClick = function(self)
		local folder = table.concat(self.fldr, "/")
		local menu = DermaMenu()
		if LocalPlayer():IsSuperAdmin() then
			menu:AddOption("Upload local dupe...", function()
				selectUploadFile(folder)
			end)
		end

		if AdvDupeClient.Copied then
			menu:AddOption("Save", function()
				saveInFolder(folder)
			end)

			menu:AddSpacer()
		end

		menu:AddOption("New Folder", function()
			ray.StringRequest("New Folder", "Enter folder name:", function(name)
				name = name:Trim()
				if not validName(name) then return end
				local path = childPath(folder, name)
				if pathCheck(path) then return end

				net.Start("adv_duplicator_fs")
					net.WriteUInt(5, 8)
					net.WriteString(path)
				net.SendToServer()
			end)
		end)

		if folder ~= "" then
			local old = self.fldr[#self.fldr]
			menu:AddOption("Rename Folder", function()
				ray.StringRequest("Rename Folder", "Enter a new folder name:", function(name)
					name = name:Trim()
					if name == old or not validName(name) then return end
					net.Start("adv_duplicator_fs")
						net.WriteUInt(10, 8)
						net.WriteString(folder)
						net.WriteString(name)
					net.SendToServer()
				end, old)
			end)
		end

		if folder ~= "" and not self.hasEntries then
			menu:AddOption("Delete Folder", function()
				net.Start("adv_duplicator_fs")
					net.WriteUInt(9, 8)
					net.WriteString(folder)
				net.SendToServer()
			end)
		end

		menu:Open()
	end

	local dragGroup = "AdvDupe.FileMove"
	local panel = FindMetaTable("Panel")
	local function fileDragPress(node, button)
		node.grabX, node.grabY = node:LocalCursorPos()
		return panel.DragMousePress(node, button)
	end
	local function paintFileAt(node, x, y)
		-- Derma centers the ghost of the entire row, even when grabbed by its icon.
		if node.PaintingDragging and node.grabX then
			x, y = gui.MouseX() - node.grabX, gui.MouseY() - node.grabY
		end
		panel.PaintAt(node, x, y)
	end
	local function rowDrop(row, files, dropped, _, x, y)
		local file = files[1]
		local w, h = row:GetWide(), row.Label:GetTall()
		if #files ~= 1 or not IsValid(file) or not file.flph or file == row or file:GetRoot() ~= row:GetRoot()
			or x < 0 or x >= w or y < 0 or y >= h then
			row:DragHoverEnd()
			return
		end

		-- DDragBase uses top/center/bottom zones and a four-pixel insertion line.
		local folder = row
		local top, height = 0, h
		if row ~= filetree.fldr[""] and (not row.fldr or math.abs(y - h * .5) > h * .1) then
			folder = row:GetParentNode()
			top, height = y < h * .5 and -2 or h - 2, 4
		elseif file:GetParentNode() == folder then
			return row:DragHoverEnd()
		end

		if not dropped then return row:SetDropTarget(0, top, w, height) end
		if file:GetParentNode() == folder then return end
		local path = table.iCopyShallow(folder.fldr)
		table.insert(path, file.flph[#file.flph])
		filetree:RequestMove(file.flph, path)
	end


	local file_DoDoubleClick = function(self)
		filetree:RequestLoad(self.flph)
	end

	local file_DoRightClick = function(self)
		local path = table.concat(self.flph, "/")
		local menu = DermaMenu()

		if AdvDupeClient.Copied then
			menu:AddOption("Overwrite", function()
				ray.DermaQuery("Overwrite", ("Overwrite `%s`?"):format(path), "Yes", function()
					filetree:RequestSave(path, true)
				end, "No")
			end)

			menu:AddSpacer()
		end

		menu:AddOption("Open", function()
			filetree:RequestLoad(self.flph)
		end)

		menu:AddOption("Download to client", function()
			filetree:RequestDownload(self.flph)
		end)

		menu:AddSpacer()

		local copyMenu, copyOption = menu:AddSubMenu("Copy to another folder")
		local name = self.flph[#self.flph]
		local hasDestination = false
		for folder in SortedPairs(filetree.fldr) do
			local target = childPath(folder, name)
			if target ~= path then
				copyMenu:AddOption("/" .. folder, function()
					if pathCheck(path) or pathCheck(target) then return end
					net.Start("adv_duplicator_fs")
						net.WriteUInt(8, 8)
						net.WriteString(path)
						net.WriteString(target)
					net.SendToServer()
				end)
				hasDestination = true
			end
		end
		copyOption:SetEnabled(hasDestination)

		menu:AddOption("Rename", function()
			local old = self.flph[#self.flph]
			ray.StringRequest("Rename: " .. old, "Enter a new file name:", function(new)
				if new == old then return end
				new = enteredName(new)

				local flphnew = table.iCopyShallow(self.flph)
				flphnew[#flphnew] = new

				filetree:RequestMove(self.flph, flphnew)
			end, old)
		end)

		menu:AddOption("Delete", function()
			ray.DermaQuery("Delete", ("Delete `%s`?"):format(table.concat(self.flph, "/")), "Yes", function()
				filetree:RequestDelete(self.flph)
			end, "No")
		end)

		menu:Open()
	end


	local save_DoDoubleClick = function(self)
		saveInFolder(table.concat(self.fldr, "/"))
	end


	function filetree:AddFolder(parent, path, name)
		local pathtext = table.concat(path, "/")
		local node = self.fldr[pathtext]
		if not node then
			node = parent:AddNode(name or path[#path])
			node.Label.fldr = path
			node.fldr = path
			node.Label.DoRightClick = folder_DoRightClick
			node:Receiver(dragGroup, rowDrop)
			self.fldr[pathtext] = node
		end
		return node
	end

	function filetree:Populate()
		local state = {}
		for path, node in pairs(filetree.fldr) do
			state[path] = node:GetExpanded()
		end

		self:Clear()
		filetree.fldr = {}

		local target = self:AddFolder(self, {}, "#Tool.adv_duplicator.name")
		target:SetExpanded(true, true)

		-- folders
		for dupepath in ivalues(AdvDupeClient.Files) do
			local target = target
			local path = {}
			for i, name in ipairs(dupepath) do
				if i == #dupepath then break end -- only folders here
				target.Label.hasEntries = true
				table.insert(path, name)
				target = self:AddFolder(target, table.iCopyShallow(path))
				if state[table.concat(path, "/")] then
					target:SetExpanded(true, true)
				end
			end
		end

		-- 'save' nodes
		if AdvDupeClient.Copied then
			for target in values(filetree.fldr) do
				local node = target:AddNode(" >> Save << ", "icon16/disk.png")
				node.Label.DoDoubleClick = save_DoDoubleClick
				node.Label.fldr = target.fldr
				node:Receiver(dragGroup, rowDrop)
			end
		end

		-- files
		for dupepath in ivalues(AdvDupeClient.Files) do
			local path = {}
			for i, name in ipairs(dupepath) do
				local target = self.fldr[table.concat(path, "/")]
				table.insert(path, name)
				if i == #dupepath and #name > 0 then -- file
					target.Label.hasEntries = true
					local path = table.iCopyShallow(path)
					local node = target:AddNode(name, "icon16/page.png")
					node.Label.DoDoubleClick = file_DoDoubleClick
					node.Label.DoRightClick = file_DoRightClick
					node.Label.flph = path
					node.flph = path
					node.DragMousePress, node.PaintAt = fileDragPress, paintFileAt
					node:Droppable(dragGroup)
					node:Receiver(dragGroup, rowDrop)
				end
			end
		end
	end

	function filetree:RequestRefresh()
		net.Start("adv_duplicator_fs")
			net.WriteUInt(0, 8)
		net.SendToServer()
	end

	function filetree:RequestLoad(path)
		path = table.concat(path, "/")
		if pathCheck(path) then return end

		net.Start("adv_duplicator_fs")
			net.WriteUInt(1, 8)
			net.WriteString(path)
		net.SendToServer()
	end

	function filetree:RequestSave(path, overwrite)
		if not AdvDupeClient.Copied or pathCheck(path) then return end

		local action = overwrite and "Overwrite" or "Save"
		ray.StringRequest(action, "Description (optional):", function(desc)
			if not AdvDupeClient.Copied then return end
			if desc:find("[%z\r\n]") or #desc > 9999 then
				return AdvDupeClient.Error("Use a single-line description of at most 9,999 bytes")
			end

			net.Start("adv_duplicator_fs")
				net.WriteUInt(overwrite and 7 or 2, 8)
				net.WriteString(path)
				net.WriteString(desc)
			net.SendToServer()
		end, "", nil, action)
	end

	function filetree:RequestMove(path, path2)
		path = table.concat(path, "/")
		if pathCheck(path) then return end

		path2 = table.concat(path2, "/")
		if pathCheck(path2) then return end

		net.Start("adv_duplicator_fs")
			net.WriteUInt(3, 8)
			net.WriteString(path)
			net.WriteString(path2)
		net.SendToServer()
	end

	function filetree:RequestDelete(path)
		path = table.concat(path, "/")
		if pathCheck(path) then return end

		net.Start("adv_duplicator_fs")
			net.WriteUInt(4, 8)
			net.WriteString(path)
		net.SendToServer()
	end

	function filetree:RequestDownload(path)
		path = table.concat(path, "/")
		if pathCheck(path) then return end

		net.Start("adv_duplicator_fs")
			net.WriteUInt(6, 8)
			net.WriteString(path)
		net.SendToServer()
	end

	function CPanel:Refresh()
		local txt
		if AdvDupeClient.FileLoaded then
			txt = "File Loaded: `"..AdvDupeClient.LoadedFilename.."`"
			txt = txt.."\nCreator: "..AdvDupeClient.LoadedCreator
			if AdvDupeClient.LoadedDesc ~= "" then txt = txt.."\nDesc: "..AdvDupeClient.LoadedDesc end
			if (AdvDupeClient.LoadedModified or 0) > 0 then
				txt = txt.."\nTime: "..os.date("%c", AdvDupeClient.LoadedModified)
			else
				txt = txt.."\nDate: "..AdvDupeClient.LoadedFileDate
				txt = txt.."\nTime: "..AdvDupeClient.LoadedFileTime
			end
			txt = txt.."\nNumber of Entities: "..AdvDupeClient.LoadedNumOfEnts
			txt = txt.."\nNumber of Constraints: "..AdvDupeClient.LoadedNumOfConst
		elseif AdvDupeClient.Copied then
			txt = "Unsaved Data Stored in Clipboard"
			txt = txt.."\nNumber of Entities: "..AdvDupeClient.LoadedNumOfEnts
			txt = txt.."\nNumber of Constraints: "..AdvDupeClient.LoadedNumOfConst
		else
			txt = "No Data in Clipboard"
		end

		self.status:SetText(txt)
		self.status:SizeToContents()

		filetree:Populate()
	end

	AdvDupeClient.FileTree = filetree
	CPanel:Refresh()

	filetree:RequestRefresh()
end

net.Receive("AdvDupe.UpdateLoadedFileInfo", function()
	AdvDupeClient.FileLoaded = net.ReadBool()
	AdvDupeClient.Copied = net.ReadBool()
	if AdvDupeClient.FileLoaded or AdvDupeClient.Copied then
		AdvDupeClient.LoadedFilename = net.ReadString()
		AdvDupeClient.LoadedCreator = net.ReadString()
		AdvDupeClient.LoadedDesc = net.ReadString()
		AdvDupeClient.LoadedNumOfEnts = net.ReadUInt(32)
		AdvDupeClient.LoadedNumOfConst = net.ReadUInt(32)
		AdvDupeClient.LoadedModified = net.ReadUInt(32)
		AdvDupeClient.LoadedFileDate = net.ReadString()
		AdvDupeClient.LoadedFileTime = net.ReadString()
		AdvDupeClient.HasStartPos = net.ReadBool()
	end

	AdvDuplicator_UpdateControlPanel()
end)

function AdvDuplicator_UpdateControlPanel()
	local CPanel = controlpanel.Get("adv_duplicator")
	if not IsValid(CPanel) or not IsValid(AdvDupeClient.FileTree) then return end

	CPanel:Refresh()
end

-- TOOL:RebuildControlPanel()

