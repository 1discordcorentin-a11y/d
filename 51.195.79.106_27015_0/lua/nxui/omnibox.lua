-- oink.industries
-- lua source: lua/nxui/omnibox.lua
return function(style)
	local PANEL = {}

	function PANEL:Init()
		self.DropButton:Hide()
		local input = nxui.CreateTextEntry(self)
		self.Input = input
		input:SetPlaceholderText("Search...")

		local onGetFocus, onLoseFocus, onKeyCodeTyped = input.OnGetFocus, input.OnLoseFocus, input.OnKeyCodeTyped
		input.OnGetFocus = function(entry)
			onGetFocus(entry)
			if self:IsMenuOpen() then return end
			-- DTextEntry also calls OnGetFocus from OnMousePressed, before native focus settles.
			timer.Simple(0, function()
				if not IsValid(self) or not IsValid(entry) or not entry:HasFocus() or self:IsMenuOpen() then return end
				entry:SelectAllText(true)
				self:OpenMenu("")
			end)
		end
		input.OnLoseFocus = function(entry)
			onLoseFocus(entry)
			local menu = self.Menu
			timer.Simple(0, function()
				if not IsValid(self) or not IsValid(entry) or self.Menu ~= menu or entry:HasFocus() then return end
				local hovered = vgui.GetHoveredPanel()
				if IsValid(menu) and (hovered == menu or menu:IsOurChild(hovered)) then return end
				self:CloseMenu()
			end)
		end
		input.OnChange = function(entry) self:OpenMenu(entry:GetText()) end
		input.OnKeyCodeTyped = function(entry, key)
			if key == KEY_ENTER or key == KEY_PAD_ENTER then
				if self:IsMenuOpen() and self.firstMatch then self:ChooseOptionID(self.firstMatch) end
				return
			end

			if key == KEY_ESCAPE and self:IsMenuOpen() then
				esc.PreventGameMenu()
				self:CloseMenu()
				return
			end

			return onKeyCodeTyped(entry, key)
		end
	end

	function PANEL:Paint() end

	function PANEL:SetValue(text)
		self.committedText = text or ""
		self.Input:SetText(self.committedText)
	end

	function PANEL:GetValue()
		return self.committedText or ""
	end

	function PANEL:ChooseOption(text, index)
		if not self:IsEnabled() then return end
		self.selected = index
		self.committedText = text
		self:CloseMenu()
		self.Input:SetCaretPos(utf8.len(text) or #text)
		self:OnSelect(index, text, self:GetOptionData(index))
	end

	function PANEL:CloseMenu()
		local menu = self.Menu
		self.Menu, self.firstMatch = nil, nil
		if IsValid(menu) then menu:Remove() end
		if IsValid(self.Input) then self.Input:SetText(self:GetValue()) end
	end

	local function highlight(option, text, folded, query)
		local matches, cursor = {}, 1
		while true do
			local first, last = folded:find(query, cursor, true)
			if not first then break end
			-- Lowercasing can change byte lengths, so map the match back by character position.
			local startByte = utf8.offset(text, utf8.len(folded:sub(1, first - 1)) + 1)
			local endByte = utf8.offset(text, utf8.len(folded:sub(1, last)) + 1) or #text + 1
			matches[#matches + 1] = {text:sub(1, startByte - 1), text:sub(startByte, endByte - 1)}
			cursor = last + 1
		end

		if #matches == 0 then return end
		function option:Paint(w, h)
			DMenuOption.Paint(self, w, h)
			surface.SetFont(self:GetFont())
			surface.SetDrawColor(style.inputSelection)
			local inset = self:GetTextInset()
			for _, match in ipairs(matches) do
				local width, height = surface.GetTextSize(match[2])
				surface.DrawRect(inset + surface.GetTextSize(match[1]), math.floor((h - height) / 2), width, height)
			end
		end
	end

	function PANEL:OpenMenu(text)
		if not self:IsEnabled() then return end
		local lower = string.utf8lower
		local query = lower(string.Trim(text or ""))
		local menu = self.Menu
		local opening = not self:IsMenuOpen()
		if opening then
			local parent = self:GetParent()
			while IsValid(parent) and not parent:IsModal() do parent = parent:GetParent() end
			-- As in DTextEntry autocomplete, clicking a result must not blur the input before selection.
			menu = vgui.Create("DMenu", IsValid(parent) and parent or self.Input)
			menu:SetDrawOnTop(false)
			self.Menu = menu
			menu.OnRemove = function(removed)
				if not IsValid(self) or self.Menu ~= removed then return end
				self.Menu = nil
				self:CloseMenu()
			end
			menu.Think = function()
				local owner = self
				while IsValid(owner) and owner ~= vgui.GetWorldPanel() do
					if not owner:IsVisible() or not self:IsEnabled() then self:CloseMenu() return end
					owner = owner:GetParent()
				end
				-- The owner can rise above this popup without changing keyboard focus.
				if self.Input:HasFocus() then menu:MoveToFront() end
			end
		else
			for _, option in ipairs(menu:GetCanvas():GetChildren()) do
				option:Hide()
				option:SetParent(nil)
				option:Remove()
			end
			menu:GetVBar():SetScroll(0)
		end
		self.firstMatch = nil

		for index, label in ipairs(self.Choices) do
			local folded, data = lower(label), self:GetOptionData(index)
			if folded:find(query, 1, true) or type(data) == "string" and lower(data):find(query, 1, true) then
				local option = menu:AddOption(label, function() self:ChooseOptionID(index) end)
				if query ~= "" then highlight(option, label, folded, query) end
				self.firstMatch = self.firstMatch or index
			end
		end

		if not self.firstMatch then menu:AddOption(self.NoResultsText or "No results"):SetEnabled(false) end
		if opening then
			local focused = self.Input:HasFocus()
			self:OnMenuOpened(menu)
			if focused and not self.Input:HasFocus() then self.Input:RequestFocus() end
			menu:MoveToFront()
		else
			nxui.StyleMenu(menu)
			local x, y = menu:GetPos()
			local parent = menu:GetParent()
			local width, height = ScrW(), ScrH()
			if IsValid(parent) and parent:IsModal() then width, height = parent:GetSize() end
			menu:SetPos(math.Clamp(x, 1, math.max(1, width - menu:GetWide())),
				math.Clamp(y, 1, math.max(1, height - menu:GetTall())))
		end
	end

	function PANEL:OnRemove()
		self:CloseMenu()
	end

	derma.DefineControl("NxOmnibox", "Searchable combo box", PANEL, "NxComboBox")
end

