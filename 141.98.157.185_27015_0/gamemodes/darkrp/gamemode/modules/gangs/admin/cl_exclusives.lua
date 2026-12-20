-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/admin/cl_exclusives.lua
Gangs.AdminExclusivesUI = Gangs.AdminExclusivesUI or {}

local frame
local selectedGangId
local selectedGangName

local function closeFrame()
	if IsValid(frame) then
		frame:Remove()
	end
	frame = nil
end

local function addListRow(scroll, text, onRevoke)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(36)
	row.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local lbl = DankUI.CreateLabel(row, text, "dank_ui.small")
	lbl:SetPos(10, 8)

	local revoke = vgui.Create("DButton", row)
	revoke:SetText("Revoke")
	revoke:SetSize(70, 26)
	revoke:SetPos(row:GetWide() - 80, 5)
	revoke.DoClick = function()
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Revoke " .. text .. "?")
		confirm.OnYes = function()
			confirm:Remove()
			onRevoke()
		end
	end

	row.PerformLayout = function(s, w, h)
		lbl:SetPos(10, h / 2 - lbl:GetTall() / 2)
		revoke:SetPos(w - 80, h / 2 - 13)
	end

	scroll:AddItem(row)
	return row
end

local function refreshDetails()
	if not selectedGangId then return end
	net.Start("Gangs.AdminExclusives.Details")
		net.WriteUInt(selectedGangId, 13)
	net.SendToServer()
end

local function wipePanel(panel)
	for _, child in ipairs(panel:GetChildren()) do
		child:Remove()
	end
end

local function buildDetailsPanel(parent, weapons, models)
	wipePanel(parent)

	local header = DankUI.CreateLabel(parent, (selectedGangName or "?") .. " (#" .. tostring(selectedGangId) .. ")", "dank_ui.medium")
	header:SetPos(10, 10)

	local halfW = (parent:GetWide() - 30) / 2

	local wepTitle = DankUI.CreateLabel(parent, "Exclusive weapons", "dank_ui.small")
	wepTitle:SetPos(10, 45)

	local wepScroll = vgui.Create("dank_ui.scroll", parent)
	wepScroll:SetPos(10, 65)
	wepScroll:SetSize(halfW, parent:GetTall() - 175)

	for _, class in ipairs(weapons or {}) do
		addListRow(wepScroll, class, function()
			net.Start("Gangs.AdminExclusives.RevokeWeapon")
				net.WriteUInt(selectedGangId, 13)
				net.WriteString(class)
			net.SendToServer()
			timer.Simple(0.3, refreshDetails)
		end)
	end

	if #(weapons or {}) == 0 then
		local empty = DankUI.CreateLabel(wepScroll, "None assigned.", "dank_ui.small")
		wepScroll:AddItem(empty)
	end

	local mdlTitle = DankUI.CreateLabel(parent, "Exclusive player models", "dank_ui.small")
	mdlTitle:SetPos(20 + halfW, 45)

	local mdlScroll = vgui.Create("dank_ui.scroll", parent)
	mdlScroll:SetPos(20 + halfW, 65)
	mdlScroll:SetSize(halfW, parent:GetTall() - 175)

	for _, row in ipairs(models or {}) do
		local path = Gangs.Exclusives.ModelRowPath(row) or "?"
		addListRow(mdlScroll, path, function()
			net.Start("Gangs.AdminExclusives.RevokeModel")
				net.WriteUInt(selectedGangId, 13)
				net.WriteString(path)
			net.SendToServer()
			timer.Simple(0.3, refreshDetails)
		end)
	end

	if #(models or {}) == 0 then
		local empty = DankUI.CreateLabel(mdlScroll, "None assigned.", "dank_ui.small")
		mdlScroll:AddItem(empty)
	end

	local footerY = parent:GetTall() - 95
	local leftX = 10
	local rightX = 20 + halfW
	local grantBtnW = 75
	local typeW = 80
	local rowGap = 8

	local wepEntry = vgui.Create("DTextEntry", parent)
	wepEntry:SetPos(leftX, footerY)
	wepEntry:SetSize(halfW - typeW - grantBtnW - rowGap * 2, 28)
	wepEntry:SetPlaceholderText("SWEP class (e.g. tfa_wintershowl)")

	local wepType = vgui.Create("DComboBox", parent)
	wepType:SetPos(leftX + wepEntry:GetWide() + rowGap, footerY)
	wepType:SetSize(typeW, 28)
	wepType:AddChoice("Weapon", false)
	wepType:AddChoice("SWEP", true)
	wepType:ChooseOptionID(1)

	local grantWep = vgui.Create("DButton", parent)
	grantWep:SetPos(leftX + wepEntry:GetWide() + rowGap + typeW + rowGap, footerY)
	grantWep:SetSize(grantBtnW, 28)
	grantWep:SetText("Grant")
	grantWep.DoClick = function()
		if not selectedGangId then
			chat.AddText(Color(220, 80, 80), "Select a gang and click Load gang first.")
			return
		end
		local class = string.Trim(wepEntry:GetValue() or "")
		if class == "" then
			chat.AddText(Color(220, 80, 80), "Enter a SWEP class to grant.")
			return
		end
		local _, isSwep = wepType:GetSelected()
		net.Start("Gangs.AdminExclusives.GrantWeapon")
			net.WriteUInt(selectedGangId, 13)
			net.WriteString(class)
			net.WriteBool(isSwep == true)
		net.SendToServer()
		wepEntry:SetText("")
		timer.Simple(0.3, refreshDetails)
	end

	local mdlEntry = vgui.Create("DTextEntry", parent)
	mdlEntry:SetPos(rightX, footerY)
	mdlEntry:SetSize(halfW - grantBtnW - rowGap, 28)
	mdlEntry:SetPlaceholderText("Model path (models/player/...)")

	local grantMdl = vgui.Create("DButton", parent)
	grantMdl:SetPos(rightX + mdlEntry:GetWide() + rowGap, footerY)
	grantMdl:SetSize(grantBtnW, 28)
	grantMdl:SetText("Grant")
	grantMdl.DoClick = function()
		if not selectedGangId then
			chat.AddText(Color(220, 80, 80), "Select a gang and click Load gang first.")
			return
		end
		local mdl = string.Trim(mdlEntry:GetValue() or "")
		if mdl == "" then
			chat.AddText(Color(220, 80, 80), "Enter a model path to grant.")
			return
		end
		net.Start("Gangs.AdminExclusives.GrantModel")
			net.WriteUInt(selectedGangId, 13)
			net.WriteString(mdl)
			net.WriteBool(false)
			net.WriteBool(false)
		net.SendToServer()
		mdlEntry:SetText("")
		timer.Simple(0.3, refreshDetails)
	end

	local refreshBtn = vgui.Create("DButton", parent)
	refreshBtn:SetPos(10, parent:GetTall() - 55)
	refreshBtn:SetSize(120, 30)
	refreshBtn:SetText("Refresh")
	refreshBtn.DoClick = refreshDetails
end

function Gangs.AdminExclusivesUI.Open(gangList)
	closeFrame()

	frame = vgui.Create("dank_ui.frame")
	frame:SetSize(math.Clamp(ScrW() * 0.55, 720, 1100), math.Clamp(ScrH() * 0.65, 480, 800))
	frame:Center()
	frame:SetTitle("Gang Exclusives (Staff)")

	local top = vgui.Create("DPanel", frame)
	top:SetPos(10, 35)
	top:SetSize(frame:GetWide() - 20, 40)
	top.Paint = function() end

	local gangCombo = vgui.Create("DComboBox", top)
	gangCombo:SetPos(0, 5)
	gangCombo:SetSize(top:GetWide() - 130, 28)
	gangCombo:SetValue("Select gang...")

	local sorted = {}
	for id, name in pairs(gangList or {}) do
		table.insert(sorted, { id = tonumber(id), name = name })
	end
	table.sort(sorted, function(a, b) return a.name < b.name end)

	for _, entry in ipairs(sorted) do
		gangCombo:AddChoice(entry.name .. " (#" .. entry.id .. ")", entry.id)
	end

	local details = vgui.Create("DPanel", frame)
	frame.detailsPanel = details
	details:SetPos(10, 80)
	details:SetSize(frame:GetWide() - 20, frame:GetTall() - 90)
	details.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(30, 30, 30, 120))
	end

	local function loadSelected()
		local _, data = gangCombo:GetSelected()
		selectedGangId = data
		if not selectedGangId then return end
		refreshDetails()
	end

	gangCombo.OnSelect = function(_, _, _, data)
		selectedGangId = data
		for _, entry in ipairs(sorted) do
			if entry.id == data then
				selectedGangName = entry.name
				break
			end
		end
		loadSelected()
	end

	local loadBtn = vgui.Create("DButton", top)
	loadBtn:SetPos(top:GetWide() - 120, 5)
	loadBtn:SetSize(120, 28)
	loadBtn:SetText("Load gang")
	loadBtn.DoClick = loadSelected

	local hint = DankUI.CreateLabel(frame, "Grant Workshop SWEPs and playermodels to one gang. Members equip weapons via the gang prestige menu.", "dank_ui.small")
	hint:SetPos(10, frame:GetTall() - 22)
end

net.Receive("Gangs.AdminExclusives.Details", function()
	local gang_id = net.ReadUInt(13)
	local gangName = net.ReadString()
	local weapons = net.ReadTable()
	local models = net.ReadTable()
	if not IsValid(frame) then return end
	local details = frame.detailsPanel
	if not IsValid(details) then return end
	if gang_id != selectedGangId then return end
	selectedGangName = gangName
	buildDetailsPanel(details, weapons, models)
end)

net.Receive("Gangs.AdminExclusives.GangList", function()
	local gangList = net.ReadTable()
	Gangs.AdminExclusivesUI.Open(gangList)
end)

net.Receive("Gangs.Exclusives.SyncCatalog", function()
	local kind = net.ReadUInt(2)
	if kind == 0 then
		Gangs.Exclusives.EnsureStaffCatalog(net.ReadString(), net.ReadBool())
	else
		Gangs.Exclusives.RegisterPlayerModel(net.ReadString())
	end
end)

Gangs.Exclusives = Gangs.Exclusives or {}

function Gangs.Exclusives.TryAutoEquipPendingItems()
	if not Gangs.Exclusives.AutoEquipPending then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if not GetConVar("gang_auto_equip"):GetBool() then
		Gangs.Exclusives.AutoEquipPending = false
		return
	end

	local gang = ply:GetGang()
	local data = gang and Gangs.Cache.GetData(gang)
	if not data or not data.items then return end

	Gangs.Exclusives.AutoEquipPending = false
	for _, item_id in pairs(data.items) do
		if Gangs.Exclusives.IsStaffWeapon(item_id) then
			Gangs.AutoEquipItem("weapon", item_id)
		elseif Gangs.Exclusives.IsStaffSwep(item_id) then
			Gangs.AutoEquipItem("swep", item_id)
		end
	end
end

net.Receive("Gangs.Exclusives.StaffCatalog", function()
	local weapons = net.ReadTable()
	local sweps = net.ReadTable()
	Gangs.Exclusives.StaffWeapons = weapons or {}
	Gangs.Exclusives.StaffSweps = sweps or {}
	for class in pairs(Gangs.Exclusives.StaffWeapons) do
		Gangs.Exclusives.RemoveStaffPollutionFromShop(class, false)
	end
	for class in pairs(Gangs.Exclusives.StaffSweps) do
		Gangs.Exclusives.RemoveStaffPollutionFromShop(class, true)
	end

	Gangs.Exclusives.AutoEquipPending = true
	Gangs.Exclusives.TryAutoEquipPendingItems()
end)

