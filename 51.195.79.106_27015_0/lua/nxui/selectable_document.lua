-- oink.industries
-- lua source: lua/nxui/selectable_document.lua
return function(style)
	local DermaMenu = style.dermaMenu

	local documents = nxui.SelectableDocuments or {}
	nxui.SelectableDocuments = documents

	hook.Add("PlayerBindPress", "NxUI.DocumentCopy", function(_, bind, pressed)
		if not pressed or bind ~= "+menu_context" or not input.IsControlDown() then return end

		for _, document in ipairs(documents) do
			if IsValid(document) and document:IsTextVisible(document) then return true end
		end
	end)

	hook.Add("CreateMove", "NxUI.DocumentInput", function(cmd)
		for documentId, document in backipairs(documents) do
			if not IsValid(document) then
				table.remove(documents, documentId)
			elseif document:IsTextVisible(document) then
				cmd:RemoveKey(IN_DUCK)
				return
			end
		end
	end)

	local entities = {
		amp = "&", lt = "<", gt = ">", quot = '"', apos = "'", nbsp = " ",
		mdash = utf8.char(8212), ndash = utf8.char(8211), hellip = utf8.char(8230),
	}

	function nxui.DocumentPlainText(text, keepSpace)
		text = text:gsub("\r\n", "\n")
		text = text:gsub('<spoiler%s+title="(.-)"[^>]*>', "\n%1\n")
		text = text:gsub("<li[^>]*>", "\n- ")
		text = text:gsub("<br%s*/?>", "\n")
		text = text:gsub("</p>", "\n"):gsub("</[ou]l>", "\n"):gsub("</h%d>", "\n")
		text = text:gsub("<[^>]*>", "")
		text = text:gsub("&#(x?[%da-fA-F]+);", function(code)
			local number = code:sub(1, 1) == "x" and tonumber(code:sub(2), 16) or tonumber(code)
			if not number or number < 1 or number > 0x10FFFF or number >= 0xD800 and number <= 0xDFFF then return "" end
			return utf8.char(number)
		end)
		text = text:gsub("&(%a+);", entities)
		text = text:gsub("[ \t]+\n", "\n"):gsub("\n[ \t]+", "\n"):gsub("\n\n\n+", "\n\n")
		return keepSpace and text or string.Trim(text)
	end

	do -- NxDocumentText
		local PANEL = {}

		function PANEL:SetText(text, refs, font, color)
			self.spans = {}
			self.font = font or "NxBody"
			self.color = color
			local position = 1

			while position <= #text do
				local first, last, reference, caption = text:find('<ref%s+to="(.-)"[^>]*>(.-)</ref>', position)
				local before = nxui.DocumentPlainText(text:sub(position, first and first - 1 or #text), true)
				if position == 1 then before = before:gsub("^%s+", "") end
				table.insert(self.spans, {text = before})
				if not first then break end

				local description = refs and refs[reference]
				table.insert(self.spans, {
					text = nxui.DocumentPlainText(caption, true),
					tooltip = isstring(description) and nxui.DocumentPlainText(description) or nil,
				})
				position = last + 1
			end

			self.layoutWidth = nil
			self:InvalidateLayout()
		end

		function PANEL:Think()
			local w = self:GetWide()
			if not self.spans or self.layoutWidth == w or w <= 0 then return end
			self.layoutWidth = w
			for _, child in ipairs(self:GetChildren()) do child:Remove() end

			surface.SetFont(self.font)
			local spaceWidth, lineHeight = surface.GetTextSize(" ")
			local x, y = 0, 0
			local runs = {}
			local pendingSpace = ""
			self.selectionText = ""
			self.lineHeight = lineHeight

			local function addWord(word, tooltip, space)
				local _, newlines = space:gsub("\n", "")
				local separator = newlines > 0 and string.rep("\n", newlines)
					or space ~= "" and #self.selectionText > 0 and " " or ""
				local textStart = #self.selectionText + #separator
				self.selectionText = self.selectionText .. separator .. word

				if newlines > 0 then
					x = 0
					y = y + lineHeight * newlines
				end

				local gap = newlines == 0 and x > 0 and space ~= "" and spaceWidth or 0
				local wordWidth = surface.GetTextSize(word)

				if x > 0 and x + gap + wordWidth > w then
					x = 0
					y = y + lineHeight
					gap = 0
				end

				x = x + gap
				local previous = runs[#runs]

				if previous and previous.y == y and previous.tooltip == tooltip then
					previous.text = previous.text .. (gap > 0 and " " or "") .. word
					previous.width = x + wordWidth - previous.x
				else
					table.insert(runs, {text = word, tooltip = tooltip, x = x, y = y, width = wordWidth, textStart = textStart})
				end

				x = x + wordWidth
			end

			for _, span in ipairs(self.spans) do
				for space, word in span.text:gmatch("(%s*)(%S+)") do
					space = pendingSpace .. space
					pendingSpace = ""

					if surface.GetTextSize(word) <= w then
						addWord(word, span.tooltip, space)
					else
						for _, codepoint in utf8.codes(word) do
							addWord(utf8.char(codepoint), span.tooltip, space)
							space = ""
						end
					end
				end

				pendingSpace = pendingSpace .. (span.text:match("%s*$") or "")
			end

			for _, run in ipairs(runs) do
				local label = self:Add("NxLabel")
				label:SetFont(self.font)
				label:SetText(run.text)
				if self.color then label:SetTextColor(self.color) end
				label:SetPos(run.x, run.y)
				label:SetSize(math.ceil(run.width) + 1, lineHeight)
				label:SetMouseInputEnabled(true)
				label:SetCursor("beam")
				label.OnMousePressed = function(_, code) self:OnMousePressed(code) end
				label.Paint = function()
					if not IsValid(self.selectionOwner) then return end
					local first, last = self.selectionOwner:GetSelection(self)
					if not first then return end
					first = math.max(first, run.textStart)
					last = math.min(last, run.textStart + #run.text)
					if first >= last then return end

					surface.SetFont(self.font)
					local left = surface.GetTextSize(run.text:sub(1, first - run.textStart))
					local right = surface.GetTextSize(run.text:sub(1, last - run.textStart))
					surface.SetDrawColor(53, 151, 255, 150)
					surface.DrawRect(left, 0, right - left, lineHeight)
				end

				if run.tooltip then
					label:SetTooltip(run.tooltip)
					label:SetTooltipPanelOverride("NxTooltip")
					label:SetTooltipDelay(0)
					label.PaintOver = function(_, width, height)
						surface.SetDrawColor(168, 183, 203, 180)
						for dot = 0, width - 2, 4 do surface.DrawRect(dot, height - 1, 2, 1) end
					end
				end
			end

			self.runs = runs
			self:SetTall(math.max(lineHeight, y + lineHeight))
		end

		function PANEL:OnMousePressed(code)
			if not IsValid(self.selectionOwner) then return end

			if code == MOUSE_LEFT then
				self.selectionOwner:StartSelection(self)
			elseif code == MOUSE_RIGHT then
				self.selectionOwner:OpenContextMenu()
			end
		end

		function PANEL:GetTextPosition(screenX, screenY)
			local x, y = self:ScreenToLocal(screenX, screenY)
			local nearest, distance

			for _, run in ipairs(self.runs or {}) do
				local vertical = math.max(run.y - y, y - run.y - self.lineHeight + 1, 0)
				local horizontal = math.max(run.x - x, x - run.x - run.width, 0)
				local candidate = vertical * (self:GetWide() + 1) + horizontal

				if not distance or candidate < distance then
					nearest, distance = run, candidate
				end
			end

			if not nearest then return 0 end
			if y < nearest.y then return nearest.textStart end
			if y >= nearest.y + self.lineHeight then return nearest.textStart + #nearest.text end

			surface.SetFont(self.font)
			local previousWidth = 0

			for byteOffset, codepoint in utf8.codes(nearest.text) do
				local lastByte = byteOffset + #utf8.char(codepoint) - 1
				local width = surface.GetTextSize(nearest.text:sub(1, lastByte))
				if x - nearest.x < (previousWidth + width) / 2 then return nearest.textStart + byteOffset - 1 end
				previousWidth = width
			end

			return nearest.textStart + #nearest.text
		end

		function PANEL:GetWordRange(offset)
			local text = self.selectionText or ""
			offset = math.max(0, math.min(offset, #text))
			local first

			for byteOffset, codepoint in utf8.codes(text) do
				if codepoint >= 128 or utf8.char(codepoint):match("%w") then
					first = first or byteOffset - 1
				elseif first then
					local last = byteOffset - 1
					if offset >= first and offset <= last then return first, last end
					first = nil
				end
			end

			if first and offset >= first then return first, #text end
			return offset, offset
		end

		function PANEL:GetParagraphRange(offset)
			local text = self.selectionText or ""
			offset = math.max(0, math.min(offset, #text))
			local first = 0

			while true do
				local newline = text:find("\n", first + 1, true)
				if not newline or offset < newline then return first, newline and newline - 1 or #text end
				first = newline
			end
		end

		derma.DefineControl("NxDocumentText", "", PANEL, "EditablePanel")
	end

	do -- NxDocumentContent
		local PANEL = {}

		function PANEL:PerformLayout()
			self:SizeToChildren(false, true)
		end

		derma.DefineControl("NxDocumentContent", "", PANEL, "EditablePanel")
	end

	do -- NxSelectableDocument
		local documentPanel = {}

		function documentPanel:Init()
			table.insert(documents, self)
			self.textNodes = {}
			self.scroll = self:Add("NxScrollPanel")
			self.scroll.OnMousePressed = function(_, code)
				if code == MOUSE_RIGHT then self:OpenContextMenu() end
			end
			self.scroll:GetCanvas().OnMousePressed = self.scroll.OnMousePressed
		end

		function documentPanel:PerformLayout(w, h)
			self.scroll:SetPos(0, 0)
			self.scroll:SetSize(w, h)
			self.scroll:GetCanvas():DockPadding(0, 0, MediumMargin, LargeMargin)
		end

		function documentPanel:Think()
			-- These windows keep keyboard input disabled so their normal binds still work.
			if self.selectionStart and self:IsTextVisible(self) then
				local focus = vgui.GetKeyboardFocus()
				local parent = self

				while IsValid(parent) and parent ~= focus do parent = parent:GetParent() end

				local copyPressed = input.IsControlDown() and input.IsKeyDown(KEY_C)
				if copyPressed and not self.copyPressed and (not IsValid(focus) or IsValid(parent)) then self:OnKeyCodeTyped(KEY_C) end
				self.copyPressed = copyPressed
			else
				self.copyPressed = false
			end

			if not self.dragging then return end

			if not self:IsTextVisible(self) then
				self.dragging = false
				self:MouseCapture(false)
				return
			end

			local x, y = gui.MousePos()
			local _, scrollY = self.scroll:ScreenToLocal(x, y)
			local direction = scrollY < 0 and -1 or scrollY > self.scroll:GetTall() and 1 or 0
			local bar = self.scroll:GetVBar()
			if direction ~= 0 then bar:SetScroll(bar:GetScroll() + direction * FrameTime() * yscale(600)) end

			local nearest, distance

			for _, node in ipairs(self.textNodes) do
				if self:IsTextVisible(node) then
					local _, nodeY = node:LocalToScreen(0, 0)
					local candidate = math.max(nodeY - y, y - nodeY - node:GetTall(), 0)

					if not distance or candidate < distance then
						nearest, distance = node, candidate
					end
				end
			end

			if nearest then self.selectionEnd = {node = nearest, offset = nearest:GetTextPosition(x, y)} end
		end

		function documentPanel:IsTextVisible(node)
			if not IsValid(node) then return false end
			local parent = node

			while IsValid(parent) do
				if not parent:IsVisible() then return false end
				parent = parent:GetParent()
			end

			return true
		end

		function documentPanel:RegisterText(node)
			table.insert(self.textNodes, node)
			node.selectionOwner = self
			node.selectionOrder = #self.textNodes
		end

		function documentPanel:ClearText()
			if IsValid(self.contextMenu) then self.contextMenu:Remove() end
			self.lastClick = nil
			self.dragging = false
			self:MouseCapture(false)
			self.selectionStart, self.selectionEnd = nil, nil
			self.textNodes = {}
			self.scroll:Clear()
		end

		function documentPanel:StartSelection(node)
			local x, y = gui.MousePos()
			local now = SysTime()
			local previous = self.lastClick
			local count = 1

			if previous and previous.node == node and now - previous.time <= .3
				and (x - previous.x) ^ 2 + (y - previous.y) ^ 2 <= yscale(4) ^ 2 then
				count = previous.count % 3 + 1
			end

			self.lastClick = {node = node, time = now, x = x, y = y, count = count}
			local offset = node:GetTextPosition(x, y)
			self.selectionStart = {node = node, offset = offset}
			self.selectionEnd = self.selectionStart

			if count > 1 then
				local first, last

				if count == 2 then
					first, last = node:GetWordRange(offset)
				else
					first, last = node:GetParagraphRange(offset)
				end

				self.selectionStart = {node = node, offset = first}
				self.selectionEnd = {node = node, offset = last}
			end

			self.dragging = count == 1
			self:SetKeyboardInputEnabled(true)
			self:RequestFocus()
			self:MouseCapture(self.dragging)
		end

		function documentPanel:OnMouseReleased(code)
			if code ~= MOUSE_LEFT then return end
			self:Think()
			self.dragging = false
			self:MouseCapture(false)
		end

		function documentPanel:GetSelection(node)
			local first, last = self.selectionStart, self.selectionEnd
			if not first or not last or not IsValid(first.node) or not IsValid(last.node) then return end
			if not self:IsTextVisible(first.node) or not self:IsTextVisible(last.node) then return end

			if first.node.selectionOrder > last.node.selectionOrder
				or first.node == last.node and first.offset > last.offset then
				first, last = last, first
			end

			if node.selectionOrder < first.node.selectionOrder or node.selectionOrder > last.node.selectionOrder then return end
			return node == first.node and first.offset or 0, node == last.node and last.offset or #(node.selectionText or "")
		end

		function documentPanel:GetSelectedText()
			local fragments = {}

			for _, node in ipairs(self.textNodes) do
				if self:IsTextVisible(node) then
					local first, last = self:GetSelection(node)
					if first and first < last then table.insert(fragments, node.selectionText:sub(first + 1, last)) end
				end
			end

			return table.concat(fragments, "\n")
		end

		function documentPanel:SelectAllText()
			local first, last

			for _, node in ipairs(self.textNodes) do
				if self:IsTextVisible(node) and node.selectionText and node.selectionText ~= "" then
					first = first or node
					last = node
				end
			end

			self.selectionStart = first and {node = first, offset = 0} or nil
			self.selectionEnd = last and {node = last, offset = #last.selectionText} or nil
		end

		function documentPanel:OpenContextMenu()
			if IsValid(self.contextMenu) then self.contextMenu:Remove() end
			local menu = DermaMenu()
			self.contextMenu = menu
			menu:AddOption(DarkRP and DarkRP.getPhrase("document_copy") or Translate("chat.context.text.copy"), function()
				if not IsValid(self) or not self:IsTextVisible(self) then return end
				local text = self:GetSelectedText()
				if text ~= "" then SetClipboardText(text) end
			end):SetEnabled(self:GetSelectedText() ~= "")
			menu:AddOption(DarkRP and DarkRP.getPhrase("document_select_all") or Translate("chat.context.text.all"), function()
				if IsValid(self) and self:IsTextVisible(self) then self:SelectAllText() end
			end)

			if isfunction(nxui.PrintDocument) then
				local title = DarkRP and DarkRP.getPhrase("document_print") or Translate("ui.print")
				menu:AddOption(title, function()
					if not IsValid(self) or not self:IsTextVisible(self) or not isfunction(nxui.PrintDocument) then return end
					local text = self:GetSelectedText()
					if text ~= "" then nxui.PrintDocument(text) end
				end):SetEnabled(self:GetSelectedText() ~= "")
			end

			menu:Open()
		end

		function documentPanel:OnRemove()
			if IsValid(self.contextMenu) then self.contextMenu:Remove() end
		end

		function documentPanel:OnKeyCodeTyped(code)
			if code ~= KEY_C or not input.IsControlDown() then return end
			self.copyPressed = true
			local text = self:GetSelectedText()
			if text ~= "" then SetClipboardText(text) end
		end

		function documentPanel:AddText(text, font, bright, parent)
			local label = (parent or self.scroll):Add("NxDocumentText")
			label:Dock(TOP)
			label:DockMargin(0, 0, 0, MediumMargin)
			label:SetText(text, self.data and self.data.refs, font, bright and color_white or nil)
			self:RegisterText(label)
			return label
		end

		function documentPanel:AddNumberedRow(numberId, font, color)
			local row = self.scroll:Add("NxDocumentContent")
			row.OnMousePressed = self.scroll.OnMousePressed
			row:Dock(TOP)
			row:DockPadding(yscale(32), 0, 0, 0)
			row:DockMargin(0, 0, 0, MediumMargin)

			local number = row:Add("NxLabel")
			number:SetFont(font or "NxBody")
			if color then number:SetTextColor(color) end
			number:SetText(numberId .. ".")
			number:SetContentAlignment(6)
			surface.SetFont(font or "NxBody")
			local _, numberHeight = surface.GetTextSize(numberId .. ".")
			number:SetSize(yscale(26), numberHeight)
			return row
		end

		derma.DefineControl("NxSelectableDocument", "", documentPanel, "EditablePanel")
	end
end

