-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/adminchat.lua
term.Add('StaffReqSent', 'Жалоба отправлена!')
term.Add('StaffReqPend', 'У вас уже есть активная жалоба!')
term.Add('StaffReqLonger', 'Пожалуйста, напишите причину (не меньше 5 символов)! Пример: @FreeKill, @MassRDM, @NonRP и т.п.')
term.Add('StaffReqLonger1', 'Пожалуйста, напишите причину (не меньше 5 символов)! Пример: /report FreeKill, /report MassRDM, /report NonRP и т.п.')
term.Add('StaffReqLonger2', 'Причина вашей жалобы слишком длинная (не больше 20 символов!) Пример: /report FreeKill, /report MassRDM, /report NonRP и т.п.')
term.Add('StaffReqLonger3', 'Причина вашей жалобы слишком длинная (не больше 20 символов!) Пример: @FreeKill, @MassRDM, @NonRP и т.п.')
term.Add('AdminTookPlayersRequest', '# ответил на жалобу #.')
term.Add('AdminTookYourRequest', '# откликнулся на вашу жалобу и скоро с вами свяжется.')
term.Add('AdminClosedPlayersRequest', '# отклонил жалобу #.')
term.Add('AdminClosedYourRequest', '# отклонил вашу жалобу.')
term.Add('normpishi', 'Опишите жалобу корректнее. Пример: @FreeKill, @MassRDM, @NonRP и т.п.')
term.Add('normpishi1', 'Опишите жалобу корректнее. Пример: /report FreeKill, /report MassRDM, /report NonRP и т.п.')
term.Add('samrabotayblyat', 'Ваша привилегия позволяет самостоятельно разобрать свою жалобу.')
local tbl = {"Админ тп", "админ тп", "админтп", "жалоба", "тп", "прими", "тп ко мне", "тпко мне", "помоги", "помогите", "помощь", "помош", "админ сюда", "админ суда", "админ", "АДМИН ТП", "АДМИНТП", "тпадмин", "тп админ"}

ba.cmd.Create('Report', function(pl, args)
	if (hook.Call('PlayerCanUseAdminChat', ba, pl) ~= false) then
		text = args.text
		if table.HasValue( tbl, text ) then 
			ba.notify_err(pl, term.Get('normpishi1'))
			return ''
		end

		-- [FastRP] 11.12.2026: жалобу подаёт игрок с любой группой (раньше спонсорам,
		-- набору и хелперам отказывали, а без флага m команда была недоступна VIP и User)

		if pl:HasStaffRequest() or pl:GetBVar("StaffRequestAdmin") then
			ba.notify_err(pl, term.Get('StaffReqPend'))
		elseif (text:len() < 5) then
			ba.notify_err(pl, term.Get('StaffReqLonger1'))
		elseif (text:len() > 20) then
			ba.notify_err(pl, term.Get('StaffReqLonger2'))
		else

			net.Start('report')
				net.WriteEntity(pl)
				net.WriteString(pl:SteamID())
				net.WriteString(text)
				net.WriteFloat(CurTime())
			net.Send(player.GetStaff())

			net.Start('info')
				net.WriteString(text)
				net.WriteFloat(CurTime())
			net.Send(pl)

			ba.notify(pl, term.Get('StaffReqSent'))
			pl:SetBVar('StaffRequest', true)
			pl:SetBVar('StaffRequestReason', text)
			pl:SetBVar('StaffRequestTime', CurTime())
						
			hook.Call("PlayerSitRequestOpened", GAMEMODE, pl, text)
		end
	end
end)
:AddParam('string', 'text')
:SetFlag('u')
:SetIcon('icon16/application_go.png')
:SetHelp('Отправить жалобу')
:AddAlias('rep')

if (SERVER) then
	util.AddNetworkString 'ba.AdminChat'
	util.AddNetworkString 'ba.AdminChatDelayed'
	util.AddNetworkString 'ba.GetStaffRequest'
	util.AddNetworkString 'ba.PurgeStaffRequests'
	util.AddNetworkString 'report'
	util.AddNetworkString 'fradmin'
	util.AddNetworkString 'fruser'
	util.AddNetworkString 'info'
	util.AddNetworkString 'cljbmenu'
	
	function PLAYER:HasStaffRequest()
		return (self:GetBVar('StaffRequest') and (CurTime() - self:GetBVar('StaffRequestTime') < 600))
	end

	hook.Add('PlayerSay', 'ba.AdminChat', function(pl, text)
		if (text[1] == '@') then
			if (hook.Call('PlayerCanUseAdminChat', ba, pl) ~= false) then
				text = text:sub(2):Trim()
			if table.HasValue( tbl, text ) then 
				ba.notify_err(pl, term.Get('normpishi'))
				return ''
			end
				if pl:HasStaffRequest() or pl:GetBVar("StaffRequestAdmin") and not pl:IsAdmin() then
					ba.notify_err(pl, term.Get('StaffReqPend'))
				elseif (not pl:IsAdmin() and text:len() < 5) then
					ba.notify_err(pl, term.Get('StaffReqLonger'))
				elseif (not pl:IsAdmin() and text:len() > 20) then
					ba.notify_err(pl, term.Get('StaffReqLonger3'))
				else
					net.Start('ba.AdminChat')
						net.WriteEntity(pl)
						net.WriteString(pl:SteamID())
						net.WriteString(text)
						net.WriteFloat(CurTime())
					net.Send(player.GetStaff())

					if (not pl:IsAdmin()) then
						ba.notify(pl, term.Get('StaffReqSent'))
						pl:SetBVar('StaffRequest', true)
						pl:SetBVar('StaffRequestReason', text)
						pl:SetBVar('StaffRequestTime', CurTime())
						net.Start('info')
							net.WriteString(text)
							net.WriteFloat(CurTime())
						net.Send(pl)
						hook.Call("PlayerSitRequestOpened", GAMEMODE, pl, text)
					end
				end
				
				return ''
			end
		end
	end)
	
	hook.Add('playerRankLoaded', 'ba.NetworkRequests', function(pl)
		if (!pl:IsAdmin()) then return end
		
		for k, v in ipairs(player.GetAll()) do
			if (v:HasStaffRequest()) then
				net.Start('ba.AdminChatDelayed')
					net.WriteUInt(v:EntIndex(), 8)
				net.Send(pl)
			end
		end
	end)
	
	hook.Add('PlayerDisconnected', 'ba.PurgeStaffRequests', function(pl)
		if (pl:HasStaffRequest()) then
			net.Start('ba.PurgeStaffRequests')
				net.WriteString(pl:SteamID())
			net.Send(player.GetStaff())
		end
	end)
	
	net.Receive('ba.GetStaffRequest', function(len, pl)
		local targ = net.ReadEntity()
		
		if (!IsValid(targ) or !pl:IsAdmin() or !targ:HasStaffRequest()) then return end
		
		net.Start('ba.AdminChat')
			net.WriteEntity(targ)
			net.WriteString(targ:SteamID())
			net.WriteString(targ:GetBVar('StaffRequestReason'))
			net.WriteFloat(targ:GetBVar('StaffRequestTime'))
		net.Send(pl)
	end)
else		
	local hideReports = cvar.Register('ba.hide_reports')
		:SetDefault(false, true)
		:AddMetadata('Menu', 'Скрыть жалобы')
		:AddMetadata('Category', 'HUD')
		:AddMetadata('AdminOnly', true)

	local color_white = Color(235,235, 235)
	local fr
	local PANEL = {}
	function PANEL:Init()
		local w, h = chat.GetChatBoxSize()
		local x, y = chat.GetChatBoxPos()
		h = h * .75
		y = y - (h + 5)
		
		self.w, self.h = w * .5, h
		self.h3 = self.h * 1.5

		self.Requests = {}
		self:SetVisible(false)

		self.btnMaxim:Remove()
		self.btnMinim:Remove()
		self.btnClose:Remove()
		
		self.lblTitle:SetText('Жалобы')
		
		self.PlayerList = ui.Create('ui_scrollpanel', self)
		self.PlayerList:SetPadding(-1)

		self:SetSkin('bAdmin')
		self:SetDraggable(true)

		self:SetSize(self.w, self.h)
		self:SetPos(x, y)
	end

	function PANEL:PerformLayout()
		self.lblTitle:SizeToContents()
		self.lblTitle:SetPos(8.5, 4)

		self.PlayerList:SetPos(7, 32)
		self.PlayerList:SetSize(self.w - 15, self.h - 37)
	end

	function PANEL:ApplySchemeSettings()
		self.lblTitle:SetTextColor(ui.col.Close)
		self.lblTitle:SetFont('ba.ui.22')
	end

	function PANEL:SetStage(state)
		if (state == 1) then
			self:SizeTo(self.w, self.h, 0.175, 0, 0.25, cback)
		elseif (state == 2) then
			self:SizeTo(self.w * 2.33, self.h , 0.175, 0, 0.25, cback)
		else
			self:SizeTo(self.w * 2.33, self.h3, 0.175, 0, 0.25)
		end
	end

	function PANEL:AddRequest(pl, msg, startTime)
		local pnl = ui.Create('ba_menu_player')
		pnl.SteamID = pl:SteamID()
		pnl:SetPlayer(pl)
		pnl:SetStartTime(startTime)
		pnl.Checkbox.DoClick = function()
			if (self.Player ~= pnl) then
				if (self.Player ~= nil and IsValid(self.Player)) then
					self.Player.Selected = false
				end
				self.Player = pnl
				pnl.Selected = true
				self:SetStage(2)
				self:OpenRequest(pnl.ID)
			else
				self.Player = nil
				pnl.Selected = false
				self:SetStage(1)
			end
		end
		self.PlayerList:AddItem(pnl)
		pnl.ID = #self.Requests + 1
		pnl.Message = msg
		self.Requests[pnl.ID] = pnl
	end

	function PANEL:RemoveRequest(id)
		local request = table.remove(self.Requests, id)
		if self.Player == request then
			self.Player = nil
			if IsValid(self.CurRequest) then self.CurRequest:Remove() end
			self:SetStage(1)
		end
		request:Remove()
		
		for k, v in ipairs(self.Requests) do
			v.ID = k
		end
	end

	function PANEL:OpenRequest(id)
		if IsValid(self.CurRequest) then self.CurRequest:Remove() end

		local pnl = self.Requests[id]

		self.CurRequest = ui.Create('ui_panel', function(s, p)
			s:SetPos(self.w, 32)
			s:SetSize(self.w + 112, self.h - 37)
		end, self)
		ui.Create('DButton', function(s, p)
			s:SetPos(5, 5)
			s:SetSize(p:GetWide() * .3 - 7.5, 25)
			s:SetText('Принять и тел.')
			s.DoClick = function()
				if (IsValid(pnl.Player)) then
					RunConsoleCommand('ba', 'Treq', pnl.Player:SteamID())
				end
			end
		end, self.CurRequest)
		ui.Create('DButton', function(s, p)
			s:SetPos(p:GetWide() * .3 + 2.5, 5)
			s:SetSize(p:GetWide() * .39 - 3.5, 25)
			s:SetText('Принять и тел. к себе')
			s.DoClick = function()
				if (IsValid(pnl.Player)) then
					RunConsoleCommand('ba', 'Treqtp', pnl.Player:SteamID())
				end
			end
		end, self.CurRequest)
		ui.Create('DButton', function(s, p)
			s:SetPos(p:GetWide() * .692 + 2.5, 5)
			s:SetSize(p:GetWide() * .3 - 3.5, 25)
			s:SetText('Отклонить')
			s.DoClick = function()
				if (IsValid(pnl.Player)) then
					RunConsoleCommand('ba', 'Rreq', pnl.Player:SteamID())
				end
			end
		end, self.CurRequest)

		ui.Create('DButton', function(s, p)
			s:SetPos(5, 35)
			s:SetSize(p:GetWide() - 10, 25)
			s:SetText('Скопировать SteamID')
			s.DoClick = function()
				SetClipboardText(pnl.Player:SteamID())
				LocalPlayer():ChatPrint('SteamID скопирован — '..pnl.Player:Nick()..' ('..pnl.Player:SteamID()..')')
			end
		end, self.CurRequest)

		local l = ba.ui.Label(pnl.Message, self.CurRequest, {font = 'ba.ui.22', color = ui.col.Close, wrap = true})
		l:SetSize(pnl:GetWide() - 10, pnl:GetTall() - 70)
		l:SetPos(5, 65)
	end
	vgui.Register('ba_adminchat', PANEL, 'DFrame')

	local staffRequestQueue = {}
	hook.Add('Think', 'AdminChat.Think', function()
		if IsValid(fr) then
			-- У скрытого окна не вызывается Think дочерних панелей.
			local now = CurTime()
			for i = #fr.Requests, 1, -1 do
				if now - fr.Requests[i].StartTime >= 600 then
					fr:RemoveRequest(i)
				end
			end
			local visible = #fr.Requests > 0 and not hideReports:GetValue()
			if fr:IsVisible() ~= visible then
				fr:SetVisible(visible)
			end
		end
		
		for k, v in ipairs(staffRequestQueue) do
			local pl
			if (type(v) == 'string') then
				pl = player.Find(v)
			else
				pl = ents.GetByIndex(v)
			end
			
			if (IsValid(pl)) then
				net.Start('ba.GetStaffRequest')
					net.WriteEntity(pl)
				net.SendToServer()
			
				table.remove(staffRequestQueue, k)
				
				return
			end
		end
	end)
	
	net.Receive('ba.PurgeStaffRequests', function()
		if (!IsValid(fr)) then return end
		
		local stid = net.ReadString()
		for k, v in ipairs(fr.Requests) do
			if (v.SteamID == stid) then
				fr:RemoveRequest(k)
			end
		end
	end)

	net.Receive('ba.AdminChat', function()
		fr = fr or ui.Create('ba_adminchat')
		local pl = net.ReadEntity()
		local stid = net.ReadString()
		if IsValid(pl) then
			if (pl:IsAdmin()) then
				local msg = net.ReadString()
				
				if (IsValid(CHATBOX)) then CHATBOX.DoEmotes = pl:IsVIP() end
				chat.AddText(Color(255,100,100), '| ', ui.col.SUP, '[Админ чат] ',  pl:GetTeamColor(), pl:Name(), color_white, ': ', msg)
				hook.Call("PlayerUseAdminChat", GAMEMODE, pl, msg)
			elseif IsValid(fr) then
				fr:AddRequest(pl, net.ReadString(), net.ReadFloat())
			end
		else
			table.insert(staffRequestQueue, stid)
		end
	end)
	
	net.Receive('ba.AdminChatDelayed', function()
		table.insert(staffRequestQueue, net.ReadUInt(8))
	end)

	net.Receive('report', function()
		if !ui or !ui.Create then return end
		fr = fr or ui.Create('ba_adminchat')
		local pl = net.ReadEntity()
		local stid = net.ReadString()
		if IsValid(pl) then
			if IsValid(fr) then
				fr:AddRequest(pl, net.ReadString(), net.ReadFloat())
			end
		else
			table.insert(staffRequestQueue, stid)
		end
	end)
	
	concommand.Add('adr', function(pl, cmd, args)
		fr = fr or ui.Create('ba_adminchat')
		fr:AddRequest(pl, table.concat(args, ' '), CurTime())
	end)
	
	concommand.Add('rer', function(pl, cmd, args)
		fr = fr or ui.Create('ba_adminchat')
		local id = tonumber(args[1] or 0)
		
		if (!fr.Requests[id]) then return end
		
		fr:RemoveRequest(id)
	end)
end

ba.cmd.Create('Treq', function(pl, args)
    if pl:IsJailed() then return end 
    if IsValid(args.target) and pl == args.target then return false end
	if args.target:HasStaffRequest() then
		net.Start 'ba.PurgeStaffRequests'
			net.WriteString(args.target:SteamID())
		net.Send(player.GetStaff())
		pl:ConCommand( "ba goto ".. args.target:SteamID())
		ba.notify_staff(term.Get('AdminTookPlayersRequest'), pl, args.target)
		ba.notify(args.target, term.Get('AdminTookYourRequest'), pl)
		args.target:SetBVar('StaffRequest', nil)
		args.target:SetBVar('StaffRequestReason', nil)
		args.target:SetBVar('StaffRequestTime', nil)
		args.target:SetBVar('StaffRequestAdmin', nil)

		net.Start("fruser")
			net.WriteEntity(pl)
			net.WriteFloat(CurTime())
		net.Send(args.target)

		net.Start("fradmin")
			net.WriteEntity(args.target)
			net.WriteFloat(CurTime())
		net.Send(pl)
		if SERVER then 
			AdminModeDesk(pl:SteamID(),args.target:SteamID())
		end
		hook.Call("PlayerSitRequestTaken", GAMEMODE, args.target, pl)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('M')
:SetIcon('icon16/application_get.png')
:SetHelp('Принять жалобу и телепортироваться к игроку')

ba.cmd.Create('Treqtp', function(pl, args)
    if pl:IsJailed() then return end 
    if IsValid(args.target) and pl == args.target then return false end
	if args.target:HasStaffRequest() then
		net.Start 'ba.PurgeStaffRequests'
			net.WriteString(args.target:SteamID())
		net.Send(player.GetStaff())
		pl:ConCommand( "ba tp ".. args.target:SteamID())
		ba.notify_staff(term.Get('AdminTookPlayersRequest'), pl, args.target)
		ba.notify(args.target, term.Get('AdminTookYourRequest'), pl)
		args.target:SetBVar('StaffRequest', nil)
		args.target:SetBVar('StaffRequestReason', nil)
		args.target:SetBVar('StaffRequestTime', nil)
		args.target:SetBVar('StaffRequestAdmin', nil)

		net.Start("fruser")
			net.WriteEntity(pl)
			net.WriteFloat(CurTime())
		net.Send(args.target)

		net.Start("fradmin")
			net.WriteEntity(args.target)
			net.WriteFloat(CurTime())
		net.Send(pl)
		if SERVER then 
			AdminModeDesk(pl:SteamID(),args.target:SteamID())
		end
		hook.Call("PlayerSitRequestTaken", GAMEMODE, args.target, pl)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('M')
:SetIcon('icon16/application_get.png')
:SetHelp('Принять жалобу и телепортировать игрока к себе')

ba.cmd.Create('Rreq', function(pl, args)
	if args.target:HasStaffRequest() then
		net.Start 'ba.PurgeStaffRequests'
			net.WriteString(args.target:SteamID())
		net.Send(player.GetStaff())
		ba.notify_staff(term.Get('AdminClosedPlayersRequest'), pl, args.target)
		ba.notify(args.target, term.Get('AdminClosedYourRequest'), pl)
		args.target:SetBVar('StaffRequest', nil)
		args.target:SetBVar('StaffRequestReason', nil)
		args.target:SetBVar('StaffRequestTime', nil)
		args.target:SetBVar('StaffRequestAdmin', nil)
		hook.Call("PlayerSitRequestClosed", GAMEMODE, args.target, pl)
		net.Start("cljbmenu")
		net.Send(pl, args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('p')
:SetIcon('icon16/application_form_delete.png')
:SetHelp('Отклонить жалобу')

term.Add('closejbtoadm', '# отменил свою последнюю жалобу.')
term.Add('closejb', 'Вы отменили свою последнюю жалобу.')
term.Add('netjb', 'Вы не подавали жалобу.')

ba.cmd.Create('cljb', function(pl)
	podozdi = podozdi or 0
	if (CurTime() < podozdi + 300 and not pl:IsRoot() and not pl:IsNabor()) then
		ba.notify_err(pl,"Подождите еще "..string.FormattedTime(300-math.abs( podozdi - CurTime() ),"%02i:%02i").." минут перед следующей командой.")
	else
		if pl:HasStaffRequest() then
			net.Start 'ba.PurgeStaffRequests'
				net.WriteString(pl:SteamID())
			net.Send(player.GetStaff())
			ba.notify(pl, term.Get('closejb'))
			ba.notify_staff(term.Get('closejbtoadm'), pl)
			local pizda = pl:GetBVar("StaffRequestAdmin")
			if pizda and IsValid( pizda ) and pizda:IsPlayer( ) then
				pizda:SetBVar('StaffRequestAdmin', nil)
			else
				pizda = nil
			end
			podozdi = CurTime()
			pl:SetBVar('StaffRequest', nil)
			pl:SetBVar('StaffRequestReason', nil)
			pl:SetBVar('StaffRequestTime', nil)
			pl:SetBVar('StaffRequestAdmin', nil)
			hook.Call("cljb", GAMEMODE, pl)
			net.Start("cljbmenu")
			net.Send(pl)
		else	
			ba.notify_err(pl, term.Get('netjb'))
		end
	end
end)
:SetFlag('u')
:SetHelp('Отменить свою последнюю жалобу')
:SetIcon('icon16/application_form_delete.png')


cr = cr or 0

net.Receive('info', function()
	if IsValid(fr) then fr:Remove() end

	local scrw, scrh = ScrW(), ScrH()
	local text = net.ReadString()
	local time = net.ReadFloat()
	fr = ui.Create("ui_frame", function(self)
		self:SetTitle("Активная жалоба")
		self:SetSize(350.6, 109)
		self:SetPos(scrw / 2 * .025721, scrh / 2 * .534)
		self:ShowCloseButton(true)
		self.PaintOver = function(self)
		draw.SimpleText("Причина — ", "ui.22", 3, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(text, "ui.22", 100, 52, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText("|| " ..ba.str.FormatTime(CurTime() - time), "ui.22", 3, 70, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
end)

ui.Create("DButton", function(self)
	self:SetSize(344, 30)
	self:SetPos(3, 74)
	self:SetText("Отменить жалобу")
	self.DoClick = function(self)
		RunConsoleCommand("ba", "cljb")
	end
end, fr)

end)

--fruser
net.Receive('fruser', function()
	if IsValid(fr) then fr:Remove() end

	local scrw, scrh = ScrW(), ScrH()
	local target = net.ReadEntity()
	local time = net.ReadFloat()
	fr = ui.Create("ui_frame", function(self)
		self:SetTitle("Вашу жалобу приняли")
		self:SetSize(350.6, 109)
		self:SetPos(scrw / 2 * .025721, scrh / 2 * .534)
		self:ShowCloseButton(true)
		self.PaintOver = function(self)
		draw.SimpleText("Админ — ", "ui.22", 3, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(target:Nick(), "ui.22", 78, 52, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(target:SteamID(), "ui.22", 3, 71, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText("|| " ..ba.str.FormatTime(CurTime() - time), "ui.22", 198, 70, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
end)

ui.Create("DButton", function(self)
	self:SetSize(196, 30)
	self:SetPos(3, 74)
	self:SetText("Скопировать SteamID")
	self.DoClick = function(self)
		if (CurTime() > cr + 1.5) then
			SetClipboardText(target:SteamID())
			LocalPlayer():ChatPrint('SteamID скопирован — '..target:Nick()..' ('..target:SteamID()..')')
			cr = CurTime()
		end
	end
end, fr)
end)


--fradmin
net.Receive('fradmin', function()
	if IsValid(fr) then fr:Remove() end

	local scrw, scrh = ScrW(), ScrH()
	local target = net.ReadEntity()
	local time = net.ReadFloat()
	fr = ui.Create("ui_frame", function(self)
		self:SetTitle("Вы приняли жалобу игрока")
		self:SetSize(350.6, 131)
		self:SetPos(scrw / 2 * .025721, scrh / 2 * .504)
		self:ShowCloseButton(true)
		self.PaintOver = function(self)
		if !IsValid(target) then fr:Remove() return end
		draw.SimpleText("Игрок — ", "ui.22", 3, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(target:Nick(), "ui.22", 78, 52, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(target:SteamID(), "ui.22", 3, 71, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText("|| " ..ba.str.FormatTime(CurTime() - time), "ui.22", 198, 70, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
end)

ui.Create("DButton", function(self)
	self:SetSize(171, 30)
	self:SetPos(3, 98)
	self:SetText("Телепортировать")
	self.DoClick = function(self)
		if (CurTime() > cr + 1.5) then
			RunConsoleCommand("ba", "tp", target:SteamID())
			cr = CurTime()
		end
	end
end, fr)

ui.Create("DButton", function(self)
	self:SetSize(171, 30)
	self:SetPos(176, 98)
	self:SetText("Вернуть обратно")
	self.DoClick = function(self)
		if (CurTime() > cr + 1.5) then
			RunConsoleCommand("ba", "return", target:SteamID())
			cr = CurTime()
		end
	end
end, fr)

ui.Create("DButton", function(self)
	self:SetSize(171, 30)
	self:SetPos(3, 69)
	self:SetText("Скопировать SteamID")
	self.DoClick = function(self)
		if (CurTime() > cr + 1.5) then
			SetClipboardText(target:SteamID())
			LocalPlayer():ChatPrint('SteamID скопирован — '..target:Nick()..' ('..target:SteamID()..')')
			cr = CurTime()
		end
	end
end, fr)
		
ui.Create( "DButton", function(self)
	self:SetSize(171, 30)
	self:SetPos(176, 69)
	self:SetText("Телепортироваться")
	self.DoClick = function(self)
		if (CurTime() > cr + 1.5) then
			RunConsoleCommand("ba", "goto", target:SteamID())
			cr = CurTime()
		end
	end
	end, fr)
end)

--frcljb
net.Receive('cljbmenu', function()
	fr:Remove()
end)
