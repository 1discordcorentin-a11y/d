-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/sandbox/spawnmenu/creationmenu/content/contenttypes/custom_cl.lua
local AddCustomizableNode = nil

local function SetupCustomNode(node, pnlContent, needsapp)

	node.OnModified = function()
		hook.Run("SpawnlistContentChanged")
	end

	node.SetupCopy = function(self, copy)

		SetupCustomNode(copy, pnlContent)

		self:DoPopulate()

		copy.PropPanel = self.PropPanel:Copy()

		copy.PropPanel:SetVisible(false)
		copy.PropPanel:SetTriggerSpawnlistChange(true)

		copy.DoPopulate = function() end

	end

	node.DoPopulate = function(self)

		if (!self.PropPanel) then

			self.PropPanel = vgui.Create("ContentContainer", pnlContent)
			self.PropPanel:SetVisible(false)
			self.PropPanel:SetTriggerSpawnlistChange(true)

		end

	end

	node.DoClick = function(self)

		self:DoPopulate()
		pnlContent:SwitchPanel(self.PropPanel)

	end

end

local function AddCustomizableNode(pnlContent, name, icon, parent, needsapp)

	local node = parent:AddNode(name, icon)

	SetupCustomNode(node, pnlContent, needsapp)

	return node;

end

local DEFAULT_SPAWNLISTS_DIR = "settings/spawnlist_default/"

local DefaultSpawnlists = nil

local function GetDefaultSpawnlists()

	if (DefaultSpawnlists) then return DefaultSpawnlists end

	DefaultSpawnlists = {}

	for k, FileName in ipairs(file.Find(DEFAULT_SPAWNLISTS_DIR .. "*.txt", "GAME") or {}) do

		local path = DEFAULT_SPAWNLISTS_DIR .. FileName
		local data = file.Read(path, "GAME")
		if (!data) then continue end

		local name = data:match('"name"%s*"([^"]*)"')
		local id = tonumber(data:match('"id"%s*"([^"]*)"'))
		if (!name or !id) then continue end

		DefaultSpawnlists[FileName] = {
			name = name,
			icon = data:match('"icon"%s*"([^"]*)"') or "",
			id = id,
			parentid = tonumber(data:match('"parentid"%s*"([^"]*)"')) or 0,
			needsapp = data:match('"needsapp"%s*"([^"]*)"'),
			file = path
		}

	end

	return DefaultSpawnlists

end

local function GetSpawnlistContents(Info)

	if (Info.contents) then return Info.contents end

	local contents = {}
	local data = Info.file and file.Read(Info.file, "GAME")
	local parsed = data and util.KeyValuesToTable(data)

	if (parsed and istable(parsed.contents)) then

		for k, object in pairs(parsed.contents) do
			contents[tonumber(k) or (#contents + 1)] = object
		end

	end

	Info.contents = contents

	return contents

end

local blacklist = {
	//['vehicles'] = true,
	['weapons'] = true,
	['characters'] = true,
	['items'] = true
}

local function AddPropsOfParent(pnlContent, node, parentid, props)
	local Props = props or spawnmenu.GetPropTable()

	for FileName, Info in SortedPairs(Props) do

		if (parentid != Info.parentid) or blacklist[Info.name:lower()] then continue end

		local pnlnode = AddCustomizableNode(pnlContent, Info.name, Info.icon, node, Info.needsapp)
		pnlnode:SetExpanded(true)
		pnlnode.DoPopulate = function(self)

			if (self.PropPanel) then return end

			self.PropPanel = vgui.Create("ContentContainer", pnlContent)
			self.PropPanel:SetVisible(false)

			for i, object in pairs(GetSpawnlistContents(Info)) do

				local cp = spawnmenu.GetContentType(object.type)
				if (cp ) then cp(self.PropPanel, object) end

			end

			self.PropPanel:SetTriggerSpawnlistChange(true)

		end

		AddPropsOfParent(pnlContent, pnlnode, Info.id, props)

	end

end

local function AddMissingSpawnlists(pnlContent, node)

	local defaults = GetDefaultSpawnlists()
	if (!next(defaults)) then return end

	local present = {}

	for FileName, Info in pairs(spawnmenu.GetPropTable()) do
		if (Info.name and (tonumber(Info.parentid) or 0) == 0) then present[Info.name:lower()] = true end
	end

	local restore = {}

	for FileName, Info in pairs(defaults) do
		if (Info.parentid == 0 and !present[Info.name:lower()]) then restore[Info.id] = true end
	end

	if (!next(restore)) then return end

	local added = true

	while (added) do

		added = false

		for FileName, Info in pairs(defaults) do
			if (!restore[Info.id] and restore[Info.parentid]) then
				restore[Info.id] = true
				added = true
			end
		end

	end

	local props = {}

	for FileName, Info in pairs(defaults) do
		if (restore[Info.id]) then props[FileName] = Info end
	end

	AddPropsOfParent(pnlContent, node, 0, props)

end

hook("PopulateContent", "AddCustomContent", function(pnlContent, tree, node)

	local node = AddCustomizableNode(pnlContent, "#spawnmenu.category.your_spawnlists", "", tree)
	node:SetDraggableName("CustomContent")

	--
	-- Save the spawnlist when children drag and dropped
	--
	node.OnModified = function()
		hook.Run("SpawnlistContentChanged")
	end

	AddPropsOfParent(pnlContent, node, 0)
	AddMissingSpawnlists(pnlContent, node)

	node:SetExpanded(true)
	node:MoveToBack();

	CustomizableSpawnlistNode = node;

	-- Select the first panel
	local FirstNode = node:GetChildNode(0)
	if (IsValid(FirstNode)) then
		FirstNode:InternalDoClick()
	end
end)
