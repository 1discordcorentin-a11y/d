-- oink.industries
-- lua source: lua/fishing_mod/cl_debug_menu.lua
local PANEL = {}

function PANEL:Init()
	self.spawn = self:Add(fishingmod.uiControl("NxButton", "DButton"))
	self.spawn:Dock(BOTTOM)
	self.spawn:SetTall(yscale(38))
	self.spawn:DockMargin(0, MediumMargin or yscale(8), 0, 0)
	self.spawn:SetEnabled(false)
	self.spawn.DoClick = function() self:SpawnSelected() end

	self.catches = self:Add(fishingmod.uiControl("NxListView", "DListView"))
	self.catches:Dock(FILL)
	self.catches:SetMultiSelect(false)
	self.nameColumn = self.catches:AddColumn("")
	self.typeColumn = self.catches:AddColumn("")
	self.catches.OnRowSelected = function(_, _, row)
		self.selectedName = row.catchName
	end
	self:RefreshLocale()
end

function PANEL:RefreshLocale()
	self.spawn:SetText(fishingmod.getPhrase("debug_spawn"))
	self.nameColumn:SetName(fishingmod.getPhrase("debug_catch"))
	self.typeColumn:SetName(fishingmod.getPhrase("debug_type"))
	self.catches:Clear()
	local names = {}

	for name in pairs(fishingmod.CatchTable) do table.insert(names, name) end
	table.sort(names, function(first, second) return fishingmod.getCatchName(first) < fishingmod.getCatchName(second) end)

	for _, name in ipairs(names) do
		local row = self.catches:AddLine(fishingmod.getCatchName(name), fishingmod.CatchTable[name].type)
		row.catchName = name
		if name == self.selectedName then self.catches:SelectItem(row) end
	end
end

function PANEL:Think()
	self.spawn:SetEnabled(LocalPlayer():IsSuperAdmin() and self.selectedName ~= nil)
end

function PANEL:SpawnSelected()
	if not LocalPlayer():IsSuperAdmin() then return end
	if not self.selectedName or not fishingmod.CatchTable[self.selectedName] then return end
	RunConsoleCommand("fishing_mod_spawn_catch", self.selectedName)
end

vgui.Register("Fishingmod:Debug", PANEL, "EditablePanel")

concommand.Add("fishing_mod_debug_menu", function()
	if not LocalPlayer():IsSuperAdmin() then return end

	local menu = fishingmod.UpgradeMenu

	if IsValid(menu) and not IsValid(menu.debug) then
		menu:Remove()
		menu = nil
	end

	if not IsValid(menu) then
		menu = vgui.Create("Fishingmod:ShopMenu")
		fishingmod.UpgradeMenu = menu
	end

	menu:SetVisible(true)
	menu:MakePopup()
	menu:SetKeyboardInputEnabled(false)
	menu.sheet:SetActiveTab(menu.debugSheet.Tab)
end)

