-- oink.industries
-- lua source: lua/nxui/common.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor

	do -- NxLabel
		local PANEL = {}

		function PANEL:Init()
			self:SetFont("DermaNotDefault")
			self:SetTextColor(mutedColor)
		end

		derma.DefineControl("NxLabel", "", PANEL, "DLabel")
	end

	do -- NxDivLine
		local PANEL = {}

		function PANEL:Init()
			self:SetMouseInputEnabled(false)
			self:SetTall(1)
			self:DockMargin(0, MediumMargin, 0, MediumMargin)
		end

		function PANEL:Paint(w, h)
			surface.SetDrawColor(color_white)
			surface.DrawRect(0, 0, w, h)
		end

		derma.DefineControl("NxDivLine", "", PANEL, "Panel")
	end

	do -- NxCheckBoxLabel
		local PANEL = {}

		function PANEL:Init()
			self:SetSkin("NxUI")
			self:SetFont("NxBody")
			self:SetTextColor(mutedColor)
			self:SetMouseInputEnabled(true)
			self:SetCursor("hand")
			self.Button:SetCursor("hand")
			self.Label:SetCursor("hand")
		end

		function PANEL:PerformLayout()
			local size = yscale(30)
			local indent = self:GetIndent() or 0
			local height = math.max(yscale(36), self.Label:GetTall())
			if self:GetTall() < height then self:SetTall(height) end

			self.Button:SetSize(size, size)
			self.Button:SetPos(indent, math.floor((self:GetTall() - size) / 2))
			local labelX = indent + size + MediumMargin
			self.Label:SetContentAlignment(4)
			self.Label:SetPos(labelX, 0)
			self.Label:SetSize(math.max(0, self:GetWide() - labelX), self:GetTall())
		end

		function PANEL:SizeToContents()
			self.Label:SizeToContents()
			self:SetSize((self:GetIndent() or 0) + yscale(30) + MediumMargin + self.Label:GetWide(),
				math.max(yscale(36), self.Label:GetTall()))
			self:InvalidateLayout()
		end

		function PANEL:Toggle()
			if not self:IsEnabled() or not self.Button:IsEnabled() then return end
			self.Button:Toggle()
		end

		function PANEL:OnMousePressed(code)
			if code == MOUSE_LEFT then self:Toggle() end
		end

		derma.DefineControl("NxCheckBoxLabel", "", PANEL, "DCheckBoxLabel")
	end

	do -- NxNumSlider
		local PANEL = {}

		function PANEL:Init()
			self:SetDecimals(0)
			self.Label:SetBright()
			self.Label:SetFont("DermaNotDefault")
			self.Scratch:SetVisible(false)
			self.Label:DockMargin(0, 0, MediumMargin, 0)
			self.Label:SetTextColor(mutedColor)
			self.TextArea:SetFont("DermaNotDefault")
			self.TextArea:SetTextColor(color_white)
			self.TextArea:SetTextColor(color_white)
			self.TextArea:SetCursorColor(color_white)
			self.Slider.Paint = function(self, w, h)
				surface.SetDrawColor( Color( 255, 255, 255, 100 ) )
				surface.DrawRect( 8, h / 2 - 1, w - 15, 2 )
			end
		end

		function PANEL:Think()
			if self:IsEditing() then return end

			-- Hidden Scratch controls do not receive Think, but still own ConVar synchronization.
			self.Scratch:Think()
		end

		function PANEL:PerformLayout()

		end

		derma.DefineControl("NxNumSlider", "", PANEL, "DNumSlider")
	end

	do -- NxEditablePanel
		local PANEL = {}

		function PANEL:Init()

		end

		function PANEL:AddTitle(text, parent)
			parent = parent or self
			local title = parent:Add("DLabel")
			title:SetFont("NxTitle")
			title:SetTextColor(textColor)
			title:SetText(text)
			title:SetContentAlignment(4)
			title:SizeToContents()
			title:Dock(TOP)
			title:DockMargin(0, 0, 0, MediumMargin)

			return title
		end

		derma.DefineControl("NxEditablePanel", "", PANEL, "EditablePanel")
	end

	do -- LoadingSpinner
		local PANEL = {}

		local mat = CreateMaterial("NxCircle", "UnlitGeneric", {
			["$basetexture"] = "vgui/circle",
			["$translucent"] = 1,
			["$ignorez"] = 1,
			["$vertexcolor"] = 1,
			["$vertexalpha"] = 1,
		})

		local col = Color(255, 255, 255, 127)

		function PANEL:Paint(w, h)
			render.SetMaterial(mat)
			local x, y = self:LocalToScreen(w/2, h/2)
			render.DrawQuadEasy(Vector(x, y), -vector_up, w * math.sin(SysTime()), h * math.sin(SysTime()), col, 0)
			render.DrawQuadEasy(Vector(x, y), -vector_up, w * math.cos(SysTime()), h * math.cos(SysTime()), col, 0)
		end

		derma.DefineControl("LoadingSpinner", "", PANEL, "EditablePanel")
	end

	do -- NxTextEntry
		local PANEL = {}

		function PANEL:Init()
			local input = self:CreateInput("DTextEntry")
			local onKeyCodeTyped = input.OnKeyCodeTyped
			function input:OnKeyCodeTyped(code)
				if code == KEY_BACKQUOTE then esc.PreventGameMenu() end
				return onKeyCodeTyped(self, code)
			end
		end

		derma.DefineControl("NxTextEntry", "", PANEL, "NxInputBase")
	end

	do -- NxNumberEntry
		local PANEL = {}

		function PANEL:Init()
			self:CreateInput("DNumberWang")
		end

		derma.DefineControl("NxNumberEntry", "", PANEL, "NxInputBase")
	end

	do -- NxComboBox
		local PANEL = {}

		function PANEL:Init()
			self:SetSkin("NxUI")
			self:SetFont("NxBody")
			self:SetTextColor(textColor)
			self:SetTall(yscale(40))
			self:SetTextInset(yscale(12), 0)
		end

		function PANEL:PerformLayout(w, h)
			DComboBox.PerformLayout(self, w, h)
			self.DropButton:SetSize(yscale(20), yscale(20))
			self.DropButton:AlignRight(yscale(8))
			self.DropButton:CenterVertical()
		end

		function PANEL:OnMenuOpened(menu)
			nxui.StyleMenu(menu)
			menu:SetMinimumWidth(self:GetWide())
			local x, y = self:LocalToScreen(0, self:GetTall())
			menu:Open(x, y, false, self)
		end

		derma.DefineControl("NxComboBox", "", PANEL, "DComboBox")
	end

	do -- ScrollBar
		function nxui.StyleScrollBar(bar)
			if not IsValid(bar) then return end
			bar:SetSkin("NxUI")
			bar:SetHideButtons(true)
			bar:SetWide(yscale(12))
		end

		function fixscrollbar(scroll)
			nxui.StyleScrollBar(scroll.VBar)
			scroll:SetSkin("NxUI")
		end
	end

	do -- NxScrollPanel
		local PANEL = {}

		function PANEL:Init()
			fixscrollbar(self)
		end

		function PANEL:PerformLayoutInternal()
			local canvas = self:GetCanvas()
			local bar = self:GetVBar()
			-- Reserve the gutter even when the bar is hidden so wrapped content stays the same height.
			canvas:SetWide(math.max(0, self:GetWide() - bar:GetWide()))
			self:Rebuild()
			bar:SetUp(self:GetTall(), canvas:GetTall())
			canvas:SetPos(0, bar:GetOffset())
		end

		derma.DefineControl("NxScrollPanel", "", PANEL, "DScrollPanel")
	end

	do -- WebIcon
		hook.AddRun("OnGamemodeLoaded", "Patching", function()
			function DImage:SetWebIcon(icon, size)
				if not icon then
					self:SetImage("icon16/asterisk_yellow.png")
				else
					self:SetImage("null")
					LoadWebIcon(icon, size, function(success, fn)
						if not self:IsValid() then return end

						if success then
							self:SetImage("../data/" .. fn)

							if self.m_Material:IsError() then
								self:SetImage("icon16/asterisk_yellow.png")
							end
						else
							self:SetImage("icon16/asterisk_yellow.png")
						end
					end)
				end
			end

			function DButton:SetWebIcon(icon, size)
				self:SetImage("null")
				self.m_Image:SetWebIcon(icon, size)
				self.m_Image:SetSize(size, size)
			end
		end)
	end
end

