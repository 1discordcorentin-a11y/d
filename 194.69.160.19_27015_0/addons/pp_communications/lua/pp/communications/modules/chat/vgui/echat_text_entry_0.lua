-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/vgui/echat_text_entry.lua
local presentation = PPGM.Library.Presentation
local min = math.min
local max = math.max
local clamp = math.Clamp

local function GetLastWord(str)
    local lastWord = str:match("[%S%p]+$")
    return lastWord
end

local function GetTextSizeUpToPosition(text, font, position)
	if position <= 0 then return 0 end
	if text == "" then return 0 end

	surface.SetFont(font)
	local total_width = 0
	local char_count = 0

	for _, code in utf8.codes(text) do
		if char_count >= position then
			break
		end
		local char = utf8.char(code)
		local char_width = surface.GetTextSize(char)
		total_width = total_width + char_width
		char_count = char_count + 1
	end

	return total_width
end

local function GetSubstringUpToPosition(text, position)
	if position <= 0 then return "" end
	if text == "" then return "" end

	local chars = {}
	local char_count = 0

	for _, code in utf8.codes(text) do
		if char_count >= position then
			break
		end
		chars[char_count + 1] = utf8.char(code)
		char_count = char_count + 1
	end

	return table.concat(chars)
end

local function GetSubstringFromPosition(text, position)
	if text == "" then return "" end

	local chars = {}
	local char_count = 0

	for _, code in utf8.codes(text) do
		if char_count >= position then
			chars[#chars + 1] = utf8.char(code)
		end
		char_count = char_count + 1
	end

	return table.concat(chars)
end

local function GetSubstringRange(text, start_pos, end_pos)
	if text == "" then return "" end
	if start_pos > end_pos then return "" end

	local chars = {}
	local char_count = 0

	for _, code in utf8.codes(text) do
		if char_count >= start_pos and char_count <= end_pos then
			chars[#chars + 1] = utf8.char(code)
		end
		if char_count > end_pos then
			break
		end
		char_count = char_count + 1
	end

	return table.concat(chars)
end

local PANEL = {}

AccessorFunc(PANEL, "autocompletetext", "AutoCompleteText")

function PANEL:Init()
	self.clr = echat.addon:GetColors()
	self:SetHistoryEnabled(true)

	self.check_cooldown = 0

	self.oldcaret = 0
	self.oldstart = 0
	self.oldend = 0

	self.scroll = 0
	self.caretX = 0
	self.selStartX = 0
	self.selEndX = 0

	self.padding_left = 10
	self.padding_right = 10

	self.blink = true
	self.next_blink = 0

	self.text_width = 0
	self.text_height = 0
	self.text_len = 0

	self.saved_text = ""
	self.last_history_pos = 0

	local old_fontchange = self.SetFont
	function self:SetFont(font)
		old_fontchange(self,font)

	end

	self:SetUpdateOnType(true)
end

function PANEL:Paint(w,h)
	draw.RoundedBox(6,0,0,w,h,self.clr.main.text_entry)
	self:DrawTextEntryText(self.clr.main.text, self.clr.main.text_selection, self.clr.main.text )
	self:DrawAutocompleteHint(w,h)
end

function PANEL:Think()
	local caret_pos = self:GetCaretPos()
	if caret_pos ~= self.oldcaret then
		self:CalculateScroll()
		self.oldcaret = caret_pos
	end

	local start, stop = self:GetSelectedTextRange()
	if (start ~= stop) and ((self.oldstart ~= start) or (self.oldend ~= stop)) then
		local w,h = self:GetSize()
		local text = self:GetText()
		local font = self:GetFont()

		self.selStartX = GetTextSizeUpToPosition(text, font, start) - self.scroll
	    self.selEndX = GetTextSizeUpToPosition(text, font, stop) - self.scroll

		self.oldstart = start
		self.oldend = stop

		if self.selStartX > w then
            self.selStartX = w
        end
        if self.selEndX < 0 then
            self.selEndX = 0
        end
	end
end

function PANEL:DrawAutocompleteHint(w,h)
	local text = self:GetValue()
    local font = self:GetFont()
	local caret_pos = self:GetCaretPos()
	local autocomplete = self:GetAutoCompleteText()
    if autocomplete && (caret_pos == #text) then
		local text_w, text_h = presentation.util:TextSize(text, font)
		draw.SimpleText(autocomplete, font, text_w+5,  self.text_height+1, self.clr.main.text_gray, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
end

function PANEL:GetCaretOffsetX()
	local pos = self:GetCaretPos()
	local font = self:GetFont()
	local text = self:GetText()
	local tw = GetTextSizeUpToPosition(text, font, pos)
	local max_w, max_h = self:LocalToScreen(self:GetWide(),self:GetTall())
	return min(tw, max_w)
end

function PANEL:SendToChat()
	local text = self:GetText()

	if ( IsValid( self.Menu ) ) then
		self.Menu:Close()
		self:RequestFocus()
		return
	end

	self:FocusNext()
	self:OnEnter( self:GetText() )
	self.HistoryPos = 0
	self.last_history_pos = 0
	self.saved_text = ""

	if string.Trim( text ) ~= "" then
		echat:SendMessageToServer(text)

		table.insert(self.History, text)

		timer.Simple(0,function()
			if not IsValid(self) then return end
			self:SetText("")
			self.saved_text = ""
		end)
	else
		timer.Simple(0,function()
			if not IsValid(self) then return end
			self:SetText("")
			self.saved_text = ""
		end)
	end
end

function PANEL:MenuUsesCommandReplacement()
	if not IsValid(self.Menu) then return false end

	for i = 1, self.Menu:ChildCount() do
		local item = self.Menu:GetChild(i)
		if item and item.command_data and item.command_data.replace == "command" then
			return true
		end
	end

	return false
end

function PANEL:OnKeyCodeTyped( code )

	local ply = LocalPlayer()
	local text = self:GetText()
	local has_menu = IsValid( self.Menu)

	if ( self.m_bHistory || has_menu ) then
		local caret_line = self:GetCaretLineNumber()
		local total_lines = self:GetLineCount()
		local is_empty = text == ""
		local caret_pos = self:GetCaretPos()

		if ( code == KEY_UP and (caret_line == 1 or is_empty or caret_pos == 0) ) then
			self.HistoryPos = self.HistoryPos - 1
			self:UpdateFromHistory(false)
			return true
		end

		if  ( (code == KEY_DOWN) and (caret_line == total_lines or is_empty) ) then
			self.HistoryPos = self.HistoryPos + 1
			self:UpdateFromHistory(true)
			return true
		end

		if (code == KEY_TAB) then
			if has_menu then
				self.HistoryPos = self.HistoryPos + 1
				self:UpdateFromMenu()
			else
				self.HistoryPos = self.HistoryPos - 1
				self:UpdateFromHistory(false)
			end
			return true
		end
	end

	self:OnKeyCode( code )

	if code == KEY_SPACE && has_menu then
		if self:MenuUsesCommandReplacement() then return end

		self.Menu:Close()
		self:RequestFocus()
		self.HistoryPos = 0
		return true
	end

	if (code == KEY_RIGHT || code == KEY_LEFT || code == KEY_ENTER) and has_menu then
		if has_menu then
			self.Menu:Close()
			self:RequestFocus()
			self.HistoryPos = 0
		end
	end

	if ( (not input.IsKeyDown(KEY_LSHIFT) and code == KEY_ENTER) and self:GetEnterAllowed() ) then
		if ( IsValid( self.Menu ) ) then
			self.Menu:Close()
			self:RequestFocus()
			return
		end

		local text = self:GetText()

		self:FocusNext()
		self:OnEnter( text )
		self.HistoryPos = 0
		self.last_history_pos = 0
		self.saved_text = ""

		table.insert(self.History, text)
		timer.Simple(0, function()
			if not IsValid(self) then return end
			self:SetText("")
		end)
	end

	timer.Simple(0, function()
		if IsValid(self) and self.CalculateParentSize then
			self:CalculateParentSize()
		end
	end)
end

function PANEL:GetLineCount()
	local text = self:GetText()
	local count = 1
	for _ in string.gmatch(text, "\n") do
	    count = count + 1
	end
	return count
end

function PANEL:GetCaretLineNumber()
	local text = self:GetText()
	if text == "" then return 1 end

	local caret_pos = self:GetCaretPos()
	local line_number = 1
	local char_count = 0

	for _, code in utf8.codes(text) do
		if char_count >= caret_pos then
			break
		end
		if code == 10 then
			line_number = line_number + 1
		end
		char_count = char_count + 1
	end

	return line_number
end

function PANEL:CalculateScroll()
	local w,h = self:GetSize()

	local font = self:GetFont()
	local text = self:GetText()

	local caret_pos = self:GetCaretPos()

	if text == "" then return end
	self.caretX = GetTextSizeUpToPosition(text, font, caret_pos)
	if self.caretX - self.scroll > w - self.padding_right then
        self.scroll = self.caretX - (w - self.padding_right)
    elseif self.caretX - self.scroll < self.padding_left and self.scroll > 0 then
        self.scroll = self.caretX
    end
    self.caretX = self.caretX - self.scroll
end

function PANEL:CalculateParentSize()
	local lines = math.min(self:GetLineCount(), 3)
	local font = self:GetFont()
	local fh = draw.GetFontHeight(font)
	local parent = self:GetParent()
	local px, py, pw, ph = parent:GetDockPadding()
	parent:SetTall(fh*lines+2 + py + ph)
	parent:InvalidateParent()
end

function PANEL:OnTextChanged( noMenuRemoval )

	self.HistoryPos = 0
	self.last_history_pos = 0
	local text = self:GetText()

	if ( self:GetUpdateOnType() ) then
		self:UpdateConvarValue()
		self:OnValueChange( text )
	end

	if ( IsValid( self.Menu ) && not noMenuRemoval ) then
		self:SetAutoCompleteText(text)
		self.Menu:Remove()
	end

	local font = self:GetFont()
	local tw,th = presentation.util:TextSize(text, font)
	self.text_width = tw
	self.text_height = th
	self.text_len = #text

	local caret_pos = self:GetCaretPos()
	if caret_pos < 1 then
		caret_pos = utf8.len(text)
	end

	if text == "" then return end
	local subbed_text = GetSubstringUpToPosition(text, caret_pos)

	local last_word = GetLastWord(subbed_text) or ""
	local tab = self:GetAutoComplete( text, last_word )
	if ( tab and istable(tab) and (#tab > 0)) then
		self:OpenAutoComplete( tab )

		local target = tab[1].text
		local offset = tab[1].offset or 0
		local target_len = utf8.len(target)
		local autocomplete_word = last_word

		if tab[1].replace == "command" then
			autocomplete_word = subbed_text:match("^%S+") or ""

			if string.find(subbed_text, "%s") then
				self:SetAutoCompleteText("")
				self:OnChange()
				return
			end
		end

		local last_text_len = utf8.len(autocomplete_word)

		if last_text_len < target_len then
			local tail_auto_text = GetSubstringRange(target, last_text_len+offset, target_len-1)
			self:SetAutoCompleteText(tail_auto_text)
		else
			self:SetAutoCompleteText("")
		end
	else
		self:SetAutoCompleteText("")
	end

	self:OnChange()

end

function PANEL:OpenAutoComplete( tab )

	if ( not tab ) then return end
	if ( #tab == 0 ) then return end

	if IsValid(self.Menu) then
		self.Menu:Remove()
	end

	self.Menu = vgui.Create("echat.menu")

	local font = self:GetFont()
	local count = self.Menu:ChildCount()
	local max_w = 50
	for i=1,#tab do
		local v = tab[i]
		local option = self.Menu:AddOption( v.text, function()
			self:SetText( v.text )
			self:SetCaretPos( v.text:len() )
			self:RequestFocus()
		end )
		option.command_data = v
		option.DoClick = function(pnl)
			self:UpdateFromMenu(i)
		end

		if v.icon then option:SetIcon(v.icon) end
		option:SetDescription(v.description or "")
		option:SetArgs(v.args)
		local tw = option:GetFullWide()
		if tw > max_w then
			max_w = tw
		end
	end

	local x, y = self:LocalToScreen( 0, 0 )
	if IsValid(echat.chatbox) then
		local chatbox_x = echat.chatbox:LocalToScreen(0, 0)
		x = chatbox_x
	end

	local offset = presentation:AdaptiveSizeRound(6)
	local wide = (IsValid(echat.chatbox) and echat.chatbox:GetWide() or self:GetWide() or 100)
	self.Menu:SetMinimumWidth( wide - offset*2 )
	self.Menu:Open( x+offset, y, true, self )
	self.Menu:SetMaxHeight( echat.chatbox:GetTall()*0.5 )
	self.Menu:SetPos( x+offset, y-min(self.Menu:GetMaxHeight(), self.Menu:GetTall())+1 )
end

local function replace_last(str, replacement)
    local lastWord = str:match("[%S%p]+$") or ""
    local new_str = utf8.sub(str, 1, utf8.len(str) - utf8.len(lastWord))
    return new_str .. replacement
end

local function replaceWordAtCaret(str, replacement, caretPos)
	if str == "" then return replacement end
    local head = GetSubstringUpToPosition(str, caretPos)
    local tail = GetSubstringFromPosition(str, caretPos)

	head = replace_last(string.TrimRight(head), replacement)
	return head.." "..tail, utf8.len(head)+1
end

local function replaceCommandAtStart(str, replacement, caretPos)
	local prefix, command, tail = string.match(str, "^(%s*)(%S*)(.*)$")
	prefix = prefix or ""
	command = command or ""
	tail = tail or ""

	local newText = prefix .. replacement .. tail
	local newCaretPos = caretPos

	if command ~= "" then
		newCaretPos = caretPos + utf8.len(replacement) - utf8.len(command)
	else
		newCaretPos = utf8.len(newText)
	end

	return newText, max(newCaretPos, 0)
end

function PANEL:UpdateFromMenu(new_pos)

	local pos = new_pos or self.HistoryPos
	local num = self.Menu:ChildCount()

	self.Menu:ClearHighlights()

	if ( pos < 1 ) then pos = num end
	if ( pos > num ) then pos = 1 end

	local item = self.Menu:GetChild( pos )
	if ( not item ) then
		self:SetText( "" )
		self.HistoryPos = pos
		return
	end
	if item.command_data and item.command_data.type == "command" then
		self.command_data = item.command_data
	end

	self.Menu:HighlightItem( item )
	self.Menu:ScrollToChild( item )

	local target = item:GetText()
	local current_text = self:GetText()
	local old_caret_pos = self:GetCaretPos()

	if self.Menu:ChildCount() < 2 then
		self.Menu:Close()
	end

	local replaced_text, caret_pos

	if item.command_data and item.command_data.replace == "command" then
		replaced_text, caret_pos = replaceCommandAtStart(current_text, target, self:GetCaretPos())
	else
		replaced_text, caret_pos = replaceWordAtCaret(string.Trim(current_text, " "), target, self:GetCaretPos())
	end

	self:SetText(replaced_text)
	self:SetCaretPos(caret_pos)

	self:OnTextChanged(true)
	self.HistoryPos = pos

	self:SetAutoCompleteText("")
end

function PANEL:UpdateFromHistory(caret_at_start)
	caret_at_start = caret_at_start or false

	if ( IsValid( self.Menu ) ) then
		return self:UpdateFromMenu()
	end

	local pos = self.HistoryPos

	if #self.History < 1 then return end
	if ( pos < 0 ) then pos = #self.History end
	if ( pos > #self.History ) then pos = 0 end

	local text

	if pos == 0 then
		text = self.saved_text or ""

	else
		text = self.History[ pos ]
		if ( not text ) then text = "" end
	end

	if self.last_history_pos == 0 and pos ~= 0 then
		self.saved_text = self:GetText()
	end

	self:SetText( text )
	if caret_at_start then
		self:SetCaretPos( 0 )
	else
		self:SetCaretPos( text:len() )
	end

	self:OnTextChanged()

	if self.CalculateParentSize then
		self:CalculateParentSize()
	end

	self.last_history_pos = pos
	self.HistoryPos = pos

end

vgui.Register("echat.textentry", PANEL, "DTextEntry")

