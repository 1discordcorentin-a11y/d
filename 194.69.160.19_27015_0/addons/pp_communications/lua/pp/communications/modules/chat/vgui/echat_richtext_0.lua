-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/vgui/echat_richtext.lua
local presentation = PPGM.Library.Presentation
local clamp = math.Clamp
local max, min = math.max, math.min
local random = math.random

local shadow_clr = Color(0,0,0)
local mat_shadow_clr = Color(0,0,0, 200)

local TypeHandlers = {}

local function RegisterType(name, handler)
	TypeHandlers[name] = handler
end

local function GetTypeHandler(name)
	return TypeHandlers[name]
end

local function isPointInRect(x, y, rx, ry, rw, rh)
    return x >= rx and y >= ry and x < rx + rw and y < ry + rh
end

local function GetIndexFromX(text, font, x)
	surface.SetFont(font)
	local px = 0
	local i = 0
	for _, code in utf8.codes(text) do
		i = i + 1
		local w = surface.GetTextSize(utf8.char(code))
		if x >= px and x <= px + w then
			return i
		end
		px = px + w
	end
	return nil
end

local function GetOffsetFromX(text, font, x)
	surface.SetFont(font)
	local px = 0
	for _, code in utf8.codes(text) do
		local w = surface.GetTextSize(utf8.char(code))
		if x >= px and x <= px + w then
			return px
		end
		px = px + w
	end
	return 0
end

local function DrawSelectionBox(ctx, selection_color)
	if not ctx.is_selected then return end

	local x, y, w, h = ctx.x, ctx.y, ctx.w, ctx.h
	local sel_start, sel_end = ctx.sel_start, ctx.sel_end

	if ctx.is_startword and ctx.is_endword then
		local offset_start, offset_end
		if not ctx.reversed then
			offset_start = sel_start.offset_x or 0
			offset_end = w - (sel_end.offset_x or w)
		else
			offset_start = sel_end.offset_x or 0
			offset_end = w - (sel_start.offset_x or w)
		end
		draw.RoundedBox(0, x + offset_start, y, w - offset_start - offset_end, h, selection_color)
	elseif ctx.is_startword then
		local offset = sel_start.offset_x or 0
		if ctx.reversed then
			draw.RoundedBox(0, x, y, offset, h, selection_color)
		else
			draw.RoundedBox(0, x + offset, y, w - offset, h, selection_color)
		end
	elseif ctx.is_endword then
		local offset = sel_end.offset_x or 0
		if ctx.reversed then
			draw.RoundedBox(0, x + offset, y, w - offset, h, selection_color)
		else
			draw.RoundedBox(0, x, y, offset, h, selection_color)
		end
	else
		draw.RoundedBox(0, x, y, w, h, selection_color)
	end
end

RegisterType("text", {
	hasSize = true,
	selectable = true,
	draw = function(panel, item, ctx)
		if ctx.bg_col then
			draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.bg_col)
		end
		DrawSelectionBox(ctx, ctx.selection_color)

		if (ctx.color.r + ctx.color.g + ctx.color.b) / 3 > 50 then
			panel:PaintTextpart(item[2].text, ctx.font, ctx.x + 1 + ctx.offsetX, ctx.y + 1 + ctx.offsetY, shadow_clr)
		end
		panel:PaintTextpart(item[2].text, ctx.font, ctx.x + ctx.offsetX, ctx.y + ctx.offsetY, ctx.color)
	end,
	toText = function(item, data)
		if data and (data.is_start or data.is_end) then
			local text = item[2].text
			if data.is_start and data.is_end then
				if data.reversed then
					return utf8.sub(text, data["end"].offset_i + 1, data["start"].offset_i)
				else
					return utf8.sub(text, data["start"].offset_i + 1, data["end"].offset_i)
				end
			elseif data.is_start then
				local offset = data["start"].offset_i
				if data.reversed then
					return utf8.sub(text, offset + 1, -1)
				else
					return utf8.sub(text, 1, offset)
				end
			elseif data.is_end then
				local offset = data["end"].offset_i
				if data.reversed then
					return utf8.sub(text, offset + 1, -1)
				else
					return utf8.sub(text, 1, offset)
				end
			end
		end
		return item[2].text
	end
})

local function drawImageType(panel, item, ctx)
	if ctx.bg_col then
		draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.bg_col)
	end
	if ctx.is_selected then
		draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.selection_color)
	end

	surface.SetMaterial(item[2].mat)
	surface.SetDrawColor(mat_shadow_clr)
	surface.DrawTexturedRect(ctx.x + ctx.offsetX + 1, ctx.y + ctx.offsetY + 1, item[2].w, item[2].h)
	surface.SetDrawColor(ctx.color)
	surface.DrawTexturedRect(ctx.x + ctx.offsetX, ctx.y + ctx.offsetY, item[2].w, item[2].h)
end

RegisterType("pp_vanish", {
	hasSize = true,
	selectable = false,
	draw = function(_, item, ctx)
		if not PPStaffSafety or not PPStaffSafety.CanSeeVanish(LocalPlayer()) then return end
		PP.UI.DrawIcon("camouflage", ctx.x + ctx.offsetX, ctx.y + ctx.offsetY, item[2].h, PP.UI.Color("secondary"))
	end,
	toText = function() return "" end
})

RegisterType("image", {
	hasSize = true,
	selectable = true,
	draw = drawImageType,
	toText = function(item) return "" end
})

RegisterType("emoji", {
	hasSize = true,
	selectable = true,
	draw = drawImageType,
	toText = function(item) return ":" .. item[2].name .. ":" end
})

RegisterType("blank", {
	hasSize = true,
	selectable = true,
	draw = function(panel, item, ctx)
		if ctx.bg_col then
			draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.bg_col)
		end
		if ctx.is_selected then
			draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.selection_color)
		end
	end,
	toText = function(item) return " " end
})

RegisterType("gap", {
	hasSize = true,
	selectable = false,
	draw = function(panel, item, ctx) end,
	toText = function(item)
		return item[2].use_as_newline and "\n" or ""
	end
})

RegisterType("separator", {
	hasSize = true,
	selectable = true,
	draw = function(panel, item, ctx)
		if ctx.bg_col then
			draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.bg_col)
		end
		if ctx.is_selected then
			draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.selection_color)
		else
			draw.RoundedBox(0, ctx.x, ctx.y + ctx.h * 0.5 + ctx.offsetY - 2, ctx.w - 10, ctx.h * 0.25, ctx.color)
		end
	end,
	toText = function(item) return "\n" end
})

RegisterType("panel", {
	hasSize = true,
	selectable = true,
	draw = function(panel, item, ctx)
		if ctx.bg_col then
			draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.bg_col)
		end
		if ctx.is_selected then
			draw.RoundedBox(0, ctx.x, ctx.y, ctx.w, ctx.h, ctx.selection_color)
		end
		item[2].panel:SetPos(ctx.x, ctx.y)
		item[2].panel:SetVisible(true)
	end,
	toText = function(item) return "" end
})

RegisterType("color", {
	hasSize = false,
	apply = function(item, ctx) ctx.color = item[2].clr end
})

RegisterType("bg_col", {
	hasSize = false,
	apply = function(item, ctx) ctx.bg_col = item[2].clr end
})

RegisterType("rainbow", {
	hasSize = false,
	apply = function(item, ctx)
		ctx.color = HSVToColor((CurTime() * item[2].speed + item[2].offset) % 360, 1, 1)
	end
})

RegisterType("shaking", {
	hasSize = false,
	apply = function(item, ctx)
		local value = item[2].speed
		if value == 0 then
			ctx.offsetX, ctx.offsetY = 0, 0
		else
			ctx.offsetX = random(-value, value)
			ctx.offsetY = random(-value, value)
		end
	end
})

RegisterType("font", {
	hasSize = false,
	apply = function(item, ctx) ctx.font = item[2].font end
})

RegisterType("clickable", {
	hasSize = false,
	apply = function(item, ctx)
		if item[2].fn then
			ctx.clickable = { fn = item[2].fn, key = item[2].key }
		else
			ctx.clickable = nil
		end
	end
})

PANEL = {}
function PANEL:Init()
	local clr = echat.addon:GetColors()
	self.selection_color = clr.main.text_selection
	self.default_color = clr.main.text

	self:SetMouseInputEnabled(true)
	self.mx_start, self.my_start, self.mx_end, self.my_end = nil

	self.sepwide = 18

	self.should_draw = true
	self.lines = {}
	self.maxlines = false
	self.curwide = 0
	self.margin = 5
	self.line_space_y = echat.addon:GetVar("chat_spacey") or 1

  	self.maxwide = 0

	self.fontInternal = nil
	self.font = echat:AdaptiveFont("echat", 16, 500)

	self.scroll = 0
	self.max_tall = 0
	self.batch_mode = false
	self.line_heights = {}
	self.lineBottoms = {}
	self.trimmedHeight = 0

	self.render_ctx = {
		x = 0, y = 0, w = 0, h = 0,
		color = nil, bg_col = nil, font = nil,
		offsetX = 0, offsetY = 0,
		is_selected = false,
		is_startword = false,
		is_endword = false,
		reversed = false,
		sel_start = nil,
		sel_end = nil,
		selection_color = nil,
		clickable = nil
	}

	self.pnlCanvas = vgui.Create( "Panel", self )

	self.pnlCanvas.OnMousePressed = function( self, code ) self:GetParent():OnMousePressed( code ) end
	self.pnlCanvas:SetMouseInputEnabled( true )
	self.pnlCanvas.PerformLayout = function( pnl )
		self.pnlCanvas.VBar = self.vBar
		self.pnlCanvas.OnMouseReleased = function(pnl, code) self:OnMouseReleased(code) end

		self:_PerformLayout()
		self:InvalidateParent()
	end

	self.VBar = vgui.Create( "PP.Presentation.scrollbar", self )
	self.VBar:Dock( RIGHT )
	self.VBar:SetSpeed(6)
	self.VBar:SetSoftness(0.1)
	self.VBar:SetColor(clr.main.accent)

	self.sel_start = nil
	self.sel_end = nil
	self.selected = {}

	local selected = self.selected
	local lines = self.lines
	local sel_start = self.sel_start
	local sel_end = self.sel_end

	local spacer, ctall = surface.GetTextSize( " " )

	local bottoms = self.lineBottoms
	self.pnlCanvas.CalculateMaxTall = function()
		local count = #lines
		if count == 0 then return 0 end

		return math.ceil(bottoms[count] - self.trimmedHeight + count * self.line_space_y)
	end

	local line_heights = self.line_heights

	self.pnlCanvas.Paint = function(pnl, width, height)
		local has_selection = self.mx_start and self.my_start and self.mx_end and self.my_end

		if has_selection then
			table.Empty(selected)
		end

		local scroll = self.VBar:GetScroll()
		local panel_tall = self:GetTall()
		local visible_top = scroll - 20
		local visible_bottom = scroll + panel_tall

		local bg_col = nil
		local color = self.default_color
		local font = self.font
		local offsetX, offsetY = 0, 0
		local clickable_context = nil
		local selection_color = self.selection_color
		local ctx = self.render_ctx

		local mx, my
		if self.should_draw then
			mx, my = gui.MouseX(), gui.MouseY()
			mx, my = pnl:ScreenToLocal(mx, my)
		end

		self.sepwide = spacer
		local first, last = 1, #lines
		local spacing, skipped = self.line_space_y, self.trimmedHeight
		while first <= last do
			local index = math.floor((first + last) / 2)
			if bottoms[index] - skipped + (index - 1) * spacing < visible_top then
				first = index + 1
			else
				last = index - 1
			end
		end
		local liney = (bottoms[first - 1] or skipped) - skipped + (first - 1) * spacing
		for l_n = first, #lines do
			if liney > visible_bottom and not has_selection then break end
			local l_v, line_h = lines[l_n], line_heights[l_n]
			local line_bottom = liney + line_h

			local should_draw = (liney <= visible_bottom and line_bottom >= visible_top) and self.should_draw
			local lastx = 0
			local h = line_h

			for i_n = 1, #l_v do
				local i_v = l_v[i_n]
				local text_type = i_v[1]
				local w = i_v[2].w or 0

				local is_selected, reversed, is_startword, is_endword = false, false, false, false
				if has_selection and sel_start and sel_end then
					local start_line, end_line = sel_start.line, sel_end.line
					local start_pos, end_pos = sel_start.pos, sel_end.pos

					if start_line > end_line or (start_line == end_line and start_pos > end_pos) then
						start_line, end_line = end_line, start_line
						start_pos, end_pos = end_pos, start_pos
						reversed = true
					elseif start_pos == end_pos and start_line == end_line then
						if (sel_start.offset_i or 0) >= (sel_end.offset_i or 0) then
							reversed = true
						end
					end

					if l_n >= start_line and l_n <= end_line and
					   (l_n ~= end_line or i_n <= end_pos) and
					   (l_n ~= start_line or i_n >= start_pos) then
						is_selected = true
						is_startword = (sel_start.line == l_n and sel_start.pos == i_n)
						is_endword = (sel_end.line == l_n and sel_end.pos == i_n)
					end
				end

				local handler = GetTypeHandler(text_type)
				if handler then
					if handler.hasSize then
						if should_draw and handler.draw then
							ctx.x = lastx
							ctx.y = liney
							ctx.w = w
							ctx.h = h
							ctx.color = color
							ctx.bg_col = bg_col
							ctx.font = i_v[2].font or font
							ctx.offsetX = offsetX
							ctx.offsetY = offsetY
							ctx.is_selected = is_selected
							ctx.is_startword = is_startword
							ctx.is_endword = is_endword
							ctx.reversed = reversed
							ctx.sel_start = sel_start
							ctx.sel_end = sel_end
							ctx.selection_color = selection_color
							ctx.clickable = clickable_context
							handler.draw(self, i_v, ctx)
						end
					elseif handler.apply then
						ctx.color = color
						ctx.bg_col = bg_col
						ctx.font = font
						ctx.offsetX = offsetX
						ctx.offsetY = offsetY
						ctx.clickable = clickable_context
						handler.apply(i_v, ctx)
						color = ctx.color
						bg_col = ctx.bg_col
						font = ctx.font
						offsetX = ctx.offsetX
						offsetY = ctx.offsetY
						clickable_context = ctx.clickable
					end
				end

				if should_draw and mx then
					if isPointInRect(mx, my, lastx, liney, w, h) then
						if clickable_context then
							pnl:SetCursor("hand")
							if self.lmb_clicked then
								clickable_context.fn(i_v)
								self.lmb_clicked = false
							end
						else
							pnl:SetCursor("beam")
						end
					end

					if has_selection then
						if isPointInRect(self.mx_start, self.my_start, lastx, liney, w, h) then
							if text_type == "text" then
								local ind = GetIndexFromX(i_v[2].text, font, self.mx_start - lastx)
								if ind then
									if not reversed then ind = ind - 1 end
									local subbed = utf8.sub(i_v[2].text, 1, ind)
									sel_start = {
										line = l_n, pos = i_n, offset_i = ind,
										offset_x = presentation.util:TextSize(subbed, font)
									}
								end
							else
								sel_start = {line = l_n, pos = i_n}
							end
						end

						if isPointInRect(self.mx_end, self.my_end, lastx, liney, w, h) then
							if text_type == "text" then
								local ind = GetIndexFromX(i_v[2].text, font, self.mx_end - lastx)
								if ind then
									if reversed then ind = ind - 1 end
									local subbed = utf8.sub(i_v[2].text, 1, ind)
									sel_end = {
										line = l_n, pos = i_n, offset_i = ind,
										offset_x = presentation.util:TextSize(subbed, font)
									}
								end
							else
								sel_end = {line = l_n, pos = i_n}
							end
						end
					end
				end

				if is_selected then
					if is_startword or is_endword then
						local news_tbl = {}
						presentation:SafeMerge(news_tbl, i_v, true)
						news_tbl.data = {
							start = is_startword and sel_start or nil,
							["end"] = is_endword and sel_end or nil,
							is_start = is_startword,
							is_end = is_endword,
							reversed = is_startword and not reversed or reversed
						}
						selected[#selected + 1] = news_tbl
					else
						if istable(i_v[2]) then
							i_v[2].line = l_n
						end
						selected[#selected + 1] = i_v
					end
				end

				lastx = lastx + w
			end

			liney = line_bottom + self.line_space_y
		end

		if not has_selection then
			sel_start = nil
			sel_end = nil
		end
	end

end

function PANEL:DataToText(data)
	local result = ""
	for i_n = 1, #data do
		local i_v = data[i_n]
		local text_type = i_v[1]
		local handler = GetTypeHandler(text_type)

		if handler and handler.toText then
			result = result .. handler.toText(i_v, i_v["data"])
		end
	end
	return result
end

local function dropPanels(line)
	for _, entry in ipairs(line) do
		if entry[1] == "panel" and IsValid(entry[2].panel) then entry[2].panel:Remove() end
	end
end

function PANEL:SetMaximumLines(num)
	self.maxlines = num and math.max(1, math.floor(num)) or false
	local count = #self.lines
	if not self.maxlines or count <= self.maxlines then return end
	-- En cas de réduction de la limite, conserver en place les lignes les plus récentes.
	local removed = count - self.maxlines
	self.trimmedHeight = self.lineBottoms[removed]
	for i = 1, removed do dropPanels(self.lines[i]) end
	for i = 1, self.maxlines do
		self.lines[i] = self.lines[i + removed]
		self.line_heights[i] = self.line_heights[i + removed]
		self.lineBottoms[i] = self.lineBottoms[i + removed]
	end
	for i = self.maxlines + 1, count do
		self.lines[i], self.line_heights[i], self.lineBottoms[i] = nil, nil, nil
	end
	if not self.batch_mode then self:_PerformLayout() end
end

function PANEL:BeginBatch()
	self.batch_mode = true
end

function PANEL:EndBatch()
	self.batch_mode = false
	self:_PerformLayout()
end

function PANEL:GetSelectedText()
	if table.IsEmpty(self.selected) then return end
	return self:DataToText(self.selected)
end

function PANEL:GetText()
	local result = ""
	local l_n, l_v
	for l_n=1, #self.lines do
		l_v = self.lines[l_n]
		result = result .. self:DataToText(l_v)
	end
	return result
end

function PANEL:CopySelectedToClipboard(notify)
	local text = self:GetSelectedText()
	if text then
		SetClipboardText(text)
		self:ClearSelection()

		if notification and notify then
			notification.AddLegacy(echat.addon:Translate("copied_to_clipboard"), NOTIFY_GENERIC, 3)
			chat.PlaySound()
		end
	end
end

function PANEL:OnKeyCodePressed(code)
	if (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) and (code == KEY_C) then
		self:CopySelectedToClipboard(true)
	end
end

function PANEL:UpdateCanvasTall()
	local pnl = self:GetCanvas()
	local liney = pnl:CalculateMaxTall()
	if liney ~= self.max_tall then
		self.max_tall = liney
		pnl:SetTall(liney)
	end
end

function PANEL:SizeToContents()
	self:SetSize( self.pnlCanvas:GetSize() )
end

function PANEL:GetVBar()
	return self.VBar
end

function PANEL:GetCanvas()
	return self.pnlCanvas
end

function PANEL:InnerWidth()

	return self:GetCanvas():GetWide()

end

function PANEL:GetContentWide()
  return self.maxwide
end

function PANEL:SetW(w)
  self:SetWide(w)
  self:GetCanvas():SetWide(w)
end

function PANEL:Rebuild()

	if ( self.m_bNoSizing && self:GetCanvas():GetTall() < self:GetTall() ) then
		self:GetCanvas():SetPos( 0, (self:GetTall()-self:GetCanvas():GetTall()) * 0.5 )
	end

end

function PANEL:_PerformLayout()

	self:UpdateCanvasTall()

	self.scroll = self.VBar:GetScroll()
	local vbarvisible = self.VBar:IsVisible()

	if self.PerformLayout then
		self:PerformLayout()
	end

	local Wide = self:GetWide()
	local YPos = 0

	self.pnlCanvas:SetTall( self.max_tall )

	self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
	YPos = self.VBar:GetOffset()
	self.pnlCanvas:SetWide( Wide )

	self.VBar:SetScroll(self.scroll)
	self:OnVScroll(self.VBar:GetOffset())
	self.VBar:SetVisible( vbarvisible )
end

function PANEL:OnMouseWheeled( dlta )
	if not self.VBar:IsEnabled() then return end
	return self.VBar:OnMouseWheeled( dlta )
end

function PANEL:OnVScroll( iOffset )
	if self.max_tall < self:GetTall() then
		self.pnlCanvas:SetPos( 0, self:GetTall()-self.max_tall )
	else
		self.pnlCanvas:SetPos( 0, iOffset )
	end
	self.scroll = -iOffset
end

function PANEL:Clear()

	return self.pnlCanvas:Clear()

end

function PANEL:GotoTextEnd()
	self.VBar:SetScroll( self.pnlCanvas:GetTall()-self:GetTall() )
	self.scroll = self.VBar:GetScroll()
end

function PANEL:SetVerticalScrollbarEnabled( bool )
	self.VBar:SetEnabled( bool )
	self.VBar:SetVisible( bool )
end

function PANEL:SetFontInternal( font )
	self:InsertFontChange( font )
	self.fontInternal = font
end

local function usableWidth(self)
	return max(1, self:GetWide() - self.margin * 2 - self.VBar:GetWide())
end

local function startLine(self)
	local index = #self.lines + 1
	self.lines[index] = {}
	self.line_heights[index] = 0
	self.lineBottoms[index] = self.lineBottoms[index - 1] or self.trimmedHeight
end

local function extendLine(self, item, height)
	local index = #self.lines
	local line = self.lines[index]
	line[#line + 1] = item
	local extra = height - self.line_heights[index]
	if extra > 0 then
		self.line_heights[index] = height
		self.lineBottoms[index] = self.lineBottoms[index] + extra
	end
end

function PANEL:AppendItem(item)
	if isstring(item) then return self:AppendText(item) end
	if #self.lines == 0 then startLine(self) end
	local data = item[2]
	local width = istable(data) and data.w or 0
	local height = istable(data) and data.h or draw.GetFontHeight(self.fontInternal or self.font)
	local available = usableWidth(self)
	if self.pendingBreak or (width > 0 and self.curwide > 0 and self.curwide + width > available) then
		startLine(self)
		self.curwide = 0
		self.pendingBreak = nil
	end
	if item[1] == "gap" and data.use_as_newline then
		self.pendingBreak = true
		width = 0
	end
	self.curwide = self.curwide + width
	extendLine(self, item, height)
	self.maxwide = max(self.curwide, self.maxwide)
	if self.maxlines and #self.lines > self.maxlines then
		local removed = table.remove(self.lines, 1)
		table.remove(self.line_heights, 1)
		self.trimmedHeight = table.remove(self.lineBottoms, 1)
		dropPanels(removed)
	end
	if not self.batch_mode then self:_PerformLayout() end
end

function PANEL:AppendText(text)
	if not text or text == "" then return end
	surface.SetFont(self.fontInternal or self.font)
	local limit = usableWidth(self)
	local batching = self.batch_mode
	self.batch_mode = true
	local function append(part, width, height, continued)
		self:AppendItem({"text", {text = part, w = width, h = height, font = self.fontInternal or self.font, continued = continued}})
	end
	local function word(value)
		local width, height = surface.GetTextSize(value)
		if width <= limit then return append(value, width, height) end
		local prefix, pw, ph = "", 0, 0
		for char in value:gmatch("[\1-\127\194-\244][\128-\191]*") do
			local nextPart = prefix .. char
			local w, h = surface.GetTextSize(nextPart)
			if w > limit and prefix ~= "" then
				append(prefix, pw, ph, true)
				prefix = char
				pw, ph = surface.GetTextSize(char)
			else
				prefix, pw, ph = nextPart, w, h
			end
		end
		if prefix ~= "" then append(prefix, pw, ph) end
	end

	local lines = string.Explode("\n", text)
	for index, line in ipairs(lines) do
		local start = 1
		while start <= #line do
			local stop = line:find(" ", start + 1, true) or #line + 1
			word(line:sub(start, stop - 1))
			start = stop
		end
		if index < #lines then self:AppendEmptyToEnd(nil, true) end
	end
	self.batch_mode = batching
	if not batching then self:_PerformLayout() end
end

function PANEL:Reflow()
	local width = usableWidth(self)
	if width == self.layoutWidth then return end
	self.layoutWidth = width
	if not self.lines[1] then return end
	local atEnd = self.VBar:GetScroll() + self:GetTall() >= self.max_tall - 1
	local entries = {}
	for _, line in ipairs(self.lines) do
		for _, item in ipairs(line) do entries[#entries + 1] = item end
	end
	self:ClearSelection()
	table.Empty(self.selected)
	table.Empty(self.lines)
	table.Empty(self.line_heights)
	table.Empty(self.lineBottoms)
	self.curwide, self.maxwide, self.trimmedHeight, self.pendingBreak = 0, 0, 0, nil
	local font = self.fontInternal
	self:BeginBatch()
	local index = 1
	while index <= #entries do
		local item = entries[index]
		local kind, data = item[1], item[2]
		if kind == "text" and (data.continued or data.w > width) then
			-- Les fragments d'un mot long appartiennent au même mot, même après
			-- plusieurs redimensionnements successifs de la fenêtre.
			self.fontInternal = data.font
			local parts = {data.text}
			while data.continued and entries[index + 1] and entries[index + 1][1] == "text" do
				index = index + 1
				data = entries[index][2]
				parts[#parts + 1] = data.text
			end
			self:AppendText(table.concat(parts))
		else
			if kind == "separator" or (kind == "gap" and not data.use_as_newline) then data.w = width end
			self:AppendItem(item)
		end
		index = index + 1
	end
	self.fontInternal = font
	self:EndBatch()
	if atEnd then self:GotoTextEnd() end
end

function PANEL:AppendBlank(width)
	if not width then width = 4 end

	if self.fontInternal then
		surface.SetFont( self.fontInternal )
	else
		surface.SetFont( self.font )
	end
	local wide, tall = surface.GetTextSize( " " )

	self:AppendItem( {"blank", {w = width, h = tall}} )
end

function PANEL:AppendSeparator(height)
	if not height then height = 10 end
	self:AppendItem( {"separator", {w = usableWidth(self), h = height}} )
end

function PANEL:AppendEmptyLine(height)
	if not height then height = 4 end
	self:AppendItem( {"gap", {w = usableWidth(self), h = height}} )
end

function PANEL:AppendEmptyToEnd(height, use_as_newline)
	if not height then

		height = draw.GetFontHeight(self.fontInternal or self.font)
	end
	local width = use_as_newline and 0 or max(0, usableWidth(self) - self.curwide)
	self:AppendItem({"gap", {w = width, h = height, use_as_newline = use_as_newline}})
end

function PANEL:AppendImage( w,h,mat )
	self:AppendItem( {"image", {w=w, h=h, mat=mat}} )
end

function PANEL:AppendEmoji( name )
	local emojies = echat:GetEmojiTable()
	if not emojies[name] then
		self:AppendText(":"..name..":")
		return
	end

	local size = draw.GetFontHeight(self.font)
	self:AppendItem( {"emoji", {mat = emojies[name], name=name, w = size, h = size}} )
end

function PANEL:AppendPanel( pnl )
	if not IsValid(pnl) then return end
	pnl:SetParent( self.pnlCanvas )
	self.pnlCanvas:Add( pnl )
	self:AppendItem( {"panel", {w=pnl:GetWide(),h=pnl:GetTall(), panel=pnl}} )
end

function PANEL:InsertColorChange(r, g, b, a)
	local color = IsColor(r) and Color(r.r, r.g, r.b, r.a) or Color(r, g, b, a)
	self:AppendItem({"color", {clr = color, w = 0, h = 0}})
end

function PANEL:InsertBackgroundColorChange( r, g, b, a )
	if not r then
		self:AppendItem( {"bg_col", {["clr"]=nil, ["w"] = 0, ["h"] = 0}} )
		return
	end

	local clr = IsColor(r) and r or Color(r,g,b,a)
	self:AppendItem( {"bg_col", {["clr"]= clr, ["w"] = 0, ["h"] = 0}} )
end

function PANEL:InsertClickable(fun, key)
	local key = key or MOUSE_LEFT
	if not isfunction(fun) then
		self:AppendItem( {"clickable", {["fn"]=nil, ["key"]=key, ["w"] = 0, ["h"] = 0}} )
		return
	end
	self:AppendItem( {"clickable", {["fn"]=fun, ["key"]=key, ["w"] = 0, ["h"] = 0}} )
end

function PANEL:InsertRainbowEffect( speed, offset )
	local speed = speed or 75
	if not offset then
		offset = 10
	end

	self:AppendItem( {"rainbow", {speed=speed, offset = offset, w = 0, h = 0}} )
end

function PANEL:AppendRainbowText( text, speed )
	local index = 0
	local batching = self.batch_mode
	self:BeginBatch()
	for char in text:gmatch("[\1-\127\194-\244][\128-\191]*") do
		index = index + 1
		self:InsertRainbowEffect(speed or 100, -10 * index)
		self:AppendText(char)
	end
	if not batching then self:EndBatch() end
end

function PANEL:InsertShakingEffect(speed)
	local speed = speed or 0.5

	self:AppendItem( {"shaking", {["speed"]=speed, ["w"] = 0, ["h"] = 0}} )
end

function PANEL:InsertFontChange( font )
	surface.SetFont( font )
	self.font = font
	self:AppendItem( {"font", {["font"]=font, ["w"] = 0, ["h"] = 0}} )
end

function PANEL:GetFont()
	return self.font
end

function PANEL:Paint( w, h )

end

function PANEL:PaintTextpart( text, font, x, y, colour )
	surface.SetFont( font )
	surface.SetTextPos( x, y )
	surface.SetTextColor( colour )
	surface.DrawText( text )
	local px, py = surface.GetTextPos()
	return px-x, py-y
end

function PANEL:MouseAtPanel()
	local screenX, screenY = self:LocalToScreen( 0, 0 )
	local w,h = self:GetSize()
	local mx, my = gui.MousePos()

	return ((mx > screenX) && (mx < (screenX+w))) && ((my > screenY) && (my < (screenY+h)))
end

function PANEL:DoRightClick()

end

function PANEL:OnMousePressed(code)
	if (code == MOUSE_RIGHT) then
		self:DoRightClick()
	end

	if self:MouseAtPanel() and (code == MOUSE_LEFT) then
		self:RequestFocus()
		self.selecting = true

		local scroll = self.VBar:GetScroll()
		local x,y = self:ScreenToLocal(gui.MouseX(),gui.MouseY())
		if self.max_tall < self:GetTall() then
			y = -(self:GetTall()- self.max_tall-y)
		else
			y = y + scroll
		end

		self.sel_start = nil
		self.sel_end = nil

		self.mx_start = x
		self.my_start = y
	end
end

function PANEL:ClearSelection()
	self.sel_start = nil
	self.sel_end = nil
	self.mx_start = nil
	self.my_start = nil
	self.mx_end = nil
	self.my_end = nil
end

function PANEL:OnMouseReleased(code)
	self.lmb_clicked = (code == MOUSE_LEFT)
	timer.Simple(0, function()
		self.lmb_clicked = false
	end)
	if self.selecting then self.selecting = false end
end

function PANEL:Think()
	if self.selecting then
		if not input.IsMouseDown(MOUSE_LEFT) and not self:MouseAtPanel() then
			self.selecting = false
			return
		end

		local scroll = self.VBar:GetScroll()
		local x,y = self:ScreenToLocal(gui.MouseX(),gui.MouseY())
		if self.max_tall < self:GetTall() then
			y = -(self:GetTall()- self.max_tall-y)
		else
			y = y + scroll
		end

		self.mx_end = x
		self.my_end = y

		if input.IsMouseDown(MOUSE_LEFT) then
			local screenX, screenY = self:LocalToScreen( 0, 0 )
			local w,h = self:GetSize()
			local mx, my = gui.MousePos()

			if ((mx > screenX) && (mx < (screenX+w))) && ((my < (screenY+10))) then
				local strenght = clamp(-0.5 * ((screenY+10) / (my or 1)), -1, 0)
				self.VBar:AddScroll( strenght )
			end

			if ((mx > screenX) && (mx < (screenX+w))) && ((my > (screenY+h-10))) then
				local strenght = clamp(0.7 * ((my or 1) / (screenY+h)), 0, 1)
				self.VBar:AddScroll( strenght )
			end
		end
	end
end

function PANEL:OnFocusChanged(gained)
	if not gained then
		self:ClearSelection()
	end
end

PANEL.RegisterType = RegisterType
PANEL.GetTypeHandler = GetTypeHandler

vgui.Register('echat.richtext', PANEL)
