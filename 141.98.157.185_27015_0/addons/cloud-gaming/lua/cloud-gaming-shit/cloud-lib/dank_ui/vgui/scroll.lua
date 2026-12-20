-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/scroll.lua
local SCROLLBAR = {}
function SCROLLBAR:Init()
	self.parent = self:GetParent()

	self.scrollButton = vgui.Create('Panel', self)
	self.scrollButton.OnMousePressed = function(s, mb)
		if (mb == MOUSE_LEFT and !self:GetParent().ShouldHideScrollbar) then
			local mx, my = s:CursorPos()

			s.scrolling = true
			s.mouseOffset = my
		end
	end
	self.scrollButton.OnMouseReleased = function(s, mb)
		if (mb == MOUSE_LEFT) then
			s.scrolling = false
			s.mouseOffset = nil
		end
	end

	self.height = 0
	self.addWidth = 0
end

function SCROLLBAR:Think()
	if (self.scrollButton.scrolling) then
		if (!input.IsMouseDown(MOUSE_LEFT)) then
			self.scrollButton:OnMouseReleased(MOUSE_LEFT)
			return
		end

		local mx, my = self.scrollButton:CursorPos()

		local diff = my - self.scrollButton.mouseOffset

		local maxOffset = self.parent:GetCanvas():GetTall() - self.parent:GetViewportTall()

		local perc = (self.scrollButton.y + diff) / (self:GetTall() - self.height)
		self.parent.yOffset = math.Clamp(perc * maxOffset, 0, maxOffset)

		self.parent:InvalidateLayout()
	end

	local preSize = self.addWidth

	local mx, my = self:CursorPos()
	if ((mx > -8 and mx < self:GetWide() + 3 and my > self.scrollButton.y and my < self.scrollButton.y + self.height) or self.scrollButton.scrolling) then
		self.addWidth = math.Clamp(self.addWidth + (FrameTime() * 52), 0, 3)
	else
		self.addWidth = math.Clamp(self.addWidth - (FrameTime() * 52), 0, 3)
	end

	if (preSize != self.addWidth) then
		self:InvalidateLayout()
	end
end

function SCROLLBAR:PerformLayout()
	local maxOffset = self.parent:GetCanvas():GetTall() - self.parent:GetViewportTall()

	self:SetSize(2 + self.addWidth, self.parent:GetViewportTall())
	self:SetPos(self.parent:GetWide() - self:GetWide(), self.parent:GetStickyTopTall())

	self.heightRatio = self.parent:GetViewportTall() / self.parent:GetCanvas():GetTall()
	self.height = math.Clamp(math.ceil(self.heightRatio * self.parent:GetViewportTall()), 20, math.huge)

	self.scrollButton:SetSize(self:GetWide(), self.height)
	self.scrollButton:SetPos(0, math.Clamp((self.parent.yOffset / maxOffset), 0, 1) * (self:GetTall() - self.height))
end

function SCROLLBAR:Paint(w, h)
	if (self:GetParent().ShouldHideScrollbar) then return end
	
	derma.SkinHook('Paint', 'DankUIScrollBar', self, w, h)
end

function SCROLLBAR:OnMouseWheeled(delta)
	self.parent:OnMouseWheeled(delta)
end
vgui.Register('ui_scrollbar', SCROLLBAR, 'Panel')


local SCROLLABLE = {}
function SCROLLABLE:Init()
	self.contentContainer = vgui.Create('Panel', self)
	self.scrollBar = vgui.Create('ui_scrollbar', self)
	self.stickyTop = nil
	self.stickyTopTall = 0

	self.yOffset = 0
	self.ySpeed = 0
	self.scrollSize = 4
	self.SpaceTop = 0
	self.Padding = 0
	
	function self.contentContainer:OnChildRemoved(child)		
		self:GetParent():PerformLayout()
	end
end

function SCROLLABLE:Reset()
	self:GetCanvas():Clear(true)
	self.yOffset = 0
	self.ySpeed = 0
	self.scrollSize = 1

	self:PerformLayout()
end

function SCROLLABLE:AddItem(child)
	child:SetParent(self:GetCanvas())
	self:PerformLayout()
end

function SCROLLABLE:SetSpacing(i)
	self.SpaceTop = i
end

function SCROLLABLE:SetPadding(i)
	self.Padding = i
end

function SCROLLABLE:GetCanvas()
	return self.contentContainer
end

function SCROLLABLE:SetStickyTop(panel, tall)
	self.stickyTop = panel
	self.stickyTopTall = math.max(0, tonumber(tall) or 0)

	if IsValid(panel) then
		panel:SetParent(self)
		panel:SetPos(0, 0)
	end

	self:PerformLayout()
end

function SCROLLABLE:GetStickyTopTall()
	return self.stickyTopTall or 0
end

function SCROLLABLE:GetViewportTall()
	return math.max(0, self:GetTall() - self:GetStickyTopTall())
end

function SCROLLABLE:SetScrollSize(int)
	self.scrollSize = int
end

function SCROLLABLE:ScrollTo(y)
	self.yOffset = y

	self:InvalidateLayout()
end

function SCROLLABLE:OnMouseWheeled(delta)
	if ((delta > 0 and self.ySpeed < 0) or (delta < 0 and self.ySpeed > 0)) then
		self.ySpeed = 0
	else
		self.ySpeed = self.ySpeed + (delta * self.scrollSize)
	end

	self:PerformLayout()
end

function SCROLLABLE:SetOffset(offSet)
	local maxOffset = (self:GetCanvas():GetTall() - self:GetViewportTall())
	if (maxOffset < 0) then maxOffset = 0 end

	self.yOffset = math.Clamp(offSet, 0, maxOffset)

	self:PerformLayout()

	if (self.yOffset == 0 or self.yOffset == maxOffset) then return true end
end

function SCROLLABLE:Think()
	if (self.ySpeed != 0) then
		if (self:SetOffset(self.yOffset - self.ySpeed)) then
			self.ySpeed = 0
		else
			if (self.ySpeed < 0) then
				self.ySpeed = math.Clamp(self.ySpeed + (FrameTime() * self.scrollSize * 4), self.ySpeed, 0)
			else
				self.ySpeed = math.Clamp(self.ySpeed - (FrameTime() * self.scrollSize * 4), 0, self.ySpeed)
			end
		end
	end
end

function SCROLLABLE:PerformLayout()
	if !IsValid(self) then return end
	local canvas = self:GetCanvas()
	if !IsValid(canvas) then return end

	if IsValid(self.stickyTop) then
		if self.stickyTop:GetWide() != self:GetWide() then
			self.stickyTop:SetWide(self:GetWide())
		end
		if self.stickyTop:GetTall() != self:GetStickyTopTall() then
			self.stickyTop:SetTall(self:GetStickyTopTall())
		end
		if self.stickyTop.x != 0 or self.stickyTop.y != 0 then
			self.stickyTop:SetPos(0, 0)
		end
	end

	if (canvas:GetWide() != self:GetWide()) then
		canvas:SetWide(self:GetWide())
	end

	local y = 0
	local lastChild
	for k, v in ipairs(canvas:GetChildren()) do
		local childY = y + self.SpaceTop
		if (v.x != self.Padding or v.y != childY) then
			v:SetPos(math.max(0, self.Padding), y + self.SpaceTop)
		end
		if (v:GetWide() != self:GetWide() - self.Padding * 2) then
			v:SetWide(math.min(self:GetWide(), self:GetWide() - self.Padding * 2))
		end

		y = v.y + v:GetTall() + self.SpaceTop + self.Padding
		lastChild = v
	end
	y = lastChild and lastChild.y + lastChild:GetTall() or y
	if (canvas:GetTall() != y) then
		canvas:SetTall(y)
	end

	local viewportTall = self:GetViewportTall()
	if (canvas:GetTall() <= viewportTall and self.scrollBar:IsVisible()) then
		canvas:SetTall(viewportTall)

		self.scrollBar:SetVisible(false)
	elseif (canvas:GetTall() > viewportTall and !self.scrollBar:IsVisible()) then
		self.scrollBar:SetVisible(true)
	end

	local maxOffset = (self:GetCanvas():GetTall() - viewportTall)

	if (self.yOffset > maxOffset) then
		self.yOffset = maxOffset
	end

	if (self.yOffset < 0) then
		self.yOffset = 0
	end
	
	local desiredCanvasY = self:GetStickyTopTall() - self.yOffset
	if (canvas.x != 0 or canvas.y != desiredCanvasY) then
		canvas:SetPos(0, desiredCanvasY)
		self.scrollBar:InvalidateLayout()
	end
end

function SCROLLABLE:IsAtMaxOffset()
	local maxOffset = math.Clamp(self:GetCanvas():GetTall() - self:GetViewportTall(), 0, math.huge)
	return self.yOffset == maxOffset
end

function SCROLLABLE:Paint(w, h)
end

function SCROLLABLE:HideScrollbar(bool)
	self.ShouldHideScrollbar = bool
end

function SCROLLABLE:DockToFrame()
	local p = self:GetParent()
	local x, y = p:GetDockPos()
	self:SetPos(x, y)
	self:SetSize(p:GetWide() - 10, p:GetTall() - (y + 5))
end

vgui.Register('dank_ui.scroll', SCROLLABLE, 'Panel')
