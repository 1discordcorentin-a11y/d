-- oink.industries
-- lua source: lua/nxui/button.lua
return function(style)
	local makeRoundedVertices = style.makeRoundedVertices
	local paintSurfaceLight = style.paintSurfaceLight

	local PANEL = {}

	function PANEL:Init()
		self:SetDoubleClickingEnabled(false) -- double-clicking is pain in the ass if you want to click fast
		self:SetFont("NxBody")
		self:SetTooltipDelay(0)

		self:SetDefaultColors()

		self:SetDoubleClickingEnabled(false)
		self:SetExpensiveShadow(1, color_black)
	end

	function PANEL:SetTooltip(text)
		self.strTooltipText = text
		self:SetTooltipPanelOverride(text and text ~= "" and "NxTooltip" or nil)
	end

	PANEL.SetToolTip = PANEL.SetTooltip

	function PANEL:AutoSize()
		self:SizeToContents()
		self:SetSize(self:GetWide() + yscale(10), yscale(32))
	end

	function PANEL:SizeBig()
		self:DockMargin(LargeMargin*2, 0, LargeMargin*2, 0)
		self:SetTall(yscale(40))
	end

	function PANEL:SetDefaultColors()
		self.color = Color(43, 51, 63)
		self.color_hover = Color(58, 70, 86)
		self.color_down = Color(33, 42, 55)
		self.color_disabled = Color(30, 35, 43)
	end

	function PANEL:SetPrimaryMainColors()
		self.color = Color(43, 100, 190)
		self.color_hover = Color(57, 120, 216)
		self.color_down = Color(32, 78, 151)
		self.color_disabled = Color(35, 44, 59)
	end

	local borderColor = Color(255, 255, 255)
	local focusColor = Color(112, 169, 245)
	local selectedColor = Color(53, 151, 255)

	function PANEL:Paint(w, h)
		--DisableClipping( true )
		self:GetSkin().tex.Shadow( -4, -4, w+10, h+10 )
		--DisableClipping( false )

		local disabled = self:GetDisabled()
		local selected = self.m_bSelected and not disabled
		local inset = selected and math.max(1, yscale(2)) or 1
		local pressed = self:IsDown() or self.m_bSelected
		local col = self.color

		if disabled then
			col = self.color_disabled
		elseif pressed then
			col = self.color_down
		elseif self.Hovered then
			col = self.color_hover
		end

		local blend = (disabled or pressed) and 1 or 1 - math.exp(-FrameTime() * 18)
		self.paintColor = self.paintColor or Color(col.r, col.g, col.b, col.a)
		local paintColor = self.paintColor
		paintColor.r = Lerp(blend, paintColor.r, col.r)
		paintColor.g = Lerp(blend, paintColor.g, col.g)
		paintColor.b = Lerp(blend, paintColor.b, col.b)
		paintColor.a = Lerp(blend, paintColor.a, col.a)

		local radius = math.min(6, math.floor(h / 4), math.floor(w / 4))
		local borderBlend = disabled and .04 or self.Hovered and .22 or .12
		borderColor.r = Lerp(borderBlend, paintColor.r, 255)
		borderColor.g = Lerp(borderBlend, paintColor.g, 255)
		borderColor.b = Lerp(borderBlend, paintColor.b, 255)
		borderColor.a = paintColor.a
		draw.RoundedBox(radius, 0, 0, w, h,
			selected and selectedColor or not disabled and self:HasFocus() and focusColor or borderColor)

		if not disabled and w > 3 and h > 3 then
			if self.lightWidth ~= w or self.lightHeight ~= h or self.lightInset ~= inset or not self.borderLightVertices then
				self.borderLightVertices = makeRoundedVertices(0, 0, w + 1, h + 1, radius)
				self.lightVertices = makeRoundedVertices(inset, inset, w - inset, h - inset, math.max(0, radius - inset))
				self.lightWidth = w
				self.lightHeight = h
				self.lightInset = inset
			end

			-- Fill covers the center, leaving the highlight continuous around the rounded border.
			if not selected then paintSurfaceLight(self.borderLightVertices, pressed and 10 or 32, 8) end
		end

		draw.RoundedBox(math.max(0, radius - inset), inset, inset, w - inset * 2, h - inset * 2, paintColor)

		if not disabled and w > 3 and h > 3 then
			paintSurfaceLight(self.lightVertices, pressed and 5 or self.Hovered and 18 or 12,
				pressed and 14 or 10)
		end
	end

	local grey = Color(126, 137, 151)

	function PANEL:UpdateColours()
		if self:GetDisabled() then
			return self:SetTextStyleColor(grey)
		else
			return self:SetTextStyleColor(color_white)
		end
	end

	function PANEL:OnDepressed()
		surface.PlaySound("nxrp/tap_depress.wav")
	end

	function PANEL:OnReleased()
		surface.PlaySound("nxrp/tap_release.wav")
	end

	function PANEL:SetWebIcon(icon, size)
		if not icon then
			self:SetImage("icon16/asterisk_yellow.png")
		else
			self:SetImage("null")
			LoadWebIcon(icon, size, function(success, fn)
				if not self:IsValid() then return end

				if success then
					self:SetImage("../data/" .. fn)

					if self.m_Image:GetMaterial():IsError() then
						self:SetImage("icon16/asterisk_yellow.png")
					end
				else
					self:SetImage("icon16/asterisk_yellow.png")
				end
			end)
		end

		self.m_Image:SetSize(size, size)
	end

	function PANEL:SizeToContents()
		local w, h = self:GetContentSize()
		self:SetSize( w + 8, h + 4 )
	end

	function PANEL:PerformLayout( w, h )

		--
		-- If we have an image we have to place the image on the left
		-- and make the text align to the left, then set the inset
		-- so the text will be to the right of the icon.
		--
		if ( IsValid( self.m_Image ) ) then

			local targetSize = math.min( self:GetWide() - 4, self:GetTall() - 4 )

			local imgW, imgH = self.m_Image.ActualWidth, self.m_Image.ActualHeight
			local zoom = math.min( targetSize / imgW, targetSize / imgH, 1 )
			local newSizeX = math.ceil( imgW * zoom )
			local newSizeY = math.ceil( imgH * zoom )

			self.m_Image:SetWide( newSizeX )
			self.m_Image:SetTall( newSizeY )

			if ( self:GetWide() < self:GetTall() ) then
				self.m_Image:SetPos( 4, ( self:GetTall() - self.m_Image:GetTall() ) * 0.5 )
			else
				self.m_Image:SetPos( 2 + ( targetSize - self.m_Image:GetWide() ) * 0.5, ( self:GetTall() - self.m_Image:GetTall() ) * 0.5 )
			end

			self:SetTextInset( self.m_Image:GetWide() + 16, 0 )

		end

		DLabel.PerformLayout( self, w, h )

	end

	derma.DefineControl("NxButton", "", PANEL, "DButton")
end

