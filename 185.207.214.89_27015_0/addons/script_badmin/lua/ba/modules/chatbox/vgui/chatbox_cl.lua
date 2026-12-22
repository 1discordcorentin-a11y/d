-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/vgui/chatbox_cl.lua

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

		local maxOffset = self.parent:GetCanvas():GetTall() - self.parent:GetTall()

		local perc = (self.scrollButton.y + diff) / (self:GetTall() - self.height)
		self.parent.yOffset = math.Clamp(perc * maxOffset, 0, maxOffset)

		self.parent:InvalidateLayout()
	end

	local preSize = self.addWidth

	local mx, my = self:CursorPos()
	if ((mx > -8 and mx < self:GetWide() + 3 and my > self.scrollButton.y and my < self.scrollButton.y + self.height) or self.scrollButton.scrolling) then
		self.addWidth = math.Clamp(self.addWidth + (FrameTime() * 96), 0, 8)
	else
		self.addWidth = math.Clamp(self.addWidth - (FrameTime() * 96), 0, 8)
	end

	if (preSize != self.addWidth) then
		self:InvalidateLayout()
	end
end

function SCROLLBAR:PerformLayout()
	local maxOffset = self.parent:GetCanvas():GetTall() - self.parent:GetTall()

	self:SetSize(2 + self.addWidth, self.parent:GetTall())
	self:SetPos(self.parent:GetWide() - self:GetWide(), 0)

	self.heightRatio = self.parent:GetTall() / self.parent:GetCanvas():GetTall()
	self.height = math.Clamp(math.ceil(self.heightRatio * self.parent:GetTall()), 20, math.huge)

	self.scrollButton:SetSize(self:GetWide(), self.height)
	self.scrollButton:SetPos(0, math.Clamp((self.parent.yOffset / maxOffset), 0, 1) * (self:GetTall() - self.height))
end

function SCROLLBAR:Paint(w, h)
	if (self:GetParent().ShouldHideScrollbar) then return end

	derma.SkinHook('Paint', 'UIScrollBar', self, w, h)
end

function SCROLLBAR:OnMouseWheeled(delta)
	self.parent:OnMouseWheeled(delta)
end

vgui.Register('ui_scrollbar', SCROLLBAR, 'Panel')


local geo = setmetatable({}, {__mode = 'k'})
local geo_gen = 0

local SCROLLABLE = {}
function SCROLLABLE:Init()
	self.contentContainer = vgui.Create('Panel', self)
	self.contentContainer:SetMouseInputEnabled(true)

	self.scrollBar = vgui.Create('ui_scrollbar', self)
	self.scrollBar:SetMouseInputEnabled(true)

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
	local maxOffset = (self:GetCanvas():GetTall() - self:GetTall())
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
	local canvas = self:GetCanvas()

	if (canvas:GetWide() != self:GetWide()) then
		canvas:SetWide(self:GetWide())
	end

	local hide, pad, space, wide = self.HideInvisible, self.Padding, self.SpaceTop, self:GetWide()
	local cw = wide - pad * 2
	local setw = math.min(wide, cw)
	local px = math.max(0, pad)
	local fixw = (setw >= 0 and setw % 1 == 0)
	local fixx = (px % 1 == 0)

	local y = 0
	local lastChild, lastY, lastH
	for k, v in ipairs(canvas:GetChildren()) do
		if hide and (not v:IsVisible()) then continue end

		local childY = y + space
		local vy, vh
		local g = geo[v]
		if g then
			local gx, gy = g[1], g[2]
			if (gx == nil) then gx, gy = v.x, v.y end
			if (gx != pad or gy != childY) then
				v:SetPos(px, childY)
				if (fixx and childY % 1 == 0) then gx, gy = px, childY else gx, gy = v.x, v.y end
			end
			g[1], g[2] = gx, gy

			local gw = g[3]
			if (gw == nil) then gw = v:GetWide() end
			if (gw != cw) then
				v:SetWide(setw)
				gw = fixw and setw or v:GetWide()
			end
			g[3] = gw

			vh = g[4]
			if (vh == nil) then vh = v:GetTall() g[4] = vh end
			vy = gy
		else
			if (v.x != pad or v.y != childY) then
				v:SetPos(px, childY)
			end
			if (v:GetWide() != cw) then
				v:SetWide(setw)
			end
			vy, vh = v.y, v:GetTall()
		end

		y = vy + vh + space + pad
		lastChild, lastY, lastH = v, vy, vh
	end
	y = lastChild and lastY + lastH or y
	if (canvas:GetTall() != y) then
		canvas:SetTall(y)
	end

	if (canvas:GetTall() <= self:GetTall() and self.scrollBar:IsVisible()) then
		canvas:SetTall(self:GetTall())

		self.scrollBar:SetVisible(false)
	elseif (canvas:GetTall() > self:GetTall() and !self.scrollBar:IsVisible()) then
		self.scrollBar:SetVisible(true)
	end

	local maxOffset = (self:GetCanvas():GetTall() - self:GetTall())

	if (self.yOffset > maxOffset) then
		self.yOffset = maxOffset
	end

	if (self.yOffset < 0) then
		self.yOffset = 0
	end

	if (canvas.x != 0 or canvas.y != -self.yOffset) then
		canvas:SetPos(0, -self.yOffset)
		self.scrollBar:InvalidateLayout()
	end
end

function SCROLLABLE:IsAtMaxOffset()
	local maxOffset = math.Clamp(self:GetCanvas():GetTall() - self:GetTall(), 0, math.huge)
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

vgui.Register('ui_scrollpanel1', SCROLLABLE, 'Panel')

local chatfont = 'ba.chat.Font'

surface.CreateFont(chatfont, {
	font = "Roboto Lt",
	size = 22,
	weight = 600,
	antialias = true,
	extended = true,
	outline = false,
})

local surface_DrawText = surface.DrawText
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawRect = surface.DrawRect
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local surface_SetAlphaMultiplier = surface.SetAlphaMultiplier
local surface_SetTextColor = surface.SetTextColor
local surface_SetTextPos = surface.SetTextPos
local draw_SimpleTextOutlined = draw.SimpleTextOutlined
local draw_SimpleText = draw.SimpleText
local math_ceil = math.ceil
local math_Clamp = math.Clamp
local tostring = tostring

local function FromDrawLib(fn)
	local info = isfunction(fn) and debug.getinfo(fn, 'S')
	return info and info.short_src == 'lua/includes/modules/draw.lua' or false
end
local fast_outline = FromDrawLib(draw_SimpleTextOutlined) and FromDrawLib(draw.SimpleText)

local selected = setmetatable({}, {__mode = 'k'})
local marked = setmetatable({}, {__mode = 'k'})
local vis = setmetatable({}, {__mode = 'k'})


function ba.LoadSingleEmote(em)

	if (not istable(em)) then return end

	em.mat = WebMaterial(em.path, 'smooth noclamp')
	em.matloading = false

end



local function ParseForEmotes(...)

	local data = {...}



	if (ba.chatEmotes) then

		local k = 0

		for k, v in ipairs(data) do

			if istable(v) then

				local first = true

				local shouldgoto

				for m, n in pairs(v) do

					if (shouldgoto and m < shouldgoto) then

						continue

					elseif (shouldgoto) then

						shouldgoto = nil

					end

					if (isstring(n) and (!first or n[1] == ":")) then

						first = nil



						local earliest = math.huge

						local emote

						for i, l in pairs(ba.chatEmotes) do

							local pos = string.find(n, i, 1, true)

							if (pos and pos < earliest) then

								earliest = pos

								emote = i

							end

						end



						if (emote) then

							local repwith = n:sub(1, earliest-1)

							local add = n:sub(earliest+#emote)

							local em = ba.chatEmotes[emote]



							if (!em.mat and !em.matloading) then

								ba.LoadSingleEmote(em)

							end



							data[k][m] = repwith

							table.insert(data[k], m+1,add)

							table.insert(data[k], m+1, em)



							shouldgoto = m + 2

						end

					end

				end

			end

		end

	end



	return data

end

function ba.CreateChatBox()
	if !IsValid(LocalPlayer()) then return end
	local frame = vgui.Create('ba_chatbox')
	frame:AddMessage({Color(255,100,100), '| ', Color(255, 255, 255), 'Добро пожаловать на ', Color(250, 197, 103), 'GmodRP!'})

	return frame
end

local LABEL = {}
function LABEL:Init()
	self._Colors = {}
	self._Emotes = {}
	self._Text = ''
	self._SelStart = 0
	self._SelEnd = 0
	self._SelText = ''
	self._Bits = {}

	self.Expire = SysTime() + 15
	self.Created = SysTime()

	self:SetText('')
end

function LABEL:SizeToContents()
	surface_SetFont(chatfont)

	local w, h = 0, 0
	for i = 1,utf8_len(self._Text) do
		if (self._Emotes[i]) then

			if (h < 16) then h = 16 end

			table.insert(self._Chars, {'', w, 16})

			w = w + 16

		else
			local char = utf8_sub(self._Text, i,i)
			local wid, th = surface_GetTextSize(char)
			if (h < th) then h = th end

			if (self._Text[i] == '&') then wid = 12 end
			table.insert(self._Chars, {char, w, wid})
			w = w + wid
		end
	end

	self:SetSize(w, h + 8)
	geo[self] = {}
	geo_gen = geo_gen + 1
end

function LABEL:SetText(val)
	self._Text = val
	self._Bits = {}
	self.Think = LABEL.Think

	self._Chars = {}

	surface_SetFont(chatfont)

	self:SizeToContents()
end

function LABEL:AddColor(Pos, Col)
	self._Colors[Pos] = Col
	self._Bits = {}
	self.Think = LABEL.Think
end

function LABEL:AddEmote(Pos, Emote)
	self._Emotes[Pos] = Emote
	self._Bits = {}
	self.Think = LABEL.Think
end

function LABEL:UpdateSelection()
	self._SelText = ''

	local x1 = nil
	local x2 = nil

	if (self._SelStart != 0 or self._SelEnd != 0) then
		local endx
		for k, v in ipairs(self._Chars) do
			if (self._SelStart <= v[2] + v[3] and self._SelEnd >= v[2] + v[3]) then
				self._SelText = self._SelText .. v[1] .. ((k == #self._Chars) and '\n' or '')
				v.Sel = true

				if (!x1) then x1 = v[2] end
			else
				v.Sel = false

				if (x1 and !x2) then x2 = v[2] - x1 end
			end
			endx = v[2] + v[3]
		end
		if (x1 and !x2) then x2 = endx - x1 end
	end

	self._HighX1 = x1
	self._HighX2 = x2

	local text = self._SelText
	selected[self] = (text != '') or nil
	marked[self] = (text != '' or x1 != nil or x2 != nil or self._SelStart != 0 or self._SelEnd != 0) or nil
end

function LABEL:HasSelection()
	return (self._SelStart != 0) or (self._SelEnd != 0)
end

function LABEL:ClearSelection()
	self._SelStart = 0
	self._SelEnd = 0

	self:UpdateSelection()
end

function LABEL:Think()
	if (!self._Bits[1]) then
		local lastcol = Color(0, 0, 0)
		local lastpos = 1
		local str = ''

		for k, v in ipairs(self._Chars) do
			if (self._Colors[k]) then
				str = utf8_sub(self._Text, lastpos, k - 1)

				table.insert(self._Bits, {str, self._Chars[lastpos][2], lastcol})

				lastpos = k

				lastcol = self._Colors[k]
			end

			if (self._Emotes[k]) then

				str = utf8_sub(self._Text, lastpos, k - 1)


				table.insert(self._Bits, {str, self._Chars[lastpos][2], lastcol})



				if (self._Chars[k-1]) then

					table.insert(self._Bits, {'', self._Chars[k-1][2] + self._Chars[k-1][3], lastCol, Emote = self._Emotes[k]})

				else

					table.insert(self._Bits, {'', 0, lastCol, Emote = self._Emotes[k]})

				end



				lastpos = k+1


			end

		end

		if (self._Text[lastpos] and self._Chars[lastpos]) then
			str = utf8_sub(self._Text, lastpos)

			table.insert(self._Bits, {str, self._Chars[lastpos][2], lastcol})
		end
	end

	if (self._Bits[1]) then self.Think = nil end
end

function LABEL:GetSelText()
	return self._SelText or ''
end

local blk = Color(0, 0, 0)
function LABEL:Paint(w, h)
	if (CHATBOX and CHATBOX.ShouldDraw == false) then return true end
	if (SysTime() > self.Expire) and (CHATBOX and !CHATBOX._Open) then return true end

	local fin = math.Clamp((SysTime() - (self.Expire - 15)) / .25, 0, 1)
	if (!CHATBOX._Open and fin == 1) then
		-- calc alpha and override mul
		local a = 1 - (math.Clamp((SysTime() - self.Expire) + 2, 0, 2) / 2)
		surface_SetAlphaMultiplier(a)
	else
		surface_SetAlphaMultiplier(fin)
	end

	if (self._HighX1 and self._HighX2) then
		surface_SetDrawColor(200, 200, 200, 100)
		surface_DrawRect(self._HighX1, 0, self._HighX2, h)
	end

	local created, font_set = self.Created, false
	local ty = (h == 16 and 1) or 0
	local y0, y1, yc = math_ceil(ty - 0.5), math_ceil(ty + 0.5), math_ceil(ty)

	for k, v in ipairs(self._Bits) do
		if (v.Emote) then

			if (v.Emote.mat) then

				surface.SetDrawColor(255, 255, 255)

				surface.SetMaterial(v.Emote.mat)

				surface.DrawTexturedRect(v[2], 0, h, h)

			end

		else
			local col = v[3]
			col.a = math_Clamp((SysTime() - created) * 2, 0, 1) * 255

			if fast_outline then
				local text, x = tostring(v[1]), v[2] + 1
				local x0, x1 = math_ceil(x - 0.5), math_ceil(x + 0.5)

				if (not font_set) then
					surface_SetFont(chatfont)
					font_set = true
				end

				surface_SetTextColor(blk.r, blk.g, blk.b, blk.a)
				surface_SetTextPos(x0, y0)
				surface_DrawText(text)
				surface_SetTextPos(x0, y1)
				surface_DrawText(text)
				surface_SetTextPos(x1, y0)
				surface_DrawText(text)
				surface_SetTextPos(x1, y1)
				surface_DrawText(text)

				surface_SetTextColor(col.r, col.g, col.b, col.a)
				surface_SetTextPos(math_ceil(x), yc)
				surface_DrawText(text)
			else
				draw_SimpleTextOutlined(v[1], chatfont, v[2] + 1, ty, col, 0, 0, 0.5, blk)
			end
		end
	end

	return true
end
derma.DefineControl('ba_chatlabel', 'Badmin Chatbox Label', LABEL, 'DLabel')

local function LabelTall(v)
	local g = geo[v]
	if (not g) then return v:GetTall() end

	local h = g[4]
	if (h == nil) then
		h = v:GetTall()
		g[4] = h
	end

	return h
end

local function SelectedText(messages)
	if (next(selected) == nil) then return '' end

	local text = ''
	for k, v in ipairs(messages) do
		if selected[v] then text = text .. v:GetSelText() end
	end

	return text
end

local PANEL = {}
local TAB_STRIP_H = 26
local PM_PAD = 6
local PM_ADD_H = 27
local MODE_GAP = 5

local coltokenbg = Color(214, 228, 252)
local coltokenline = Color(140, 172, 236)
local coltokenname = Color(20, 52, 140)
local coltokenid = Color(96, 126, 194)

local colcopy = Color(0, 0, 0, 190)
local colcopyhover = Color(30, 31, 38, 225)
local colcopyline = Color(255, 255, 255, 45)

function PANEL:OnMouseReleased(b)
	self.Selecting = nil
end

function PANEL:Init()
	self:SetSize(chat.GetChatBoxSize(true))
	self:SetPos(chat.GetChatBoxPos())

	self.ShouldDraw = true

	self._Open = false
	self._Messages = {}
	self._Team = false

	self.History = {}

	self.btnResize = vgui.Create('Panel', self)
	self.btnResize:SetCursor('sizenesw')
	self.btnResize.OnMousePressed = function(s, mb)
		if (mb == MOUSE_LEFT) then
			self.Resizing = true
		end
	end

	self.msgFrame = vgui.Create('ui_scrollpanel1', self)
	self.msgFrame:HideScrollbar(true)
	self.msgFrame:SetScrollSize(2)
	self.msgFrame:SetSkin('SUP')
	self.msgFrame:SetPadding(0)
	self.msgFrame:SetSpacing(0)

	self.OvermsgFrame = vgui.Create('Panel', self)

	local seen_off, seen_tall, seen_list, seen_n, seen_first, seen_last, seen_gen

	self.OvermsgFrame.Think = function(s)
		local off = math.abs(self.msgFrame.yOffset)
		local tall = s:GetTall()
		local messages = self._Messages
		local n = #messages
		local first, last = messages[1], messages[n]

		if (not self.Selecting) then
			if (off != seen_off or tall != seen_tall or messages != seen_list or n != seen_n or first != seen_first or last != seen_last or geo_gen != seen_gen) then
				seen_off, seen_tall, seen_list, seen_n, seen_first, seen_last, seen_gen = off, tall, messages, n, first, last, geo_gen

				local lo, hi = off - tall, off + tall
				local y = 0
				for k = 1, n do
					local v = messages[k]
					local on = (y >= lo and y <= hi)
					if (vis[v] != on) then
						vis[v] = on
						v:SetVisible(on)
					end
					y = y + LabelTall(v)
				end
			end

			self.SelectedText = SelectedText(messages)
			return
		end

		seen_off, seen_tall, seen_list, seen_n, seen_first, seen_last, seen_gen = off, tall, messages, n, first, last, geo_gen

		local y = 0
		local mp = {gui.MouseX() - s.x - self.x, gui.MouseY() - s.y - self.y + self.msgFrame.yOffset}
		local firstx, firsty, lastx, lasty

		if (self.MouseDown[2] > mp[2]) then firstx = mp[1] firsty = mp[2] lastx = self.MouseDown[1] lasty = self.MouseDown[2] else firstx = self.MouseDown[1] firsty = self.MouseDown[2] lastx = mp[1] lasty = mp[2] end

		local text = ''
		for k, v in ipairs(messages) do
			local on = (y >= off - tall and y <= off + tall)
			if (vis[v] != on) then
				vis[v] = on
				v:SetVisible(on)
			end

			if (firsty <= v.y and lasty > v.y + v:GetTall()) then
				v._SelStart = 0
				v._SelEnd = v:GetWide()
			elseif (firsty >= v.y and firsty <= v.y + v:GetTall() - 1) then
				if (lasty > v.y + v:GetTall()) then
					v._SelStart = firstx
					v._SelEnd = v:GetWide()
				else
					if (firstx < lastx) then
						v._SelStart = firstx
						v._SelEnd = lastx
					else
						v._SelStart = lastx
						v._SelEnd = firstx
					end
				end
			elseif (lasty >= v.y and lasty <= v.y + v:GetTall()) then
				if (firsty <= v.y + 10) then
					v._SelStart = 0
					v._SelEnd = lastx
				else
					if (firstx < lastx) then
						v._SelStart = firstx
						v._SelEnd = lastx
					else
						v._SelStart = lastx
						v._SelEnd = firstx
					end
				end
			else
				v._SelStart = 0
				v._SelEnd = 0
			end

			v:UpdateSelection()

			text = text .. v:GetSelText()

			y = y + LabelTall(v)
		end

		self.SelectedText = text
	end

	self.OvermsgFrame.OnMouseWheeled = function(s, ...)
		return self.msgFrame:OnMouseWheeled(...)
	end

	self.OvermsgFrame.OnMousePressed = function(s, b)
		if (b == MOUSE_RIGHT) then
			self:OpenCopyMenu()
			return
		end

		self:CloseCopyMenu()

		local sb = self.msgFrame.scrollBar.scrollButton
		local sbx, sby = sb:CursorPos()

		if (sbx >= 0 and sbx <= sb:GetWide() and sby >= 0 and sby <= sb:GetTall()) then
			sb:OnMousePressed(b)
		else
			self.MouseDown = {gui.MouseX() - self.x - s.x, gui.MouseY() - self.y - s.y + self.msgFrame.yOffset}
			self.Selecting = true
		end
	end

	self.OvermsgFrame.OnMouseReleased = function(s, b)
		self.Selecting = false

		if self._Open then
			self.txtEntry:RequestFocus()
			self.txtEntry:SetCaretPos(utf8_len(self.txtEntry:GetValue()))
		end
	end

	self.txtEntry = vgui.Create('DTextEntry', self)
	self.txtEntry:SetPaintBackground(false)
	self.txtEntry:SetVisible(false)

	self.txtEntry.PaintOver = function(s, w, h)
		if (CHATBOX and CHATBOX.ShouldDraw == false) then return true end

		self:PaintPlayerTokens(s, w)

		if (!s.AutoFillText) then return end

		surface_SetFont(chatfont)

		local x = surface_GetTextSize(s:GetValue())
		local w, h = surface_GetTextSize(s.AutoFillText)

		surface_SetDrawColor(s:GetHighlightColor() or ui.col.SUP)
		surface_DrawRect(x+3, 1, w, h+1)
		surface_SetTextColor(ui.col.White)
		surface_SetTextPos(x+3, 1)
		surface_DrawText(s.AutoFillText)
	end

	self.txtEntry.OnKeyCodeTyped = function(s, c)
		if (c == KEY_C) and (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) then
			if self:CopySelection() then return true end

			-- в буфер уходит чистый SteamID, а не то, что показано в поле
			local clean = chat.ac.StripTokens(s:GetValue())

			if (clean != s:GetValue()) then
				SetClipboardText(clean)

				return true
			end
		end

		if (c == KEY_TAB) then
			if (s:GetValue() == '') then
				self:CycleMode((input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)) and -1 or 1)
			else
				self:AcceptComplete()
			end

			return true
		elseif (c == KEY_RIGHT) and (s:GetCaretPos() == utf8_len(s:GetValue())) then
			self:AcceptComplete()
		elseif (c == KEY_UP) then
			if (not self:MoveComplete(-1)) then
				if (self.History[s.historyPos + 1]) then
					s.historyPos = s.historyPos + 1
					self:RecallHistory(self.History[s.historyPos])
				end
			end
		elseif (c == KEY_DOWN) then
			if (not self:MoveComplete(1)) then
				if (self.History[s.historyPos - 1] or s.historyPos - 1 == 0) then
					s.historyPos = s.historyPos - 1
					self:RecallHistory(self.History[s.historyPos] or '')
				end
			end
		elseif (c == KEY_BACKSPACE) then
			if (s:GetValue() == '') and self:ActiveMode() then
				self:SetMode(nil)
				return true
			end
		elseif (c == KEY_ENTER) then
			self:SendChat(s:GetValue())
		elseif (c == KEY_ESCAPE) then
			self:Close()
			timer.Simple(0, function()
				if IsValid(escapeVGUI) then
					closeESC()
				end
			end)
			-- RunConsoleCommand('cancelselect')
		end
	end

	self.txtEntry.OnLoseFocus = function(s)
		if (input.IsKeyDown(KEY_TAB)) then
			s:RequestFocus()
			s:SetCaretPos( utf8_len(s:GetText()) )
		end
	end

	self.txtEntry.OnTextChanged = function(s)
		local tab = self:GetActiveTab()
		local max = (tab and tab.MaxLength) or 120

		if (utf8_len(chat.ac.StripTokens(s:GetValue())) > max) then
			s:SetValue(utf8_sub(s:GetValue(), 1, max))
			s:SetCaretPos(max)
		end

		if self:TryPrefixMode(s:GetValue()) then return end

		self:UpdateComplete()

		gamemode.Call('ChatTextChanged', s:GetValue())
	end

	self.txtEntry.AllowInput = function(s, char)
		local tab = self:GetActiveTab()

		if (tab and tab.Blocked and tab.Blocked()) then return true end

		if (utf8_len(chat.ac.StripTokens(s:GetValue())) >= ((tab and tab.MaxLength) or 120)) then
			surface.PlaySound('Resource/warning.wav')
			return true
		end
	end

	self.emotes = ui.Create('ui_button', self)

	self.emotes:SetText('')

	self.emotes:SetVisible(false)



	self.emotes.PaintOver = function(s, w, h)

		draw_SimpleText('☺', 'ui.29', 12, 9, ui.col.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) -- gettextsize doesnt work here

	end

	self.emotes.DoClick = function()

		if IsValid(self.emotesList) then

			self.emotesList:AddRecents()

			self.emotesList:SetVisible(not self.emotesList:IsVisible())

		else

			self.emotesList = ui.Create('ba_emotes_list', self)

		end

	end

	self.ACPopup = ui.Create('ba_chat_complete', self)
	self.ACPopup:Setup(self)
	self.ACPopup:SetVisible(false)

	self.ACSel = 1

	self:InitTabs()

	self:PerformLayout(self:GetWide(), self:GetTall())
end

function PANEL:InitTabs()
	self.ActiveTab = chat.TAB_MAIN

	self.Side = {}

	self.Views = {
		[chat.TAB_MAIN] = {ID = chat.TAB_MAIN, frame = self.msgFrame, messages = self._Messages}
	}

	self.TabStrip = vgui.Create('Panel', self)
	self.TabStrip:SetVisible(false)

	self.SideZones = {ui.Create('ui_panel', self), ui.Create('ui_panel', self)}

	for _, zone in ipairs(self.SideZones) do
		zone:SetVisible(false)
		zone:MoveToBack()
	end

	self.SideList = ui.Create('ui_scrollpanel1', self)
	self.SideList:SetPadding(0)
	self.SideList:SetSpacing(3)
	self.SideList:SetScrollSize(2)
	self.SideList:SetVisible(false)

	self.SideAdd = ui.Create('ba_chat_sideadd', self)
	self.SideAdd:Setup(self)
	self.SideAdd:SetVisible(false)

	self.TabButtons = {}

	self:RebuildTabs()
end

function PANEL:SidebarTab(id)
	local tab = chat.Tabs[id or self.ActiveTab]

	return (tab and tab.Sidebar) and tab or nil
end

function PANEL:SideData(id)
	local side = self.Side[id]

	if (not side) then
		side = {list = {}, byKey = {}, hidden = {}}
		self.Side[id] = side
	end

	return side
end

function PANEL:ActiveKey(id)
	id = id or self.ActiveTab

	if (not self:SidebarTab(id)) then return end

	return self:SideData(id).active
end

function PANEL:ActiveConvo(id)
	id = id or self.ActiveTab

	local side = self:SideData(id)

	return side.byKey[side.active or '']
end

function PANEL:GetFadeAlpha()
	if (self._OpenTime) then return math.Clamp((SysTime() - self._OpenTime) / .25, 0, 1) end
	if (self._CloseTime) then return 1 - math.Clamp((SysTime() - self._CloseTime) / .25, 0, 1) end

	return 0
end

function PANEL:GetActiveTab()
	return chat.Tabs[self.ActiveTab]
end

function PANEL:ActiveViewID()
	if self:SidebarTab() then
		return self.ActiveTab .. ':' .. (self:ActiveKey() or '')
	end

	return self.ActiveTab
end

local function SideOwner(id)
	local base = string.match(id, '^(.-):')
	local tab = base and chat.Tabs[base]

	return (tab and tab.Sidebar) and base or nil
end

function PANEL:GetView(id)
	local view = self.Views[id]
	if view then return view end

	local frame = ui.Create('ui_scrollpanel1', self)
	frame:SetPadding(0)
	frame:SetSpacing(0)
	frame:SetScrollSize(2)
	frame:HideScrollbar(not self._Open)
	frame:SetVisible(false)

	view = {ID = id, frame = frame, messages = {}}
	self.Views[id] = view

	self:LayoutView(view)

	self.OvermsgFrame:MoveToFront()
	self.SideList:MoveToFront()
	self.SideAdd:MoveToFront()
	self.TabStrip:MoveToFront()
	self.txtEntry:MoveToFront()
	self.emotes:MoveToFront()

	if IsValid(self.ACPopup) then self.ACPopup:MoveToFront() end
	if IsValid(self.emotesList) then self.emotesList:MoveToFront() end

	return view
end

function PANEL:SideListWidth()
	return math.Clamp(math.floor(self:GetWide() * .3), 130, 200)
end

function PANEL:SideRect()
	local top = 5 + TAB_STRIP_H + 4
	local tall = (self.txtEntry.y or (self:GetTall() - 30)) - top - 5
	local off = self:SideListWidth() + 5

	return 5 + off, top, math.max(self:GetWide() - 10 - off, 60), math.max(tall, 20)
end

function PANEL:ViewBounds(id)
	if SideOwner(id) then return self:SideRect() end

	local top = 5 + TAB_STRIP_H + 4
	local tall = (self.txtEntry.y or (self:GetTall() - 30)) - top - 5

	return 5, top, math.max(self:GetWide() - 10, 60), math.max(tall, 20)
end

function PANEL:ViewRect(id)
	local x, y, w, h = self:ViewBounds(id)

	if SideOwner(id) then
		return x + PM_PAD, y + PM_PAD, math.max(w - PM_PAD * 2, 40), math.max(h - PM_PAD * 2, 20)
	end

	return x, y, w, h
end

function PANEL:LayoutView(view)
	local x, y, w, h = self:ViewRect(view.ID)

	view.frame:SetPos(x, y)
	view.frame:SetSize(w, h)
end

function PANEL:LayoutTabs()
	local x, total = 0, 0

	for _, btn in ipairs(self.TabButtons) do
		total = total + (btn.NatWide or btn:GetWide())
	end

	-- вкладки не помещаются в строку - ужимаем их
	local room = self.TabStrip:GetWide() - math.max(#self.TabButtons - 1, 0) * 4
	local scale = ((room > 0) and (total > room)) and (room / total) or 1

	for _, btn in ipairs(self.TabButtons) do
		btn:SetTall(TAB_STRIP_H - 4)
		btn:SetWide(math.floor((btn.NatWide or btn:GetWide()) * scale))
		btn:SetPos(x, 2)

		x = x + btn:GetWide() + 4
	end
end

function PANEL:TabsKey()
	local key = ''

	for _, tab in ipairs(chat.GetTabs()) do
		if chat.TabVisible(tab) then key = key .. tab.ID .. ';' end
	end

	return key
end

function PANEL:RebuildTabs()
	if (not IsValid(self.TabStrip)) then return end

	for _, btn in ipairs(self.TabButtons) do
		if IsValid(btn) then btn:Remove() end
	end

	self.TabButtons = {}
	self.TabKey = self:TabsKey()

	for _, tab in ipairs(chat.GetTabs()) do
		if (not chat.TabVisible(tab)) then continue end

		local btn = ui.Create('ba_chat_tab', self.TabStrip)
		btn:Setup(self, tab)

		self.TabButtons[#self.TabButtons + 1] = btn
	end

	self:LayoutTabs()

	if (not chat.TabVisible(self:GetActiveTab())) then
		self:SetChatTab(chat.TAB_MAIN)
	end
end

function PANEL:ApplyActiveView()
	local view = self:GetView(self:ActiveViewID())

	self:ClearSelection()

	for _, v in pairs(self.Views) do
		if (v ~= view) then v.frame:SetVisible(false) end
	end

	self.msgFrame = view.frame
	self._Messages = view.messages

	view.frame:SetVisible(true)
	view.frame:HideScrollbar(not self._Open)

	self:ApplySidebar()

	self:InvalidateLayout(true)
	view.frame:SetOffset(math.huge)
end

function PANEL:ApplySidebar()
	local tab = self._Open and self:SidebarTab() or nil
	local shown = tab ~= nil

	self.SideList:SetVisible(shown)
	self.SideAdd:SetVisible(shown and (tab.SidebarAdd ~= nil))
	self.SideZones[1]:SetVisible(shown)
	self.SideZones[2]:SetVisible(shown)

	if shown then
		self.SideAdd:SetText(tab.SidebarAdd or '')
	else
		self:CloseSideOverlay()
	end
end

function PANEL:SetChatTab(id, meta)
	local tab = chat.Tabs[id]
	if (not chat.TabVisible(tab)) then return end

	local wasTab, wasKey = self.ActiveTab, self:ActiveKey()

	if (tab.OnOpen and (wasTab ~= id)) then meta = tab.OnOpen(self, meta) or meta end

	if tab.Sidebar then
		local side = self:SideData(id)
		local key = (meta ~= nil) and chat.ConvoKey(tab, meta) or nil

		if (key and (not side.byKey[key])) then
			local convo = self:GetConvo(id, meta)

			if convo and (convo.time == 0) then convo.time = SysTime() end
		end

		if (key and side.byKey[key]) then
			side.active = key
		elseif (not side.byKey[side.active or '']) then
			side.active = self:LatestConvo(id)
		end

		local convo = side.byKey[side.active or '']
		if convo then convo.unread = false end
	end

	self.ActiveTab = id
	tab.Unread = false

	self:ApplyActiveView()
	self:RefreshSideList()

	if (wasTab == self.ActiveTab) and (wasKey == self:ActiveKey()) then return end

	self.txtEntry:SetText('')
	self.txtEntry:OnTextChanged()

	self:InvalidateLayout(true)
end

function PANEL:LatestConvo(id)
	local best

	for _, convo in ipairs(self:SideData(id).list) do
		if (not best) or (convo.time > best.time) then best = convo end
	end

	return best and best.key
end

function PANEL:GetConvo(id, meta)
	local tab = self:SidebarTab(id)
	if (not tab) then return end

	local key = chat.ConvoKey(tab, meta)
	if (not key) or (key == '') then return end

	local side = self:SideData(id)
	local convo = side.byKey[key]

	if (not convo) then
		convo = side.hidden[key] or {tab = id, key = key, name = key, time = 0}
		side.hidden[key] = nil

		side.byKey[key] = convo
		side.list[#side.list + 1] = convo
	end

	if tab.ConvoSetup then tab.ConvoSetup(convo, meta) end

	return convo
end

function PANEL:CloseConvo(convo)
	if (not convo) then return end

	local side = self:SideData(convo.tab)
	if (not side.byKey[convo.key]) then return end

	local tab = chat.Tabs[convo.tab]

	side.byKey[convo.key] = nil
	side.hidden[convo.key] = convo

	for k, v in ipairs(side.list) do
		if (v == convo) then
			table.remove(side.list, k)

			break
		end
	end

	if (side.active == convo.key) then side.active = self:LatestConvo(convo.tab) end

	if (tab and tab.OnConvoClose) then tab.OnConvoClose(self, convo) end

	if (tab and tab.ForgetOnClose) then
		local view = self.Views[convo.tab .. ':' .. convo.key]

		side.hidden[convo.key] = nil

		if view then
			if IsValid(view.frame) then view.frame:Remove() end

			self.Views[convo.tab .. ':' .. convo.key] = nil
		end
	end

	self:RefreshSideList()
	self:ApplyActiveView()
end

function PANEL:CloseSideOverlay()
	if IsValid(self.SideOverlay) then self.SideOverlay:Remove() end

	self.SideOverlay = nil

	if self._Open then self.txtEntry:RequestFocus() end
end

function PANEL:OpenSideOverlay(class)
	self:CloseSideOverlay()

	local x, y, w, h = self:SideRect()

	local panel = ui.Create(class, self)
	panel:SetSize(w, h)
	panel:SetPos(x, y)
	panel:MoveToFront()

	self.SideOverlay = panel

	return panel
end

function PANEL:OpenConvo(id, meta)
	local convo = self:GetConvo(id, meta)
	if (not convo) then return end

	if (convo.time == 0) then convo.time = SysTime() end

	self:CloseSideOverlay()
	self:SetChatTab(id, convo.key)

	self.txtEntry:RequestFocus()

	return convo
end

function PANEL:StartPM(pl)
	if (not IsValid(pl)) then return end

	return self:OpenConvo(chat.TAB_PM, pl)
end

function PANEL:RefreshSideList()
	if (not IsValid(self.SideList)) then return end

	local tab = self:SidebarTab()

	if (not tab) then
		self.SideListKey = nil

		return
	end

	local side = self:SideData(tab.ID)

	table.sort(side.list, function(a, b) return a.time > b.time end)

	local key = tab.ID .. '|'
	for _, convo in ipairs(side.list) do
		key = key .. convo.key .. ';'
	end

	if (self.SideListKey == key) then return end
	self.SideListKey = key

	for _, child in ipairs(self.SideList:GetCanvas():GetChildren()) do
		child:Remove()
	end

	for _, convo in ipairs(side.list) do
		local row = vgui.Create(tab.SidebarRow or 'ba_chat_pmrow', self.SideList:GetCanvas())
		row:SetTall(tab.SidebarRowTall or 42)
		row:Setup(self, convo, tab)

		self.SideList:AddItem(row)
	end
end

function PANEL:AddTabNotice(id, parts, meta)
	local view = self:RouteView(id, meta)
	if (not view) then return end

	self:AddToView(view, ParseForEmotes(parts)[1])
	self:InvalidateLayout()
end

function PANEL:OnKeyCodePressed(k)
	if (k == KEY_C) and (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) then
		self:CopySelection()
	end
end

function PANEL:HasSelection()
	return isstring(self.SelectedText) and (string.Trim(self.SelectedText) != '')
end

function PANEL:CopySelection()
	if (not self:HasSelection()) then return false end

	SetClipboardText(string.Trim(self.SelectedText))
	surface.PlaySound('garrysmod/content_downloaded.wav')

	self:CloseCopyMenu()

	return true
end

function PANEL:ClearSelection()
	self.Selecting = false
	self.SelectedText = ''

	for _, lbl in ipairs(self._Messages or {}) do
		if marked[lbl] and IsValid(lbl) then lbl:ClearSelection() end
	end

	self:CloseCopyMenu()
end

function PANEL:CloseCopyMenu()
	if IsValid(self.CopyMenu) then self.CopyMenu:Remove() end
end

function PANEL:OpenCopyMenu()
	self:CloseCopyMenu()

	if (not self:HasSelection()) then return end

	local menu = ui.Create('ui_button', self)
	menu:SetFont('ba.chat.PMText')
	menu:SetText('Скопировать')
	menu:SetSize(120, 26)
	menu:SetPos(math.Clamp(gui.MouseX() - self.x, 0, self:GetWide() - 120), math.Clamp(gui.MouseY() - self.y, 0, self:GetTall() - 26))
	menu:MoveToFront()

	menu.Paint = function(s, w, h)
		RNDX.Draw(8, 0, 0, w, h, nil, RNDX.BLUR + RNDX.SHAPE_FIGMA)
		RNDX.Draw(8, 0, 0, w, h, s:IsHovered() and colcopyhover or colcopy, RNDX.SHAPE_FIGMA)
		RNDX.DrawOutlined(8, 0, 0, w, h, colcopyline, 1, RNDX.SHAPE_FIGMA)

		return false
	end

	menu.DoClick = function()
		self:CopySelection()
	end

	menu.Think = function(s)
		if (not self._Open) or (not self:HasSelection()) then s:Remove() end
	end

	self.CopyMenu = menu
end

function PANEL:PerformLayout(w,h)
	w, h = w or self:GetWide(), h or self:GetTall()

	local chip = self:ModeChipWidth()

	self.txtEntry:SetFont(chatfont)
	self.txtEntry:SetPos(5 + chip, h - 25 - 5)
	self.txtEntry:SetSize(math.max(w - 25 - 15 - chip, 40), 25)

	self:LayoutComplete()

	self.emotes:SetSize(25, 25)
	self.emotes:SetPos(w - 25 - 5, h - 25 - 5)

	if IsValid(self.emotesList) then
		self.emotesList:SetSize(185, 220)
		self.emotesList:SetPos(w - self.emotesList:GetWide() - 5, h - self.emotesList:GetTall() - 25 - 10)
	end

	self.btnResize:SetSize(5, 5)
	self.btnResize:SetPos(w - 5, 0)

	if (not self.Views) then
		self.msgFrame:SetPos(5, 5)
		self.msgFrame:SetSize(w - 10, self.txtEntry.y - 10)
		self.OvermsgFrame:SetPos(5, 5)
		self.OvermsgFrame:SetSize(w - 10, self.txtEntry.y - 10)

		return
	end

	self.TabStrip:SetPos(5, 5)
	self.TabStrip:SetSize(w - 10, TAB_STRIP_H)
	self:LayoutTabs()

	for _, view in pairs(self.Views) do
		self:LayoutView(view)
	end

	local x, y, vw, vh = self:ViewRect(self:ActiveViewID())

	self.OvermsgFrame:SetPos(x, y)
	self.OvermsgFrame:SetSize(vw, vh)

	local zx, zy, zw, zh = self:SideRect()
	local lx, lw = 5 + PM_PAD, math.max(self:SideListWidth() - PM_PAD * 2, 40)
	local addH = self.SideAdd:IsVisible() and (PM_ADD_H + 5) or 0

	self.SideZones[1]:SetPos(5, zy)
	self.SideZones[1]:SetSize(self:SideListWidth(), zh)
	self.SideZones[2]:SetPos(zx, zy)
	self.SideZones[2]:SetSize(zw, zh)

	self.SideAdd:SetPos(lx, zy + PM_PAD)
	self.SideAdd:SetSize(lw, PM_ADD_H)

	self.SideList:SetPos(lx, zy + PM_PAD + addH)
	self.SideList:SetSize(lw, math.max(zh - PM_PAD * 2 - addH, 20))

	if IsValid(self.SideOverlay) then
		self.SideOverlay:SetPos(zx, zy)
		self.SideOverlay:SetSize(zw, zh)
	end
end

function PANEL:Think()
	if input.IsKeyDown(KEY_ESCAPE) then
		self:Close()
		-- RunConsoleCommand('cancelselect')
	end

	if (self._Open and self.TabKey and (self.TabKey != self:TabsKey())) then
		self:RebuildTabs()
	end

	if self._Open then self:UnwrapCaretToken() end

	if (!self.Resizing) then return end
	if (!input.IsMouseDown(MOUSE_LEFT)) then
		cvar.SetValue('ChatboxSize', {self:GetWide(), self:GetTall()})
		self.Resizing = false
		return
	end

	local w = math.Clamp(gui.MouseX() - chat.GetChatBoxLeftBound(), 265, ScrW() - 23) + 3
	local h = math.Clamp(chat.GetChatBoxBottomBound() - gui.MouseY(), 155, ScrH() - 23) + 3

	if (x != self:GetWide() or h != self:GetTall()) then
		local newOff = self.msgFrame.yOffset
		if (h < self:GetTall()) then
			newOff = newOff + (self:GetTall() - h)
		end
		self:SetSize(w, h)
		self:SetPos(chat.GetChatBoxPos(w, h))
		self:InvalidateLayout(true)
		self.msgFrame:SetOffset(newOff)
	end
end

local colteamchat = Color(100, 200, 100)
local colglobalchat = Color(255, 255, 255)
local colhint = Color(80, 80, 95)

function PANEL:Paint(w, h)
	self.ShouldDraw = hook.Call('HUDShouldDraw', GAMEMODE, 'Chatbox')
	if (!self.ShouldDraw) then return true end

	local a = self:GetFadeAlpha()

	if (a == 0) then
		return
	end

	draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(color_black, 150 * a))

	local tab = self:GetActiveTab()
	local col = (tab and chat.TabEntryColor(tab, self)) or (self._Team and colteamchat) or colglobalchat
	local x, y, bw, bh = 6, h - 30, w - 43, 25
	local chip = self:ModeChipWidth()

	if (chip > 0) then
		local label, mcol = self:ModeInfo()

		RNDX.Draw(8, x, y, chip - MODE_GAP, bh, ColorAlpha(mcol, 255 * a), RNDX.SHAPE_FIGMA)
		draw.SimpleText(label, 'ba.chat.Tab', x + (chip - MODE_GAP) * .5, y + bh * .5, ColorAlpha(ui.col.White, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	draw.RoundedBox(6, x + chip, y, bw - chip, bh, ColorAlpha(col, 255 * a))

	local status = tab and tab.Status and tab.Status()
	local hint = status or ((self.txtEntry:GetValue() == '') and ((tab and tab.Placeholder) or self:ModePlaceholder()))

	if hint then
		draw.SimpleText(hint, chatfont, x + chip + 4, y + bh * .5, ColorAlpha(colhint, (status and 235 or 165) * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if self:SidebarTab() then self:PaintSideHints(a) end
end

function PANEL:PaintSideHints(a)
	local tab = self:SidebarTab()
	local vx, vy, vw, vh = self:SideRect()
	local lw = self:SideListWidth()
	local empty = #self:SideData(tab.ID).list == 0

	if empty then
		local listY = vy + PM_PAD + (self.SideAdd:IsVisible() and (PM_ADD_H + 5) or 0)

		draw.SimpleText(tab.EmptyText or 'Пусто', 'ba.chat.PMText', 5 + lw * .5, listY + (vy + vh - PM_PAD - listY) * .5, ColorAlpha(ui.col.White, 70 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if self:ActiveKey() or IsValid(self.SideOverlay) then return end

	local hint = empty and tab.NoneText or tab.PickText
	if (not hint) then return end

	draw.SimpleText(hint, chatfont, vx + vw * .5, vy + vh * .5, ColorAlpha(ui.col.White, 80 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:PaintOver(w, h)
end

function PANEL:AddToView(view, parts)
	local frame, messages = view.frame, view.messages

	local strings = ''
	local colors = {}
	local emotes = {}

	table.insert(colors, {Col=Color(200, 200, 200), Pos=1})

	for _,v in ipairs(parts) do
		if !v or v == '' then continue end


		if istable(v) and v.mat != nil then

			strings = strings .. '*'

			emotes[#emotes + 1] = {Emote = v, Pos = utf8_len(strings)}

		elseif (isstring(v) or isnumber(v)) then
			if (v[1] == '>') then
				table.insert(colors, {Col=Color(140, 200, 100), Pos=utf8_len(strings)})
			end
			strings = strings .. v
		elseif isplayer(v) then
			if (utf8_len(strings) == 0) then table.remove(colors, 1) end

			table.insert(colors, {Col=team.GetColor(v:Team()), Pos=utf8_len(strings) + 1})

			strings = strings .. v:Name()
		else
			if (utf8_len(strings) == 0) then table.remove(colors, 1) end
			table.insert(colors, {Col=v:Copy(), Pos=utf8_len(strings) + 1})
		end
	end

	local texts = string.Wrap(chatfont, strings, frame:GetWide() - 5)

	local shouldPopDown
	if (frame:IsAtMaxOffset()) then
		shouldPopDown = true
	end

	local cursnip = 1
	for k, v in ipairs(texts) do
		if (v == '') then continue end

		if (messages[1000]) then messages[1]:Remove() table.remove(messages, 1) end

		local lbl = vgui.Create('ba_chatlabel', frame:GetCanvas())
		lbl:SetFont(chatfont)

		table.insert(messages, lbl)

		for i, l in ipairs(colors) do
			if (l.Pos <= cursnip and (!colors[i+1] or colors[i+1].Pos > cursnip)) then
				lbl:AddColor(1, l.Col)
			elseif (l.Pos >= cursnip and l.Pos < cursnip + utf8_len(v)) then
				lbl:AddColor(l.Pos - cursnip + 1, l.Col)
			end
		end

		for i, l in ipairs(emotes) do
			if (l.Pos >= cursnip and l.Pos < cursnip + #v) then
				lbl:AddEmote(l.Pos - cursnip + 1, l.Emote)
			end
		end

		lbl:SetText(v)
		frame:AddItem(lbl)

		cursnip = cursnip + utf8_len(v)
	end

	if (shouldPopDown) then
		frame.yOffset = math.Clamp(frame:GetCanvas():GetTall() - frame:GetTall(), 0, math.huge)
	end

	return strings
end

function PANEL:RouteView(id, meta)
	local tab = chat.Tabs[id]
	if (not chat.TabVisible(tab)) then return end

	if (not tab.Sidebar) then
		if (self.ActiveTab ~= id) then tab.Unread = true end

		return self:GetView(id)
	end

	local convo = self:GetConvo(id, meta)
	if (not convo) then return end

	convo.time = SysTime()

	if (self.ActiveTab ~= id) then tab.Unread = true end
	if (self.ActiveTab ~= id) or (self:ActiveKey(id) ~= convo.key) then convo.unread = true end

	return self:GetView(id .. ':' .. convo.key), convo
end

function PANEL:AddMessage(...)
	local id, meta, preview, own = chat.TakeTab()
	local parts = ParseForEmotes(...)[1]
	local view, convo

	if id and (id ~= chat.TAB_MAIN) then
		view, convo = self:RouteView(id, meta)
	end

	if (not view) or (not chat.Tabs[id].SkipMain) then
		self:AddToView(self:GetView(chat.TAB_MAIN), parts)
	end

	if view then
		local text = self:AddToView(view, own and ParseForEmotes(own)[1] or parts)

		if convo then
			convo.last = preview or text
			self:RefreshSideList()
		end
	end

	chat.PlaySound()

	self:InvalidateLayout()
end

function PANEL:ActiveMode()
	if (self.ActiveTab != chat.TAB_MAIN) then return end

	return self.ChatMode
end

function PANEL:SetMode(entry)
	self.ChatMode = entry
	self.ModePrefix = nil

	self.txtEntry:SetText('')
	self.txtEntry:OnTextChanged()
	self.txtEntry:SetCaretPos(0)

	self:InvalidateLayout(true)
end

-- // сразу переключает на OOC, ещё один слэш следом - на LOOC
function PANEL:TryPrefixMode(text)
	if (self.ActiveTab ~= chat.TAB_MAIN) then return false end

	local head = self.ModePrefix or ''

	if ((SysTime() - (self.ModePrefixAt or 0)) > 1) then head = '' end

	local prefix = head .. text
	local entry = chat.ac.PrefixMode(prefix)

	if (not entry) then
		self.ModePrefix = nil

		return false
	end

	self:SetMode(entry)

	self.ModePrefix = prefix
	self.ModePrefixAt = SysTime()

	surface.PlaySound('sup/ui/beep.ogg')

	return true
end

function PANEL:RecallHistory(text)
	if chat.IsCommand(text) and self:ActiveMode() then self:SetMode(nil) end

	local s = self.txtEntry

	s:SetText(text)
	s:OnTextChanged()
	s:SetCaretPos(utf8_len(s:GetValue()))
end

function PANEL:CycleMode(dir)
	if (self.ActiveTab != chat.TAB_MAIN) then return end

	local modes = chat.ac.AvailableModes()
	if (#modes == 0) then return end

	local cur = 1

	if self.ChatMode then
		cur = 0

		for k, v in ipairs(modes) do
			if (v.Cmd == self.ChatMode.Name) then cur = k break end
		end
	end

	local mode = modes[((cur - 1 + dir) % #modes) + 1]

	self:SetMode(mode.Cmd and chat.ac.Lookup(mode.Cmd) or nil)

	surface.PlaySound('sup/ui/beep.ogg')
end

function PANEL:ModeInfo()
	local entry = self:ActiveMode()

	if (not entry) then
		local def = chat.ac.Modes[1]

		return def.Label, def.Color
	end

	local def = chat.ac.ModeByCmd(entry.Name)

	return (def and def.Label) or entry.Label, (def and def.Color) or chat.ac.CmdColor
end

function PANEL:ModeChipWidth()
	if (self.ActiveTab != chat.TAB_MAIN) then return 0 end

	local label = self:ModeInfo()

	surface.SetFont('ba.chat.Tab')

	return surface.GetTextSize(label) + 24 + MODE_GAP
end

function PANEL:ModePlaceholder()
	if (self.ActiveTab != chat.TAB_MAIN) then return end

	local entry = self:ActiveMode()

	if (not entry) then return 'Tab — режим чата' end
	if (not entry.Args[1]) then return end

	return ba.str.Capital(entry.Args[1].Label) .. '…'
end

function PANEL:ResolveIDs()
	local s = self.txtEntry
	local text = s:GetValue()

	if self.NoResolve and (not string.find(text, self.NoResolve, 1, true)) then
		self.NoResolve = nil
	end

	local fixed, undone = chat.ac.ResolveIDs(text, self.NoResolve)

	if undone then self.NoResolve = undone end
	if (fixed == text) then return end

	local caret = s:GetCaretPos() + (utf8_len(fixed) - utf8_len(text))

	s:SetText(fixed)
	s:SetCaretPos(math.Clamp(caret, 0, utf8_len(fixed)))
end

-- Ник[STEAM_0:1:1] рисуется плашкой поверх нативного текста: ник тёмный, айди приглушённый
function PANEL:PaintPlayerTokens(s, wide)
	local text = s:GetValue()

	if (not string.find(text, '%[STEAM', 1)) then return end

	surface_SetFont(chatfont)

	local full, tall = surface_GetTextSize(text)

	if (full + 6 > wide) then return end

	local init = 1

	while true do
		local first, last = string.find(text, chat.ac.TOKEN_PATTERN, init)
		if (not first) then return end

		local space = string.find(string.sub(text, 1, first - 1), '%s[^%s]*$')
		local from = (space and space + 1) or 1

		local name = string.sub(text, from, first - 1)
		local id = string.sub(text, first, last)

		local x = surface_GetTextSize(string.sub(text, 1, from - 1)) + 3
		local nw = surface_GetTextSize(name)
		local iw = surface_GetTextSize(id)

		RNDX.Draw(4, x - 3, 2, nw + iw + 6, tall - 2, coltokenbg, RNDX.SHAPE_FIGMA)
		RNDX.DrawOutlined(4, x - 3, 2, nw + iw + 6, tall - 2, coltokenline, 1, RNDX.SHAPE_FIGMA)

		surface_SetTextColor(coltokenname)
		surface_SetTextPos(x, 1)
		surface_DrawText(name)

		surface_SetTextColor(coltokenid)
		surface_SetTextPos(x + nw, 1)
		surface_DrawText(id)

		init = last + 1
	end
end

-- каретка зашла в Ник[STEAM_0:1:1] - убираем айди, чтобы ник правился как обычный текст
function PANEL:UnwrapCaretToken()
	local s = self.txtEntry
	local text = s:GetValue()

	if (not string.find(text, '%[STEAM', 1)) then return end

	local caret = #utf8_sub(text, 1, s:GetCaretPos())
	local init = 1

	while true do
		local first, last = string.find(text, chat.ac.TOKEN_PATTERN, init)
		if (not first) then return end

		local space = string.find(string.sub(text, 1, first - 1), '%s[^%s]*$')
		local from = (space and space + 1) or 1

		if (caret > from) and (caret < last) then
			local id = string.sub(text, first + 1, last - 1)
			local source = chat.ac.TokenSource[id] or string.sub(text, from, first - 1)
			local head = string.sub(text, 1, from - 1) .. source

			self.NoResolve = source

			s:SetText(head .. string.sub(text, last + 1))
			s:OnTextChanged()
			s:SetCaretPos(utf8_len(head))

			return
		end

		init = last + 1
	end
end

function PANEL:UpdateComplete()
	if (not IsValid(self.ACPopup)) then return end

	local tab = self:GetActiveTab()
	local s = self.txtEntry

	if (tab and tab.NoAutoFill) then
		self.AC = nil
		self.ACSel = 1
		s.AutoFillText = nil

		self.ACPopup:SetVisible(false)

		return
	end

	self:ResolveIDs()

	local prev = self.AC and self.AC.Suggestions[self.ACSel or 1]
	local ctx = chat.ac.Analyze(s:GetValue(), self:ActiveMode())

	self.AC = ctx
	self.ACSel = 1

	if prev then
		for k, v in ipairs(ctx.Suggestions) do
			if (v.Insert == prev.Insert) then
				self.ACSel = k

				break
			end
		end
	end

	self:UpdateGhost()
	self:LayoutComplete()
end

-- в сообщении подставляем только ник, в тексте админ-команд (причина, сообщение) - вместе со SteamID
function PANEL:CompleteValue(ctx, item)
	if ctx.NoSpace and (not ctx.FullToken) then return item.Text end

	return item.Insert
end

function PANEL:UpdateGhost()
	local s = self.txtEntry
	local ctx = self.AC
	local item = ctx and ctx.Suggestions[self.ACSel or 1]

	s.AutoFillText = nil

	if (not item) or (not item.Insert) or (ctx.Token == '') then return end
	if (s:GetCaretPos() < utf8_len(s:GetValue())) then return end

	local value = self:CompleteValue(ctx, item)
	local len = utf8_len(ctx.Token)

	if (chat.ac.Lower(utf8_sub(value, 1, len)) != chat.ac.Lower(ctx.Token)) then return end

	local rest = utf8_sub(value, len + 1)

	if (rest != '') then s.AutoFillText = rest end
end

function PANEL:LayoutComplete()
	if (not IsValid(self.ACPopup)) then return end

	self.ACPopup:Update(self._Open and self.AC or nil, self.ACSel or 1, 6, self.txtEntry.y - 4, math.max(self:GetWide() - 43, 120))
end

function PANEL:MoveComplete(dir)
	local ctx = self.AC
	if (not ctx) or (#ctx.Suggestions == 0) then return false end

	self.ACSel = ((self.ACSel or 1) - 1 + dir) % #ctx.Suggestions + 1

	self:UpdateGhost()
	self:LayoutComplete()

	return true
end

function PANEL:AcceptComplete(strict)
	local ctx = self.AC
	if (not ctx) then return false end

	local s = self.txtEntry
	local item = ctx.Suggestions[self.ACSel or 1]

	if (ctx.Stage == 'cmd') then
		local entry = (item and item.Cmd) or chat.ac.Lookup(ctx.Token)
		if (not entry) then return false end

		local target = chat.ac.TabByCmd(entry.Name)

		if target and chat.TabVisible(chat.Tabs[target]) then
			self:SetMode(nil)
			self:SetChatTab(target)

			return true
		end

		if chat.ac.ModeByCmd(entry.Name) then
			self:SetMode(entry)

			return true
		end

		if strict and (#entry.Args == 0) and (string.lower(ctx.Token) == entry.Name) then return false end

		s:SetText(ctx.Head .. entry.Name .. ' ')
		s:OnTextChanged()
		s:SetCaretPos(utf8_len(s:GetValue()))

		return true
	end

	if (not item) or (not item.Insert) then return false end
	if (ctx.Token == '') and ctx.NoSpace then return false end
	if strict and ctx.NoSpace then return false end

	if ctx.Cmd and (ctx.Cmd.Name == 'pm') and (ctx.ArgIndex == 1) and IsValid(item.Player) then
		self:SetMode(nil)
		self:StartPM(item.Player)

		return true
	end

	local value = self:CompleteValue(ctx, item)

	if strict and (chat.ac.Lower(value) == chat.ac.Lower(ctx.Token)) then return false end

	-- выбран из списка, а не вставлен айди: откатывать будем к нику
	if IsValid(item.Player) then chat.ac.TokenSource[item.Player:SteamID()] = nil end

	s:SetText(ctx.Head .. value .. ' ')
	s:OnTextChanged()
	s:SetCaretPos(utf8_len(s:GetValue()))

	return true
end

function PANEL:SendChat(text)
	if string.match(string.lower(string.Trim(text)), '^[/!]gang$') and chat.TabVisible(chat.Tabs[chat.TAB_GANG]) then
		self:SetMode(nil)
		self:SetChatTab(chat.TAB_GANG)
		self.txtEntry:SetText('')
		self.txtEntry:OnTextChanged()

		return
	end

	local tab = self:GetActiveTab()
	local mode = self:ActiveMode()

	if mode and (not chat.IsCommand(text)) then
		text = string.Trim(text)

		if (text == '') and (#mode.Args > 0) then
			self:Close()
			return
		end

		text = '/' .. mode.Name .. ((text == '') and '' or (' ' .. text))
	end

	if (string.Trim(text) != '') then
		table.insert(self.History, 1, text)
	end

	text = chat.ac.StripTokens(text)

	if (tab and tab.OnSend) then
		if (string.Trim(text) == '') then
			self:Close()
			return
		end

		local keepOpen = tab.OnSend(self, text)

		if keepOpen then
			self.txtEntry:SetText('')
			self.txtEntry:OnTextChanged()
			self.txtEntry.historyPos = 0

			return
		end
	else
		RunConsoleCommand('say' .. ((self._Team and '_team') or ''), text)
	end

	self:Close()
end

function PANEL:Open(tm)
	if (CHATBOX and CHATBOX.ShouldDraw == false) then return end -- Don't open if we can't draw!

	self._Open = true
	self._OpenTime = SysTime()
	self._CloseTime = nil

	self._Team = tm
	gamemode.Call('StartChat')

	self:MakePopup()
	self:MoveToFront()

	self.txtEntry:SetVisible(true)
	self.txtEntry:RequestFocus()
	self.txtEntry.historyPos = 0

	self:SetMode(nil)

	if IsValid(self.emotesList) then

		self.emotesList:SetVisible(false)

	end

	self.emotes:SetVisible(true)

	self:RebuildTabs()

	self.TabStrip:SetVisible(true)
	self.TabStrip:MoveToFront()

	self:ApplySidebar()

	self.msgFrame:HideScrollbar(false)
end

function PANEL:Close()
	if (!self._Open) then return end

	if (self.ForceOpen) then
		gamemode.Call('FinishChat')
		gamemode.Call('ChatTextChanged', '')
		self.txtEntry:SetText('')

		return
	end

	self:CloseCopyMenu()
	self:CloseSideOverlay()

	self:SetChatTab(chat.TAB_MAIN)

	if IsValid(self.ACPopup) then self.ACPopup:SetVisible(false) end

	self._Open = false
	self._OpenTime = nil
	self._CloseTime = SysTime()

	self.msgFrame.yOffset = math.Clamp((self.msgFrame:GetCanvas():GetTall() - self.msgFrame:GetTall()), 0, math.huge)
	self.msgFrame:InvalidateLayout()
	self.msgFrame:HideScrollbar(true)

	gamemode.Call('FinishChat')

	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	gamemode.Call('ChatTextChanged', '')

	self.txtEntry:SetVisible(false)
	self.txtEntry:SetText('')
	self.txtEntry:OnTextChanged()

	if IsValid(self.emotesList) then

		self.emotesList:SetVisible(false)

	end

	self.emotes:SetVisible(false)

	self:ApplySidebar()

	timer.Simple(.25, function()
		if IsValid(self) and (not self._Open) then
			self.TabStrip:SetVisible(false)
		end
	end)

	self:MoveToBack()
end

derma.DefineControl('ba_chatbox', 'Badmin Chatbox', PANEL, 'EditablePanel')

if (CHATBOX) then CHATBOX:Remove() CHATBOX = ba.CreateChatBox() end
