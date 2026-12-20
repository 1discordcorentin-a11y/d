-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/pharmacy_packager/cl_init.lua
include("shared.lua")

surface.CreateFont("methFont", {
	font = "Arial",
	size = 30,
	weight = 600,
	antialias = true,
})

local green = Color(120, 220, 140, 255)
local dark = Color(25, 25, 25, 100)

function ENT:Draw()
	self:DrawModel()

	local pos = self:GetPos()
	if LocalPlayer():GetPos():DistToSqr(pos) > 300000 then return end

	cam.Start3D2D(pos + self:GetUp() * 30, Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.09)
		draw.SimpleTextOutlined("Packager", "methFont", 0, -8, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
		draw.SimpleTextOutlined("Bag / brick", "methFont", 0, 18, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
	cam.End3D2D()
end

local function countUnpackagedWeedByClass(inv)
	local by = {}
	if !inv then return by end
	local limit = Inventory and Inventory.GetLimit and Inventory.GetLimit(LocalPlayer()) or 64
	for slot = 1, limit do
		local it = inv[slot]
		if it and Pharmacy and Pharmacy.IsUnpackagedWeedClass and Pharmacy.IsUnpackagedWeedClass(it.Class) then
			by[it.Class] = (by[it.Class] or 0) + it:GetAmount()
		end
	end
	return by
end

local function countClass(inv, class)
	if !inv then return 0 end
	local n = 0
	local limit = Inventory and Inventory.GetLimit and Inventory.GetLimit(LocalPlayer()) or 64
	for slot = 1, limit do
		local it = inv[slot]
		if it and it.Class == class then
			n = n + it:GetAmount()
		end
	end
	return n
end

local function sortedWeedOptions(byClass)
	local list = {}
	for class, amount in pairs(byClass) do
		local label = Inventory and Inventory.ClassToName and Inventory.ClassToName(class) or class
		table.insert(list, { class = class, amount = amount, label = label })
	end
	table.sort(list, function(a, b) return a.label < b.label end)
	return list
end

net.Receive("Pharmacy.Packager.Menu", function()
	local ent = net.ReadEntity()
	if !IsValid(ent) then return end

	local plasticName = "Plastic"
	local packName = Inventory and Inventory.ClassToName and Inventory.ClassToName("weed_pack") or "weed_pack"
	local brickName = Inventory and Inventory.ClassToName and Inventory.ClassToName("weed_brick") or "weed_brick"

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.floor(ScrW() * 0.34), math.floor(ScrH() * 0.46))
	fr:Center()
	fr:SetTitle("Packager")

	local inv = Inventory.GetCache()
	local byWeed = countUnpackagedWeedByClass(inv)
	local havePlastic = countClass(inv, "plastic")
	local options = sortedWeedOptions(byWeed)

	local p = vgui.Create("DPanel", fr)
	p:SetPos(10, 40)
	p:SetSize(fr:GetWide() - 20, fr:GetTall() - 50)
	p.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local lbl = DankUI.CreateLabel(p, "Plastic: " .. tostring(havePlastic) .. " - choose which unpackaged weed to use.", "dank_ui.small")
	lbl:SetPos(10, 10)
	lbl:SetWide(p:GetWide() - 20)
	lbl:SetTall(28)
	lbl:SetWrap(true)

	local selectedWeedClass = options[1] and options[1].class or "weed"

	local combo = vgui.Create("DComboBox", p)
	combo:SetPos(10, 44)
	combo:SetSize(p:GetWide() - 20, 28)
	combo:SetFont("dank_ui.small")
	combo:SetSkin("material_dark")
	for _, row in ipairs(options) do
		combo:AddChoice(row.label .. " (" .. tostring(row.amount) .. " oz)", row.class)
	end
	if #options < 1 then
		combo:AddChoice("(No unpackaged weed)", "weed")
		combo:SetEnabled(false)
	end

	local pack = vgui.Create("DButton", p)
	pack:SetPos(10, 82)
	pack:SetSize(p:GetWide() - 20, 40)
	pack:SetText("Pack (1 oz + 1 " .. plasticName .. ") → " .. packName)
	pack:SetSkin("material_dark")

	local brick = vgui.Create("DButton", p)
	brick:SetPos(10, 130)
	brick:SetSize(p:GetWide() - 20, 40)
	brick:SetText("Brick (10 oz + 5 " .. plasticName .. ") → " .. brickName)
	brick:SetSkin("material_dark")

	local function updateButtons()
		local key = selectedWeedClass
		local oz = byWeed[key] or 0
		pack:SetEnabled(#options >= 1 and oz >= 1 and havePlastic >= 1)
		brick:SetEnabled(#options >= 1 and oz >= 10 and havePlastic >= 5)
	end

	combo.OnSelect = function(_, index, text, data)
		selectedWeedClass = data
		updateButtons()
	end

	if #options >= 1 then
		combo:ChooseOptionID(1)
	end
	updateButtons()

	pack.DoClick = function()
		net.Start("Pharmacy.Packager.Action")
			net.WriteEntity(ent)
			net.WriteString("pack")
			net.WriteString(selectedWeedClass)
		net.SendToServer()
		fr:Close()
	end

	brick.DoClick = function()
		net.Start("Pharmacy.Packager.Action")
			net.WriteEntity(ent)
			net.WriteString("brick")
			net.WriteString(selectedWeedClass)
		net.SendToServer()
		fr:Close()
	end
end)

net.Receive("Pharmacy.Packager.Loading", function()
	local state = net.ReadBit()
	if state == 0 then
		if DankUI and DankUI.RemoveLoardingCircle then DankUI.RemoveLoardingCircle() end
	else
		local duration = net.ReadUInt(8)
		if DankUI and DankUI.LoadingCircle then DankUI.LoadingCircle(duration) end
	end
end)

