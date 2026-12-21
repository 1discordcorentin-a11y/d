-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_trader/cl_ui.lua
do -- NPCTraderItem
	local PANEL = {}

	function PANEL:Init()
		self:SetTall(80)
		self:DockPadding(SmallMargin, SmallMargin, SmallMargin, SmallMargin)
		self:DockMargin(0, 0, 0, SmallMargin)

		self.icon = self:Add("ModelImage")
		self.icon:Dock(LEFT)
		self.icon:SetWide(self:GetTall()  - SmallMargin * 2)

		self.image = self:Add("DImage")
		self.image:Dock(LEFT)
		self.image:SetWide(64)
		self.image:SetVisible(false)

		self.button = self:Add("NxButton")
		self.button:Dock(RIGHT)
		self.button:DockMargin(0, 8, 0, 8)
		self.button:SetText(DarkRP.getPhrase("buy"))
		self.button:AutoSize()
		self.button:SetPrimaryMainColors()
		self.button.DoClick = function()
			if self.OnPurchase then self:OnPurchase(self.data.index) end
		end

		self.price = self:Add("DLabel")
		self.price:Dock(RIGHT)
		self.price:DockMargin(MediumMargin, 0, SmallMargin, 0)
		self.price:SetFont("DermaNotDefault")
		self.price:SetContentAlignment(6)

		local description = self:Add("EditablePanel")
		description:Dock(FILL)
		description:DockMargin(MediumMargin, 0, 0, 0)

		self.name = description:Add("DLabel")
		self.name:Dock(TOP)
		self.name:SetTall(32)
		self.name:SetFont("DermaNotDefault")

		self.quota = description:Add("DLabel")
		self.quota:Dock(FILL)
		self.quota:SetWrap(true)
		self.quota:SetFont("DermaNotDefault")
	end

	function PANEL:Set(data)
		self.data = data
		self.name:SetText(data.name)
		self.price:SetText(DarkRP.formatMoney(data.price))
		self.price:SizeToContentsX()

		local item = data.item
		local model = item and item.model
		local material = item and item.icon

		self.icon:SetVisible(model ~= nil and not material)
		self.image:SetVisible(material ~= nil)

		if model and model ~= self.model then
			self.model = model
			self.icon:SetModel(model, 0, "000000000")
		end

		if material and material ~= self.material then
			self.material = material
			self.image:SetMaterial(material)
		end

		self:Think()
	end

	function PANEL:Think()
		local data = self.data
		if not data then return end

		local text
		if not data.available then
			text = DarkRP.getPhrase("npc_trader_unavailable")
		elseif data.remaining <= 0 then
			local wait = math.max(0, math.ceil(data.expiresAt - RealTime()))
			text = DarkRP.getPhrase("npc_trader_wait", string.ToMinutesSeconds(wait))
		else
			text = DarkRP.getPhrase("npc_trader_quota", data.remaining, data.quota.maxstock)
		end

		if self.quota:GetText() ~= text then self.quota:SetText(text) end

		local pl = LocalPlayer()
		self.button:SetDisabled((self.menu and self.menu.pending) or not data.available or data.remaining <= 0
			or not IsValid(pl) or not pl:canAfford(data.price))
	end

	function PANEL:Paint(w, h)
		surface.SetDrawColor(255, 255, 255, 24)
		surface.DrawRect(0, 0, w, h)
	end

	derma.DefineControl("NPCTraderItem", "", PANEL, "EditablePanel")
end

do -- NPCTraderMenu
	local PANEL = {}

	function PANEL:Init()
		self.rows = {}
		self:SetSize(math.min(800, ScrW() - 40), math.min(850, ScrH() - 40))
		self:Center()
		self:AddTitle(DarkRP.getPhrase("npc_trader_title"))

		local hint = self:Add("DLabel")
		hint:Dock(TOP)
		hint:SetFont("DermaNotDefault")
		hint:SetText(DarkRP.getPhrase("npc_trader_hint"))
		hint:SetWrap(true)
		hint:SetAutoStretchVertical(true)
		hint:DockMargin(0, 0, 0, MediumMargin)

		self.scroll = self:Add("DScrollPanel")
		self.scroll:Dock(FILL)
		fixscrollbar(self.scroll)
	end

	function PANEL:Set(npc, items)
		self.npc = npc
		self.pending = false
		self.nextRefresh = RealTime() + 5

		for rowId, row in backipairs(self.rows) do
			if rowId > #items then
				row:Remove()
				table.remove(self.rows, rowId)
			end
		end

		for index, data in ipairs(items) do
			local row = self.rows[index]

			if not IsValid(row) then
				row = self.scroll:Add("NPCTraderItem")
				row:Dock(TOP)
				row.menu = self
				row.OnPurchase = function(_, itemIndex)
					self:RequestPurchase(itemIndex)
				end
				self.rows[index] = row
			end

			row:Set(data)
		end
	end

	function PANEL:RequestPurchase(index)
		if self.pending then return end

		self.pending = index ~= 0
		self.nextRefresh = RealTime() + 2

		if index == 0 then
			if self.OnRefresh then self:OnRefresh() end
		else
			if self.OnPurchase then self:OnPurchase(index) end
		end
	end

	function PANEL:Think()
		if not self.npc then return end

		local pl = LocalPlayer()

		if not IsValid(self.npc) or not IsValid(pl) or not pl:Alive()
			or pl:GetPos():DistToSqr(self.npc:GetPos()) > 200 ^ 2 then
			self:Remove()
			return
		end

		if RealTime() >= self.nextRefresh then
			self.pending = false
			self:RequestPurchase(0)
		end
	end

	derma.DefineControl("NPCTraderMenu", "", PANEL, "NxGenericFrame")
end

