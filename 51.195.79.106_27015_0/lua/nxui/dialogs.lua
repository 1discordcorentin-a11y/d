-- oink.industries
-- lua source: lua/nxui/dialogs.lua
return function(style)
	local mutedColor = style.mutedColor

	do -- NxDialogBase
		local PANEL = {}

		function PANEL:Init()
			self.backButtonDocking:SetVisible(false)
			self.title = self:AddTitle("Dialog")

			self.warndock = self:Add("NxWarning")
			self.warndock:Dock(TOP)
			self.warn = self.warndock:Add("NxLabel")
			self.warn:Dock(TOP)
			self.warn:SetFont("DermaNotDefault")
			self.warn:SetText("Warning\ntest")
			self.warn:SizeToContents()
			self.warndock:InvalidateLayout(true)
			self.warndock:SizeToChildren(false, true)
			self.warndock:SetVisible(false)

			self.label = self:Add("NxLabel")
			self.label:SetFont("DermaNotDefault")
			self.label:Dock(TOP)
			self.label:DockMargin(0, MediumMargin, 0, LargeMargin)
			self.label:SetText("Label")
			self.label:SizeToContents()
		end

		function PANEL:Set(strTitle, strText, ...)
			self.title:SetText(strTitle or "")
			self.title:SizeToContents()
			self.label:SetText(strText or "")
			self.label:SizeToContents()

			self.title:SetVisible(self.title:GetText() ~= "")
			self.Header:SetVisible(self.title:IsVisible())
			self.label:SetVisible(self.label:GetText() ~= "")

			local ButtonPanel = self:Add("EditablePanel")
			self.ButtonPanel = ButtonPanel
			ButtonPanel:SetTall(yscale(32))
			ButtonPanel:Dock(TOP)

			for k = 1, 8, 2 do
				local Text = select(k, ...)
				if Text == nil then break end

				local Func = select(k + 1, ...) or function() end

				local Button = ButtonPanel:Add("NxButton")
				Button:SetText(Text)

				local confirmingButton = tokeys{
					"OK",
					DarkRP and DarkRP.getPhrase("yes"),
					DarkRP and DarkRP.getPhrase("ok"),
					Translate("ui.yes"),
				}

				if confirmingButton[Text] then
					Button:SetPrimaryMainColors()
				end

				Button:AutoSize()
				Button.DoClick = function()
					self:Remove()
					Func()
				end
				Button:Dock(LEFT)
				Button:DockMargin(0, 0, MediumMargin, 0)
			end

			self:SetWide(LargeMargin*2 + math.max(self.title:GetWide(), self.label:GetWide()))
			self.minWide = self:GetWide()
			--self:SetTall(LargeMargin + self.title:GetTall() + MediumMargin + MediumMargin + self.label:GetTall() + LargeMargin + yscale(32) + LargeMargin)
			self:InvalidateLayout(true)
			self:SizeToChildren(false, true)
			self:Center()
		end

		function PANEL:SetWarning(text)
			self.warndock:SetVisible(true)
			self.warn:SetText(text)
			self.warn:SizeToContents()
			local left, _, right = self.warndock:GetDockPadding()
			self.minWide = math.max(self:GetWide(), self.minWide or 0,
				self.warn:GetWide() + left + right + LargeMargin * 2)
			self:SetWide(self.minWide)
			self.warndock:InvalidateLayout(true)
			self.warndock:SizeToChildren(false, true)

			self:InvalidateLayout(true)
			self:SizeToChildren(false, true)
			self:Center()
		end

		function PANEL:OnBackPress()
			if self.cancelfunc then
				self.cancelfunc()
			end

			return false
		end

		derma.DefineControl("NxDialogBase", "", PANEL, "NxGenericFrame")
	end

	do -- NxDialogString
		local PANEL = {}

		function PANEL:Set(title, text, okfunc, value, cancelfunc, oktext, canceltext)
			self.title:SetText(title or "")
			self.title:SizeToContents()
			self.label:SetText(text or "")
			self.label:SizeToContents()

			self.okfunc = okfunc
			self.cancelfunc = cancelfunc

			self.textentry, self.antinazi = nxui.CreateTextEntry(self)
			self.antinazi:Dock(TOP)
			self.antinazi:SetTall(yscale(40))
			self.antinazi:DockMargin(0, 0, 0, LargeMargin)

			self.textentry:SetText(value or "")
			self.textentry:SetDrawLanguageID(false)
			function self.textentry.OnEnter()
				if okfunc then
					okfunc(self.textentry:GetValue())
				end
				self:Remove()
			end
			self.textentry:RequestFocus()
			self.textentry:SelectAllText(true)
			function self.textentry.OnTextChanged()
				self:updateMaxChars()
				self:UpdateEntryLayout()
			end

			self.maxchars = self:Add("NxLabel")
			self.maxchars:SetVisible(false)
			self.maxchars:Dock(TOP)
			self.maxchars:SetFont("NxBody")
			self.maxchars:SetText("0 / 100")
			self.maxchars:SetContentAlignment(6)
			self.maxchars:SizeToContents()

			self.pricedock = self:Add("EditablePanel")
			self.pricedock:SetVisible(false)
			self.pricedock:SetTall(yscale(32))
			self.pricedock:Dock(TOP)
			self.pricedock:DockMargin(0, 0, 0, LargeMargin)

			self.symbol = self.pricedock:Add("DLabel")
			self.symbol:Dock(LEFT)
			self.symbol:SetFont("DermaNotLargeIcon")
			self.symbol:SetText("2")
			self.symbol:SetWide(yscale(32))
			self.symbol:DockMargin(0, 0, SmallMargin, 0)

			self.price = self.pricedock:Add("DLabel")
			self.price:Dock(LEFT)
			self.price:SetFont("DermaNotLarge")
			self.price:SetText("35")
			self.price:SizeToContents()

			local footer = self:Add("EditablePanel")
			footer:Dock(TOP)
			footer:SetTall(yscale(32))

			local okbutton = footer:Add("NxButton")
			okbutton:Dock(LEFT)
			okbutton:DockMargin(0, 0, MediumMargin, 0)
			okbutton:SetText(oktext or "OK")
			okbutton:SetPrimaryMainColors()
			okbutton:SizeToContents()
			okbutton:AutoSize()
			function okbutton.DoClick()
				if okfunc then
					okfunc(self.textentry:GetValue())
				end
				self:Remove()
			end

			local cancelbutton = footer:Add("NxButton")
			cancelbutton:Dock(LEFT)
			cancelbutton:SetText(canceltext or (DarkRP and DarkRP.getPhrase("cancel") or Translate("ui.cancel")))
			cancelbutton:SizeToContents()
			cancelbutton:AutoSize()
			function cancelbutton.DoClick()
				if cancelfunc then
					cancelfunc(self.textentry:GetValue())
				end
				self:Remove()
			end

			self:SetWide(math.max(400, math.max(self.title:GetWide(), self.label:GetWide()) + LargeMargin * 2))
			self:InvalidateLayout(true)
			self:SizeToChildren(false, true)

			self.minWide = self:GetWide()
			self:Center()
			self.entryLayoutReady = true
			self:UpdateEntryLayout()
		end

		function PANEL:UpdateEntryLayout()
			if not self.entryLayoutReady or self.entryExpanded then return end

			local text = self.textentry:GetText()
			local left, _, right = self.antinazi:GetDockPadding()
			local frameLeft, _, frameRight = self:GetDockPadding()
			local available = self:GetWide() - frameLeft - frameRight - left - right - 4
			surface.SetFont(self.textentry:GetFont())
			if not text:find("\n", 1, true) and surface.GetTextSize(text) <= available then return end

			self.entryExpanded = true
			local caret = self.textentry:GetCaretPos()
			self.textentry:SetMultiline(true)
			local onKeyCodeTyped = self.textentry.OnKeyCodeTyped
			function self.textentry:OnKeyCodeTyped(code)
				if code == KEY_ENTER or code == KEY_PAD_ENTER then
					self:OnEnter(self:GetText())
					return
				end

				return onKeyCodeTyped(self, code)
			end

			if self.textentry:GetCaretPos() ~= caret then self.textentry:SetCaretPos(caret) end

			local _, y = self:GetPos()
			local space = ScrH() - LargeMargin - y - self:GetTall() + self.antinazi:GetTall()
			self.antinazi:SetTall(math.min(yscale(120), math.max(yscale(40), space)))
			self.antinazi:InvalidateLayout(true)
			self:InvalidateLayout(true)
			self:SizeToChildren(false, true)
		end

		function PANEL:SetPrice(tsymbol, tprice)
			self.pricedock:SetVisible(true)
			self.symbol:SetText(tsymbol)
			self.price:SetText("x " .. tprice)
			self.price:SizeToContents()

			self:InvalidateLayout(true)
			self:SizeToChildren(false, true)
			self:Center()
		end

		function PANEL:updateMaxChars()
			if not self.maxCharacters then return end
			local fail, len = string.BadLen(self.textentry:GetValue(), 0, self.maxCharacters)

			if fail or not len then
				self.maxchars:SetText(fail or "???")
				self.maxchars:SetTextColor(Color(0xD3, 0x2F, 0x2F))
			else
				self.maxchars:SetText(("%d / %d"):format(len, self.maxCharacters))
				self.maxchars:SetTextColor(mutedColor)
			end
		end

		function PANEL:SetMaxCharacters(tmax)
			self.maxCharacters = tmax
			self.maxchars:SetVisible(true)
			self.antinazi:DockMargin(0, 0, 0, SmallMargin)
			self.maxchars:DockMargin(0, 0, 0, LargeMargin)

			self:InvalidateLayout(true)
			self:SizeToChildren(false, true)
			self:Center()

			self:updateMaxChars()
		end

		derma.DefineControl("NxDialogString", "", PANEL, "NxDialogBase")
	end

	do -- NxDialogNumber
		local PANEL = {}

		function PANEL:Set(title, text, value, okfunc, cancelfunc, oktext, canceltext, min, max, decimals)
			self.title:SetText(title or "")
			self.title:SizeToContents()
			self.label:SetText(text or "")
			self.label:SizeToContents()

			self.okfunc = okfunc
			self.cancelfunc = cancelfunc

			local textentry, antinazi = nxui.CreateTextEntry(self, "DNumberWang")
			antinazi:Dock(TOP)
			antinazi:SetTall(yscale(40))
			antinazi:DockMargin(0, 0, 0, LargeMargin)

			if value then
				textentry:SetValue(value)
			end
			textentry:SetMin(min or -math.huge)
			textentry:SetMax(max or math.huge)
			textentry:SetDecimals(decimals or 0)
			function textentry.OnEnter()
				if okfunc then
					okfunc(textentry:GetValue())
				end
				self:Remove()
			end
			textentry:RequestFocus()
			textentry:SelectAllText(true)
			textentry:SetDrawLanguageID(false)

			local footer = self:Add("EditablePanel")
			footer:Dock(TOP)
			footer:SetTall(yscale(32))

			local okbutton = footer:Add("NxButton")
			okbutton:Dock(LEFT)
			okbutton:DockMargin(0, 0, MediumMargin, 0)
			okbutton:SetText(oktext or "OK")
			okbutton:SetPrimaryMainColors()
			okbutton:SizeToContents()
			okbutton:AutoSize()
			function okbutton.DoClick()
				if okfunc then
					okfunc(textentry:GetValue())
				end
				self:Remove()
			end

			local cancelbutton = footer:Add("NxButton")
			cancelbutton:Dock(LEFT)
			cancelbutton:SetText(canceltext or (DarkRP and DarkRP.getPhrase("cancel") or Translate("ui.cancel")))
			cancelbutton:SizeToContents()
			cancelbutton:AutoSize()
			function cancelbutton.DoClick()
				if cancelfunc then
					cancelfunc(textentry:GetValue())
				end
				self:Remove()
			end

			self:SetWide(math.max(200, math.max(self.title:GetWide(), self.label:GetWide()) + LargeMargin * 2))
			self:InvalidateLayout(true)
			self:SizeToChildren(false, true)
			self.minWide = self:GetWide()
			self:Center()
		end

		derma.DefineControl("NxDialogNumber", "", PANEL, "NxDialogBase")
	end

	function nxui.DermaQuery(strTitle, strText, ...)
		local dialog = vgui.Create("NxDialogBase")
		dialog:Set(strTitle, strText, ...)

		return dialog
	end

	function nxui.StringRequest(title, text, okfunc, value, cancelfunc, oktext, canceltext)
		local dialog = vgui.Create("NxDialogString")
		dialog:Set(title, text, okfunc, value, cancelfunc, oktext, canceltext)

		return dialog
	end

	function nxui.NumberRequest(title, text, value, okfunc, cancelfunc, oktext, canceltext, min, max, decimals)
		local dialog = vgui.Create("NxDialogNumber")
		dialog:Set(title, text, value, okfunc, cancelfunc, oktext, canceltext, min, max, decimals)

		return dialog
	end
end

