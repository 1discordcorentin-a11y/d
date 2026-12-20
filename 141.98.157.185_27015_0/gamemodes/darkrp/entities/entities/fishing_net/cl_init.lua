-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/fishing_net/cl_init.lua
include("shared.lua")

local activeFrame

local function requestWithdraw(ent, slot)
	net.Start("Fishing.Net.Withdraw")
		net.WriteEntity(ent)
		net.WriteUInt(slot, 6)
	net.SendToServer()
end

local function requestToggle(ent)
	net.Start("Fishing.Net.Toggle")
		net.WriteEntity(ent)
	net.SendToServer()
end

local function populateNetFrame(fr, ent, active, canToggleAuto, items)
	fr._fishingNetEnt = ent
	local fw = fr:GetWide()
	local barY = 30
	local barH = 40
	local targetW = 140
	if IsValid(fr._toggleBtn) then
		fr._toggleBtn:SetVisible(canToggleAuto)
		if canToggleAuto then
			fr._toggleBtn:SetText(active and "Stop Fishing" or "Start Fishing")
			fr._toggleBtn:SetSize(fw - targetW, barH)
			fr._toggleBtn:SetPos(0, barY)
		end
	end
	if IsValid(fr._targetBtn) then
		if canToggleAuto then
			fr._targetBtn:SetSize(targetW, barH)
			fr._targetBtn:SetPos(fw - targetW, barY)
		else
			fr._targetBtn:SetSize(fw, barH)
			fr._targetBtn:SetPos(0, barY)
		end
	end

	local scroll = fr._scroll
	if not IsValid(scroll) then return end

	scroll:Reset()

	if #items == 0 then
		local empty = vgui.Create("DPanel")
		empty:SetSize(scroll:GetWide(), 40)
		empty.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local label = DankUI.CreateLabel(empty, "No items stored.", "dank_ui.small")
		label:SetPos(10, 10)
		scroll:AddItem(empty)
		return
	end

	for _, item in ipairs(items) do
		local row = vgui.Create("DPanel")
		local hasTypeLabel = item.typeLabel and item.typeLabel ~= ""
		row:SetSize(scroll:GetWide(), hasTypeLabel and 52 or 45)
		local rarityColor = table.Copy(Inventory.RarityColors[item.rarity] or color_white)
		rarityColor.a = 90
		row.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			draw.RoundedBox(0, 0, 0, 4, h, rarityColor)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local displayName = item.name
		if item.entity == "spawned_weapon" then
			displayName = Inventory.GetWeaponName(item.class) or item.name or item.class
		end

		local label = DankUI.CreateLabel(row, displayName .. " x" .. item.amount, "dank_ui.small")
		label:SetPos(12, hasTypeLabel and 6 or 12)

		if hasTypeLabel then
			local typeLabel = DankUI.CreateLabel(row, "Type: " .. item.typeLabel, "dank_ui.small")
			typeLabel:SetColor(Color(180, 180, 180, 220))
			typeLabel:SetPos(12, label.y + label:GetTall() + 2)
		end

		local withdraw = vgui.Create("DButton", row)
		withdraw:SetSkin("material_dark")
		withdraw:SetSize(100, 30)
		withdraw:SetPos(row:GetWide() - 110, math.max(7, row:GetTall() / 2 - 15))
		withdraw:SetText("Withdraw")
		withdraw.DoClick = function()
			requestWithdraw(ent, item.slot)
		end

		scroll:AddItem(row)
	end
end

local function createNetFrame(ent)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(480, 520)
	fr:Center()
	fr:SetTitle("Auto Fishing Net")
	activeFrame = fr

	local barY = 30
	local barH = 40
	local fw = fr:GetWide()
	local targetW = 140

	local toggle = vgui.Create("DButton", fr)
	toggle:SetSkin("material_dark")
	toggle:SetSize(fw - targetW, barH)
	toggle:SetPos(0, barY)
	toggle:SetText("Start Fishing")
	toggle.DoClick = function()
		requestToggle(ent)
	end
	fr._toggleBtn = toggle

	local targettingBtn = vgui.Create("DButton", fr)
	targettingBtn:SetSkin("material_dark")
	targettingBtn:SetSize(targetW, barH)
	targettingBtn:SetPos(fw - targetW, barY)
	targettingBtn:SetText("Targetting")
	targettingBtn.DoClick = function()
		if Fishing.OpenProgressMenu then
			Fishing.OpenProgressMenu()
		end
	end
	fr._targetBtn = targettingBtn

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 70)
	scroll:SetPos(0, 70)
	fr._scroll = scroll

	return fr
end

net.Receive("Fishing.Net.Inventory", function()
	local ent = net.ReadEntity()
	local active = net.ReadBool()
	local canToggleAuto = net.ReadBool()
	local count = net.ReadUInt(6)
	local items = {}

	for _ = 1, count do
		table.insert(items, {
			slot = net.ReadUInt(6),
			name = net.ReadString(),
			class = net.ReadString(),
			entity = net.ReadString(),
			typeLabel = net.ReadString(),
			amount = net.ReadUInt(8),
			rarity = net.ReadUInt(4),
			model = net.ReadString(),
		})
	end

	if IsValid(activeFrame) and activeFrame._fishingNetEnt == ent then
		populateNetFrame(activeFrame, ent, active, canToggleAuto, items)
		return
	end

	if IsValid(activeFrame) then
		activeFrame:Remove()
		activeFrame = nil
	end

	local fr = createNetFrame(ent)
	populateNetFrame(fr, ent, active, canToggleAuto, items)
end)

local textColor = Color(230, 230, 230, 245)
local mutedColor = Color(180, 180, 180, 220)

function ENT:Draw()
	self:DrawModel()

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 40000 then return end

	local ang = LocalPlayer():EyeAngles()
	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 90)

	local owner = Fishing.Power and Fishing.Power.GetOwner(self)
	local ownerName = IsValid(owner) and owner:Nick() or "Unowned"

	cam.Start3D2D(self:GetPos() + Vector(0, 0, 28), ang, 0.1)
		draw.SimpleText("Auto Fishing Net", "dank_ui.small", 0, 0, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Owner: " .. ownerName, "dank_ui.small", 0, 18, mutedColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

