-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/core.lua
-------------------------------------------------
-- Setid
-------------------------------------------------
-- term.Add('SerevrIDSet', 'Server ID set to #')

-- ba.cmd.Create('SetID', function(pl, args)
-- 	ba.svar.Set('sv_id', args.id)
-- 	ba.notify(pl, term.Get('SerevrIDSet'), args.id)
-- end)
-- :AddParam('string', 'id')
-- :SetFlag('*')
-- :SetHelp('Sets the server ID | Don\'t fuck with this one.')

-------------------------------------------------
-- Set Group
-------------------------------------------------
term.Add('SetRank', '# установил # ранг # # #')

ba.cmd.Create('SetGroup', function(pl, args)
print(args.exp_time)
	if args.exp_time and (not args.exp_rank) then
		ba.notify_err(pl, term.Get('MissingArg'), 'exp_rank')
		return
	end
	ba.data.SetRank(args.target, args.rank, (args.exp_rank or args.rank) , (args.exp_time and os.time() + args.exp_time or 0), function(data)
		ba.notify_all(term.Get('SetRank'), pl, args.target, args.rank, (args.exp_rank and 'expiring to ' .. args.exp_rank or ''), (args.exp_time and 'in ' .. args.raw.exp_time or ''))
	end)
end)
:AddParam('player_steamid', 'target')
:AddParam('rank', 'rank')
:AddParam('time', 'exp_time', 'optional')
:AddParam('rank', 'exp_rank', 'optional')
:SetFlag('*')
:SetHelp('Установить ранг')


ba.cmd.Create('setuser', function(pl, args)
	if IsValid(pl) and ba.ranks.Get(args.rank).Immunity >= pl:GetRankTable().Immunity then return end

	if args.exp_time and (not args.exp_rank) then
		ba.notify_err(pl, term.Get('MissingArg'), 'exp_rank')
		return
	end
	if args.exp_rank then
    if IsValid(pl) and ba.ranks.Get(args.exp_rank).Immunity >= pl:GetRankTable().Immunity then return end
	end
	if SERVER then 
	    local cmname = "setuser"
		glaz(pl,cmname,args.target,args.rank)
    end

	ba.data.SetRank(args.target, args.rank, (args.exp_rank or args.rank) , (args.exp_time and os.time() + args.exp_time or 0), function(data)
		--ba.notify_err(args.target, term.Get('SetRank'), pl, args.target, args.rank, (args.exp_rank and 'expiring to ' .. args.exp_rank or ''), (args.exp_time and 'in ' .. args.raw.exp_time or ''))
		ba.notify_err(pl, term.Get('SetRank'), pl, args.target, args.rank, (args.exp_rank and 'expiring to ' .. args.exp_rank or ''), (args.exp_time and 'in ' .. args.raw.exp_time or ''))
	end)
end)
:AddParam('player_steamid', 'target')
:AddParam('rank', 'rank')
--:AddParam('time', 'exp_time', 'optional')
--:AddParam('rank', 'exp_rank', 'optional')
:SetFlag('p')
:SetHelp('Установить ранг')


-------------------------------------------------
-- Adminmode
-------------------------------------------------
term.Add('EnterAdminmode', '# включил админ-мод.')
term.Add('ExitAdminmode', '# выключил админ-мод.')


ba.cmd.Create('AdminMode', function(pl, args)
	if pl:GetBVar('adminmode') then
	    hook.Call("AdmExitAdmMod", GAMEMODE, pl)
		ba.notify_staff(term.Get('ExitAdminmode'), pl)
	else
	    hook.Call("AdmEnterAdmMod", GAMEMODE, pl)
		ba.notify_staff(term.Get('EnterAdminmode'), pl)
	end
	pl:SetBVar('adminmode', not (pl:GetBVar('adminmode') or false))
	pl:SetNWBool('moda', not (pl:GetNWBool('moda') or false))
end)
:SetFlag('H')
:SetHelp('Включает возможность летать и двигать предметы')

hook.Add('OnPlayerChangedTeam', 'OnPlayerChangedTeamAdmMode',function(pl, prevTeam, t)
	if pl:HasAccess('*') then 
		pl:SetBVar('adminmode',true)
		pl:SetNWBool( "moda", true )
	else
		if (t == TEAM_ADMIN) or (t == TEAM_MOD) then
			pl:SetBVar('adminmode',true)
			pl:SetNWBool( "moda", true )
		else
			pl:SetBVar('adminmode',false)
			pl:SetNWBool( "moda", false )
		end 
	end
end)

-------------------------------------------------
-- Help
-------------------------------------------------
if (CLIENT) then
	local PANEL = {}

	function PANEL:Init()
		self.search = ui.Create('DTextEntry', self)
		self.search:RequestFocus()
		self.search:SetPlaceholderText('Поиск (без /)')
		self.search.OnChange = function(s)
			self.cmdlist:AddCMD(s:GetValue())
		end

		self.cmdlist = ui.Create('ui_scrollpanel', self)
		self.cmdlist.AddCMD = function(s, inf)
			inf = inf and inf:Trim()
			s:Reset()

			local count = 0
			for k, v in pairs(ba.cmd.GetTable()) do
				if (k ~= v:GetName()) then continue end --Alias skip
				if ((not v:GetFlag()) or LocalPlayer():HasFlag(v:GetFlag())) and ((not inf) or (inf and string.find(k, inf:lower(), 1, true)) or (inf and v:GetHelp() and string.find(v:GetHelp():lower(), inf:lower(), 1, true))) then
				local p = ui.Create('ui_panel')
				p:SetSkin('SUP')
				local l = ui.Label('/' .. v:GetName(), 'ui.22', 25, 5, p)
				l:SetTextColor(ui.col.Close)
				local h = l:GetTall()

				if v:GetHelp() then
					l = ui.Label('Описание: ' .. v:GetHelp(), 'ui.22', 27, 27, p)
					l:SetTextColor(ui.col.Close)
					l:SetPos(27, 45)
					h = h + l:GetTall() - 1
				else
					l = ui.Label('Описания нету.', 'ui.22', 27, 27, p)
					l:SetTextColor(ui.col.Close)
					l:SetPos(27, 45)
					h = h + l:GetTall() - 1
				end

				local a = ''
				
				for k, arg in ipairs(v:GetArgs()) do
					a = a .. arg.Key ..  (k == #v:GetArgs() and '' or ', ')
				end

				if (#v:GetArgs() < 1) then
					a = 'Нет дополнительных параметров.'
				else
					a = 'Параметры: ' .. a
				end

				l = ba.ui.Label(a, p, {font = 'ba.ui.22', color = ui.col.Close})
				l:SizeToContents()
				l:SetPos(27, 27)

				h = h + l:GetTall() + 10

				p:SetTall(h)

				local i = ui.Create('DImage', function(self)
					self:SetPos(5, 5)
					self:SetImage(v:GetIcon())
					self:SetSize(16,16)
				end, p)

				self.cmdlist:AddItem(p)
				count = count + 1
				end
			end

			if (count <= 0) then
			end
		end

		self.cmdlist:AddCMD()
	end

	function PANEL:PerformLayout()
		self.search:SetPos(0, 0)
		self.search:SetSize(self:GetWide(), 25)

		self.cmdlist:SetPos(0, 30)
		self.cmdlist:SetSize(self:GetWide(), self:GetTall() - 30)
	end

	function PANEL:DockToFrame()
		local p = self:GetParent()
		local x, y = p:GetDockPos()
		self:SetPos(x, y)
		self:SetSize(p:GetWide() - 10, p:GetTall() - (y + 5))
	end

	vgui.Register('ba_help_panel', PANEL, 'Panel')
end

ba.cmd.Create('help')
:RunOnClient(function()
	local fr = ui.Create('ui_frame', function(self)
		self:SetSize(650, ScrH() * 0.8)
		self:SetTitle('Доступные команды')
		self:Center()
		self:MakePopup()
	end)

	ui.Create('ba_help_panel', function(self, p)
		self:SetPos(5, 32)
		self:SetSize(p:GetWide() - 10, p:GetTall() - 37)
	end, fr)
end)
