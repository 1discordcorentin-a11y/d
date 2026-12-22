-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/client/cl_api.lua
local presentation = PPGM.Library.Presentation
local gm = GM or GAMEMODE
local MESSAGE = "pp/chat/message"

function echat:IsTeamChat()
    return false
end

function gm:OnPlayerChat() end

function echat:SendMessageToServer(text)
	if not isstring(text) then return end

	if IsValid(self.bg) and IsValid(self.bg.mode_pnl)
		and self.bg.mode_pnl:GetText() == self.addon:Translate("chat_mode_team") then return end
	local ply = LocalPlayer()

	local text = string.Trim( text, " " )
	text = string.Trim( text, "\n" )
	text = string.Trim( text, " " )
	text = string.Replace( text, "\n", "\\n" )

	if text == "" then
		print("Tentative d'envoi d'un message vide")
		return
	end

	local is_team = echat:IsTeamChat()

	text = echat.LimitMessage(text)

	net.Start(MESSAGE)
	net.WriteBool(is_team)
	net.WriteString(text)
	net.SendToServer()
end

function echat:IsValid()
	return IsValid(self.bg) and IsValid(self.chatbox)
end

function echat:IsOpened()
	if not self:IsValid() then return false end
	return self.chatbox.opened
end

local mouse_pos = {x=0, y=0}
function echat:Open(mode)
	if mode == self.addon:Translate("chat_mode_team") then return end

	if not self:IsValid() and IsValid(LocalPlayer()) and isfunction(self.Build) then self:Build() end
	if not self:IsValid() then return end

	self.chatbox.opened_panel:Show()
	self.chatbox.close_button:Show()

	self.chatbox.opened = true
	self.chatbox.opened_panel:SetAlpha(255)

	self.bg:SetMouseInputEnabled(true)
	self.bg:SetKeyboardInputEnabled(true)
	self.chatbox:MakePopup()
	self.chatbox.text_entry:RequestFocus()

	if mouse_pos.x == 0 then mouse_pos.x = (presentation.scrw or 0) * 0.5 end
	if mouse_pos.y == 0 then mouse_pos.y = (presentation.scrh or 0) * 0.5 end
	input.SetCursorPos( mouse_pos.x, mouse_pos.y )

	hook.Run("StartChat", false)
	if mode then
		self.bg.mode_pnl:SetText(mode)
		local tw, th = presentation.util:TextSize(mode,self.bg.mode_pnl:GetFont())
		self.bg.mode_pnl:SetWide(tw+30)
	end

end

function echat:Close()
	if not self:IsValid() then return end

	local mx,my = input.GetCursorPos()
	mouse_pos.x = mx
	mouse_pos.y = my

	self.chatbox.opened = false

	self.bg:SetMouseInputEnabled(false)
	self.bg:SetKeyboardInputEnabled(false)
	self.chatbox:SetMouseInputEnabled(false)
	self.chatbox:SetKeyboardInputEnabled(false)
	local entry = self.chatbox.text_entry
	if IsValid(entry) then entry:KillFocus() end
	if IsValid(self.chatbox.opened_panel) then self.chatbox.opened_panel:Hide() end
	if IsValid(self.chatbox.close_button) then self.chatbox.close_button:Hide() end
	timer.Simple(0,function()
		if echat:IsOpened() then return end
		hook.Run("FinishChat")
		if echat.refreshOnClose and not echat:IsOpened() then
			echat.refreshOnClose = nil
			if IsValid(echat.chatbox) then echat.chatbox:ApplyPreferences() end
		end
	end)
	if IsValid(entry) and echat.addon:GetVar("clear_input_on_close") then entry:SetText("") end
	CloseDermaMenus()
end

function echat:Restart()
	if self:IsValid() then
		self.bg:Remove()
	end
	self:Build()
end

function chat.GetChatBoxPos()
	if not echat.chatbox or not IsValid(echat.chatbox) then
		local scrw = presentation.scrw or ScrW()
		local scrh = presentation.scrh or ScrH()
		local pos_x = scrw * (echat.addon and echat.addon:GetVar("pos_x") or echat.config.pos_x or 0.01)
		local pos_y = scrh * (echat.addon and echat.addon:GetVar("pos_y") or echat.config.pos_y or 0.41)
		return pos_x, pos_y
	end
	return echat.chatbox:GetPos()
end

function chat.GetChatBoxSize()
	if not echat.chatbox or not IsValid(echat.chatbox) then
		local scrw = presentation.scrw or ScrW()
		local scrh = presentation.scrh or ScrH()
		local size_w = scrw * (echat.addon and echat.addon:GetVar("size_w") or echat.config.size_width or 0.36)
		local size_h = scrh * (echat.addon and echat.addon:GetVar("size_h") or echat.config.size_height or 0.33)
		return size_w, size_h
	end
	return echat.chatbox:GetSize()
end

function echat:GetRichtext()
	return IsValid(echat.richtext) and echat.richtext or nil
end

function echat:GetBG()
	return IsValid(echat.bg) and echat.bg or nil
end

function echat:GetChatbox()
	return echat.chatbox
end

function echat:GetBottomPanel()
	return echat.bottom_panel
end

function echat:GoToEnd()
	self:GetRichtext():GotoTextEnd()
end

function echat:AddParsedText(parsed)
	local richtext = self:GetRichtext()
	if richtext then
		local gotoend = (richtext:GetVBar():GetScroll() + 50 > richtext.pnlCanvas:GetTall()-richtext:GetTall())

		hook.Run("echat.OnParsedRetrieved", parsed)

		richtext:BeginBatch()
		echat:ConvertParsedToRichtext(richtext, parsed)
		richtext:AppendText("\n")
		richtext:EndBatch()

		if gotoend then
			richtext:GotoTextEnd()
		end
	end
end

hook.Remove("PlayerBindPress", "echat.override.bind")
hook.Add( "PlayerBindPress", "echat.override.bind", function( ply, bind, isActivated )
	bind = string.lower(tostring(bind or ""))
	if bind == "messagemode2" then return true end
	if bind == "messagemode" then

		if isActivated then
			if echat:IsOpened() then
				echat:Close()
			else
				echat:Open(echat.addon:Translate("chat_mode_normal"))
			end
		end

		return true
	end
end )

hook.Add( "OnScreenSizeChanged", "echat.onscreenchange", function(oldw,oldh)
	timer.Simple(1,function() echat:Restart() end)
end)

hook.Add("echat_skin_changed","echat.skin_changed_reload",function(skin_name)
	local skin = echat.addon:GetCurrentSkin()
	if skin then
		echat.skin = skin
		echat:Restart()
	end
end)

hook.Add( "HUDShouldDraw", "echat.shoulddraw.removechat", function( name )
	if name == "CHudChat" then return false end
end )

hook.Add("InitPostEntity","echat_buildhook",function()
	echat:Build()
end)

hook.Add("echat_settings_changed","echat.onsettings_change",function(needrestart, changed_vars)
	if not needrestart or not echat:IsValid() then return end
	if echat:IsOpened() then
		echat.refreshOnClose = true
	elseif IsValid(echat.chatbox) then
		echat.chatbox:ApplyPreferences()
	end
end)

hook.Add("OnPauseMenuShow", "echat.prevent_pause_show", function()
	if echat:IsOpened() then return false end
end)

net.Receive("pp/chat/clear", function()
	if not echat.addon:GetVar("clear_input_on_death") then return end

	timer.Simple(0, function()
		if echat:IsValid() and echat.chatbox.text_entry then
			echat.chatbox.text_entry:SetText("")

			if echat:IsOpened() then
				echat:Close()
			end
		end
	end)
end)

-- Cette décoration vient du locuteur réseau, jamais d'une balise dans son message.
function echat:AddVanishMessage(parts, nameIndex)
	local parsed = self:ParseText(self:FinalParse(unpack(parts, 1, nameIndex - 1)))
	parsed[#parsed + 1] = {type = "pp_vanish"}
	table.Add(parsed, self:ParseText(self:ParseVararg(unpack(parts, nameIndex))))
	self:AddParsedText(parsed)
	chat.PlaySound()
end

function chat.AddText(...)
	local parsed = echat:FinalParse(...)
	local parsed = echat:ParseText(parsed)
	echat:AddParsedText(parsed)
	chat.PlaySound()
end

net.Receive(MESSAGE, function()
	local index = net.ReadUInt(MAX_EDICT_BITS)
	local from_player = index > 0 and index or nil
	local actual_text = net.ReadString()
	local compressed = net.ReadBool()
	local size = net.ReadUInt(16)
	local data = net.ReadData(size)
	if compressed then data = util.Decompress(data, 1048576) end
	local parsed_text = data and util.JSONToTable(data, true)
	local is_team = false
	local ply
	if isnumber(from_player) then
		from_player = Entity(from_player)
	end

	if from_player and IsValid(from_player) then
		ply = from_player
	end

	if not istable(parsed_text) then return end

	if isstring(actual_text) and from_player and IsValid(ply) then
		if hook.Run("OnPlayerChat", ply, actual_text, is_team == true, not ply:Alive()) then return end
	end

	echat:AddParsedText(parsed_text)
	chat.PlaySound()
end)

function chat.Open(mode)
	if mode == 2 then return end
	echat:Open(echat.addon:Translate("chat_mode_normal"))
end

concommand.Add("echat_fonts", function()
	PrintTable(echat:GetFonts())
end)

concommand.Add("echat_emojis", function()
	PrintTable(echat:GetEmojiList())
end)

concommand.Add("echat_restart", function()
	if echat:IsValid() then echat:Restart() end
end)

concommand.Add("echat_close", function()
	echat:Close()
end)

concommand.Add("echat_open", function()
	echat:Open()
end)


