-- oink.industries
-- lua source: lua/nxshop/cl_item_panel.lua
local PANEL = {}

hook.Add("PreGamemodeLoaded", "NxShop", function()
	surface.CreateFont( "NxshopIcon32", {
		font = NX_ICONFONT,
		size = yscale(32),
	})
end)

local red = Color(0xe5, 0x39, 0x35)
local yello = Color(0xFD, 0xD8, 0x35)
local t = 2
local function crossout(s, w, h)
	surface.SetDrawColor(red)
	surface.DrawRect( 0, (h - 2) / 2, w, 2 )
end

function PANEL:Init()
	self:SetDoubleClickingEnabled(false)
	self:DockPadding(MediumMargin, MediumMargin, MediumMargin, MediumMargin)

	self:SetTall(yscale(48) + MediumMargin * 2)
	self:SetText("")

	self.icon = self:Add("DImage")
	--self.icon:SetImage("nxrp/obama.png")
	self.icon:Dock(LEFT)
	self.icon:SetWide(yscale(48))
	self.icon:DockMargin(0, 0, MediumMargin, 0)

	self.title = self:Add("DLabel")
	self.title:SetFont("DermaNotDefault")
	self.title:Dock(LEFT)

	self.status = self:Add("DLabel")
	self.status:SetFont("NxshopIcon32")
	self.status:SetText("1")
	self.status:Dock(RIGHT)
	self.status:DockMargin(SmallMargin, 0, 0, 0)
	self.status:SetWide(yscale(32))
	self.status:SetVisible(false)

	self.statusText = self:Add("DLabel")
	self.statusText:SetFont("DermaNotDefault")
	self.statusText:SetText("")
	self.statusText:Dock(RIGHT)
	self.statusText:SetWide(0)
	self.statusText:SetTall(0)
	self.statusText:SetVisible(false)

	self.priceDock = self:Add("Panel")
	self.priceDock:SetMouseInputEnabled(false)
	self.priceDock:Dock(RIGHT)
	self.priceDock:SetWide(0)

	self.priceOld = self.priceDock:Add("DLabel")
	self.priceOld:SetFont("DermaNotDefault")
	self.priceOld:SetText("")
	self.priceOld:Dock(TOP)
	self.priceOld:SetWide(0)
	self.priceOld:SetTall(0)
	self.priceOld.PaintOver = crossout

	self.price = self.priceDock:Add("DLabel")
	self.price:SetFont("DermaNotDefault")
	self.price:SetText("")
	self.price:Dock(TOP)
	self.price:SetWide(0)
	self.price:SetTall(0)
end

function PANEL:RefreshPrice(item)
	self.priceManifest = nxshop.priceManifest
	self.priceDock:SetWide(0)
	self.priceOld:SetSize(0, 0)
	self.price:SetSize(0, 0)

	local price, currency, original, oldPriceUntil = nxshop.priceHandler(item)
	self.priceOld.PaintOver = crossout
	self.priceOld:SetTextColor(self.title:GetTextColor())
	self.price:SetTextColor(original and yello or self.title:GetTextColor())

	if original then
		self.priceOld:SetText(nxshop.formatPriceAmount(original, currency))
		self.priceOld:SizeToContents()
	end

	if oldPriceUntil then
		self.priceOld:SetText(nxshop.l.price_increase)
		self.priceOld:SizeToContents()
		self.priceOld.PaintOver = nil
		self.priceOld:SetTextColor(yello)
	end
	
	self.price:SetText(nxshop.formatPriceAmount(price, currency))
	self.price:SizeToContents()
	self.priceDock:SetWide(math.max(self.price:GetWide(), self.priceOld:GetWide()))

	local mtall = self.price:GetTall() + self.priceOld:GetTall()
	local p = self:GetDockPadding()
	local z = ((self:GetTall() - p*2) - mtall)/2
	self.priceDock:DockPadding(0, z, 0, 0)
end

function PANEL:SetItem(item)
	self.item = item
	self.distinctColor = item.class:find("premium")
	self.title:SetText(item.title)
	self.title:SizeToContents()

	if self.distinctColor and not nxshop.hasItem(item.class) then
		self.title:SetTextColor(color_white)
		self.status:SetTextColor(color_white)
	end

	self:RefreshPrice(item)
	self:Refresh()
	self.new = self.item.new


	self:SetPreview(item)
end

function PANEL:Refresh()
	local item = self.item
	if item and (nxshop.hasItem(item.class) or item.unequip) then
		self.price:SetVisible(false)
		self.priceOld:SetVisible(false)
		self.priceDock:SetVisible(false)
		self.status:SetVisible(true)

		local d = nxshop.byClass[item.class]
		if d and d[1] and d[1].expire then
			local item = d[1]
			self.statusText:SetText("" .. nxshop.NiceTime(item.expire - os.time()))
			self.statusText:SetVisible(true)
			self.statusText:SizeToContents()
			self.status:SetText("0")
		end

		if LocalPlayer():GetNWString("nx_wear_" .. (self.item.slot or "")) == (self.item.unequip and "" or self.item.class) then
			self.status:SetTextColor(Color(0, 255, 0))
		else
			self.status:SetTextColor(self.title:GetTextColor())
		end
	end
end

function PANEL:Think()
	local item = self.item and nxshop.Items[self.item.class]
	if item and item ~= self.item then
		self:SetItem(item)
	elseif item and self.priceManifest ~= nxshop.priceManifest then
		self:RefreshPrice(item)
	end

	self:Refresh()
end

function nxshop.SetupHelicopterPreview(panel, interactive)
	local body = panel:GetEntity()
	local rotors = {}

	for _, data in ipairs({
		{"models/military2/air/air_h500_r.mdl", Vector(0, 0, 50)},
		{"models/military2/air/air_h500_sr.mdl", Vector(-185, 3, 13)},
	}) do
		local rotor = ClientsideModel(data[1], RENDERGROUP_OTHER)
		if not IsValid(rotor) then continue end

		rotor:SetNoDraw(true)
		table.insert(rotors, {ent = rotor, pos = data[2]})
	end

	body:CallOnRemove("NxShopHelicopterRotors", function()
		for _, rotor in ipairs(rotors) do
			if IsValid(rotor.ent) then rotor.ent:Remove() end
		end
	end)

	panel.LayoutEntity = function(self, ent)
		local mins, maxs = ent:GetModelBounds()
		local center = (mins + maxs) * .5
		local size = maxs - mins
		local angle = Angle(0, interactive and 90 - math.deg(self.spin) or -45, 0)
		center:Rotate(angle)
		center:Add(ent:GetPos())
		ent:SetAngles(angle)
		self:SetLookAng(nil)
		self:SetLookAt(center)
		self:SetCamPos(center + Vector(math.max(size.x, size.y) + 32, 0, 0))
		self:SetFOV(70)
	end

	panel.PostDrawModel = function(_, ent)
		if ent ~= body then return end

		for _, rotor in ipairs(rotors) do
			if not IsValid(rotor.ent) then continue end

			rotor.ent:SetPos(ent:LocalToWorld(rotor.pos))
			rotor.ent:SetAngles(ent:GetAngles())
			rotor.ent:DrawModel()
		end
	end
end

local function LayoutEntity(self, ent)
	--[[
	local min, max = ent:GetModelBounds()
	local center = (min + max)*0.5
	self:SetLookAt(Vector())
	self:SetFOV(60)
	--self:SetCamPos(Vector(max.x * 4, 0, center.z))
	local r = min:Distance(max)/2
	local dist = r*math.tan(math.rad(60))
	--self:SetCamPos(Vector(-max.y * 0.5, max.y * 2, 64))
	self:SetCamPos(Vector(-1, 1, 0.5):GetNormalized() * dist)]]

	local tab = PositionSpawnIcon(ent, ent:GetPos())
	ent:SetAngles(Angle(0, 180 - RealTime()*64%360, 0))
	self:SetCamPos(tab.origin*(self.item and self.item.icon_distance or 1))
	self:SetFOV( self.item and self.item.icon_fov or tab.fov or 60)
	self:SetLookAng(tab.angles)
end

function PANEL:SetPreview(item)
	if IsValid(self.model) then
		self.model:Remove()
	end

	self.icon:SetVisible(true)

	if item.icon then
		--self.icon:SetMaterial(Material(item.icon, "noclamp smooth"))
		self.icon:SetOnViewMaterial(item.icon, "null")
	elseif item.trail then
		self.icon:SetImage(item.trail)
	elseif item.model then
		self.icon:SetImage("null")
		self.model = self.icon:Add("DModelPanel")
		self.model.item = self.item
		self.model:SetModel(item.model)
		self.model:SetColor(item.color or color_white)
		nxshop.applyHatProperties(self.model.Entity, item)
		self.model:Dock(FILL)
		self.model.LayoutEntity = LayoutEntity
		if item.class == "helicopter" then nxshop.SetupHelicopterPreview(self.model) end
	else
		self.icon:SetVisible(false)
	end
end


local grad = Material("gui/gradient_down")

function PANEL:Paint(w, h)
	if IsValid(self.icon) and self.icon.model and not IsValid(self.icon.Entity) then
		self.icon:SetModel(self.icon.model)
	end

	local col = Color(255, 255, 255, 20)

	if self.item ~= nil and nxshop.spawnedShop.selectedItem == self.item then
		surface.SetDrawColor(Color(0x28, 0x35, 0x93, 200))
		surface.DrawRect(0, 0, w, h)
		col = color_transparent
	end

	if self.Depressed then
		col = Color(255, 255, 255, 5)
	elseif self.Hovered then
		col = Color(255, 255, 255, 40)
	end

	local distinctColor = self.distinctColor and not nxshop.hasItem(self.item.class)

	surface.SetDrawColor(col)
	surface.DrawRect(0, 0, w, h)

	if self.item and distinctColor then
		surface.SetDrawColor(color_black)
		surface.DrawRect(0, 0, w, h)

		surface.SetDrawColor(Color(0xFB, 0xC0, 0x2D))
		surface.SetMaterial(grad)
		surface.DrawTexturedRect(0, 0, w, h)

		surface.DrawOutlinedRect(0, 0, w, h)
		surface.DrawOutlinedRect(1, 1, w-2, h-2)

		if self.Depressed then
			col = Color(0, 0, 0, 200)
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, w, h)
		elseif self.Hovered then
			col = Color(255, 255, 255, 40)
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, w, h)
		end
	end

	if self.new then
		local x, y = self.title:GetPos()
		local w1, h2 = self.title:GetSize()
		local ow, oh = nxui_NewTagSize()
		--nxui_DrawNewTag(x, (h - oh*2 - MediumMargin*2)/2 - 2, distinctColor and color_white or yello)
		nxui_DrawNewTag(x + w1 + SmallMargin, (h - oh)/2, distinctColor and color_white or yello)

		if not distinctColor then
			surface.SetDrawColor(yello)
			surface.DrawRect(0, h - 4, w, 4)
		end
	end
end

function PANEL:DoClick()
	surface.PlaySound("nxserv/tap-resonant.wav")

	if not self.item then return end

	nxshop.spawnedShop:SetItem(self.item)

	if self.item.unequip then
		surface.PlaySound("nxserv/item_hat_pickup_loud.wav")
		RunConsoleCommand("nx_hat", "", self.item.slot)
	end
	--surface.PlaySound("nxserv/tap-resonant.wav")
end

derma.DefineControl("ShopItem", "", PANEL, "DButton")

