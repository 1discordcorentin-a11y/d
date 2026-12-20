-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/pharmacy_processor/cl_init.lua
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

	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	cam.Start3D2D(pos + self:GetUp() * 40, Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.09)
		draw.SimpleTextOutlined("Strain mixer", "methFont", 0, -8, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
		draw.SimpleTextOutlined("1 oz plain weed + plant", "methFont", 0, 18, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
	cam.End3D2D()
end

net.Receive("Pharmacy.Processor.Menu", function()
	local ent = net.ReadEntity()
	if !IsValid(ent) then return end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.floor(ScrW() * 0.35), math.floor(ScrH() * 0.7))
	fr:Center()
	fr:SetTitle("Strain mixer")

	local inv = Inventory.GetCache()
	local lim = Inventory.GetLimit(LocalPlayer())
	local haveWeed = 0
	for i = 1, lim do
		local it = Pharmacy.GetInvSlotItem(inv, i)
		if it and Pharmacy.IsPlainWeedOunceItem(it) then
			haveWeed = haveWeed + it:GetAmount()
		end
	end

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, 30)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)

	local header = vgui.Create("DPanel", scroll)
	header:SetTall(62)
	header.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	local lbl = DankUI.CreateLabel(header, "Requires: 1 oz plain weed (class weed) + 1 plant\nYou have: " .. tostring(haveWeed) .. " oz plain weed", "dank_ui.small")
	lbl:SetPos(10, 10)
	header.PerformLayout = function(s)
		lbl:SetWide(s:GetWide() - 20)
		lbl:SetTall(s:GetTall() - 20)
	end
	scroll:AddItem(header)

	if !Pharmacy or !Pharmacy.PlantToStrain or !Pharmacy.StrainVariations then
		local warn = vgui.Create("DPanel", scroll)
		warn:SetTall(44)
		warn.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		local wlbl = DankUI.CreateLabel(warn, "Pharmacy config missing.", "dank_ui.small")
		wlbl:SetPos(10, 12)
		scroll:AddItem(warn)
		return
	end

	-- Build strain -> required plant classes mapping from shared config.
	local strainToPlants = {}
	for plantClass, strainId in pairs(Pharmacy.PlantToStrain) do
		strainToPlants[strainId] = strainToPlants[strainId] or {}
		table.insert(strainToPlants[strainId], plantClass)
	end

	local invPlantCounts = {}
	for i = 1, lim do
		local it = Pharmacy.GetInvSlotItem(inv, i)
		if it and it:GetEntity() == "plant" and it:GetAmount() > 0 then
			local pc = it:GetClass()
			invPlantCounts[pc] = (invPlantCounts[pc] or 0) + it:GetAmount()
		end
	end

	local rows = {}
	for strainId, def in pairs(Pharmacy.StrainVariations) do
		local plants = strainToPlants[strainId] or {}
		local hasPlant = false
		for _, pc in ipairs(plants) do
			if (invPlantCounts[pc] or 0) > 0 then
				hasPlant = true
				break
			end
		end
		table.insert(rows, {
			id = strainId,
			name = def.name or strainId,
			plants = plants,
			hasPlant = hasPlant,
		})
	end

	table.sort(rows, function(a, b) return string.lower(a.name) < string.lower(b.name) end)

	for _, row in ipairs(rows) do
		local plants = row.plants
		local plantNames = {}
		if #plants > 0 then
			for _, plantClass in ipairs(plants) do
				table.insert(plantNames, Inventory and Inventory.ClassToName and Inventory.ClassToName(plantClass) or plantClass)
			end
		end
		local plantLine = #plantNames > 0 and table.concat(plantNames, " / ") or "Unknown plant"
		local canMix = haveWeed >= 1 and row.hasPlant

		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetTall(56)
		pnl.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local title = DankUI.CreateLabel(pnl, row.name, "dank_ui.small")
		title:SetPos(10, 8)

		local sub = DankUI.CreateLabel(pnl, "Plant: " .. plantLine, "dank_ui.small")
		sub:SetPos(10, 28)

		local btn = vgui.Create("DButton", pnl)
		btn:SetSize(90, 36)
		btn:SetPos(pnl:GetWide() - 100, 10)
		btn:SetText("Mix")
		btn:SetEnabled(canMix)
		btn.PerformLayout = function(s)
			s:SetPos(pnl:GetWide() - s:GetWide() - 10, 10)
		end
		btn.DoClick = function()
			net.Start("Pharmacy.Processor.Mix")
				net.WriteEntity(ent)
				net.WriteString(row.id)
			net.SendToServer()
			fr:Close()
		end

		if !canMix then
			btn:SetText(haveWeed < 1 and "Need weed" or "Need plant")
		end

		scroll:AddItem(pnl)
	end
end)

net.Receive("Pharmacy.Processor.Loading", function()
	local state = net.ReadBit()
	if state == 0 then
		if DankUI and DankUI.RemoveLoardingCircle then DankUI.RemoveLoardingCircle() end
	else
		local duration = net.ReadUInt(8)
		if DankUI and DankUI.LoadingCircle then DankUI.LoadingCircle(duration) end
	end
end)

