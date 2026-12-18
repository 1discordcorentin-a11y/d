-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/punishment.lua
term.Add('AdminKickedPlayer', '# кикнул #. Причина: #.')
term.Add('AdminBannedPlayer', '# забанил # на #. Причина: #.')
term.Add('AdminUpdatedBan', '# изменил бан # на #. Причина: #.')
term.Add('PlayerAlreadyBanned', 'Этот игрок уже имеет бан. Чтобы его продлить вам нужен флаг доступа "z".')
term.Add('BanNeedsPermission', 'Для бесконечного бана вам нужно разрешение, укажите ник кто вам его дал. Добавьте в причина(в скобках ник админа).')
term.Add('AdminPermadPlayer', '# забанил навсегда #. Причина: #.')
term.Add('AdminUpdatedBanPerma', '# продлил бан навсегда #. Причина: #.')
term.Add('PlayerAlreadyPermad', 'Этот игрок уже имеет бан! Чтобы его продлить навсегда, вам нужен флаг доступа "G".')
term.Add('AdminUnbannedPlayer', '# разбанил #. Причина: #.')
term.Add('BanTimeRestriction', 'Вы не можете выдать бан больше чем на 7 дней!')
term.Add('BanTimeRestriction2', 'Вы не можете выдать бан больше чем на 22 дня!')
term.Add('BanTimeRestriction3', 'Вы не можете выдать бан больше чем на 38 дней!')
term.Add('BanTimeRestriction4', 'Вы не можете выдать бан больше чем на 3 месяца!')
term.Add('BanTimeRestriction5', 'Вы не можете выдать бан больше чем на doxuya')
xxxx = {"STEAM_0:1:14594959","STEAM_0:0:47648827","STEAM_0:0:87162485","STEAM_0:0:453902831","STEAM_0:1:237227945"}
-------------------------------------------------
-- Kick
-------------------------------------------------
ba.cmd.Create('Kick', function(pl, args)
	pl.kickTimeLast = pl.kickTimeLast or 0 
	if (CurTime() > pl.kickTimeLast + 30 or pl:IsRoot() or pl:IsNabor()) then 
		ba.notify_all(term.Get('AdminKickedPlayer'), pl, args.target, args.reason)
		args.target:Kick(args.reason)
		pl.kickTimeLast = CurTime()
		hook.Call('AdmKickPlayer', GAMEMODE, args.target, pl, args.reason)
	else
		ba.notify_err(pl,"Подождите еще "..string.FormattedTime(30-math.abs( pl.kickTimeLast - CurTime() ),"%02i:%02i:%02i").." секунд перед следующим киком.")
	end
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'reason')
:SetFlag 'X'
:SetIcon('icon16/door_open.png')
:SetHelp 'Кикнуть.'

-------------------------------------------------
-- Ban
-------------------------------------------------


ba.cmd.Create('Ban', function(pl, args)
    local check = filtergovna(1, args.target, args.raw.time, args.reason, pl, args.time)
	local banned, _ = ba.IsBanned(ba.InfoTo64(args.target))
	if table.HasValue( xxxx, args.target ) and not pl:HasAccess('*') then
	ba.notify_err(pl, term.Get('BanTimeRestriction'))
		return
	end
	
if !check then return end

	pl.lastTimeUsed = pl.lastTimeUsed or 0
	if ( CurTime() > pl.lastTimeUsed + 30 or pl:IsRoot() or pl:IsNabor()) then 
if not banned then
		ba.Ban(args.target, args.reason, args.time, pl, function()
			ba.notify_all(term.Get('AdminBannedPlayer'), pl, args.target, args.raw.time, args.reason)
			hook.Call( "LogsSend", nil, pl, "AdmBanPlayer", {ba.InfoTo32(args.target), args.raw.time, args.reason} )
		end)
	elseif banned and (not isplayer(pl) or pl:HasAccess('z')) then
		ba.UpdateBan(ba.InfoTo64(args.target), args.reason, args.time, pl, function()
			ba.notify_all(term.Get('AdminUpdatedBan'), pl, args.target, args.raw.time, args.reason)
			hook.Call( "LogsSend", nil, pl, "AdmUpdBanPlayer", {ba.InfoTo32(args.target), args.raw.time, args.reason} )
		end)
	else
		ba.notify_err(pl, term.Get('PlayerAlreadyBanned'))
	end
	pl.lastTimeUsed = CurTime()
	else
		ba.notify_err(pl,"Подождите еще "..string.FormattedTime(30-math.abs( pl.lastTimeUsed - CurTime() ),"%02i:%02i:%02i").." секунд перед следующим баном.")
	end
end)
:AddParam('player_steamid', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag 'M'
:SetIcon('icon16/door_open.png')
:SetHelp 'Забанить.'


-------------------------------------------------
-- Clear
-------------------------------------------------
ba.cmd.Create('clearbans', function(pl, args)
if SERVER then 
	    local cmname = "clearbans"
		--glaz(pl,cmname,args.steamid,cmname)
 end
	ba.ClearBans(pl, ba.InfoTo64(args.steamid), function()
		ba.notify_err(pl, "Очистили баны у " .. ba.InfoTo64(args.steamid))
	end)
end)
:AddParam('player_steamid', 'steamid')
:SetFlag 'p'
:SetHelp 'Очистить баны'

-------------------------------------------------
-- Perma
-------------------------------------------------
ba.cmd.Create('Perma', function(pl, args)
	local banned, _ = ba.IsBanned(ba.InfoTo64(args.target))
	if table.HasValue( xxxx, args.target ) and not pl:HasAccess('*') then
	ba.notify_err(pl, term.Get('BanTimeRestriction'))
		return
	end
	
	if not banned then
		if (!pl:HasAccess("z")) then
			if (!string.find(args.reason:lower(), 'perm:')) then
				ba.notify(pl, term.Get('BanNeedsPermission'))
				return
			end
		end

		ba.Ban(args.target, args.reason, 0, pl, function()
			ba.notify_all(term.Get('AdminPermadPlayer'), pl, args.target, args.reason)
			hook.Call( "LogsSend", nil, pl, "AdmPermBanPlayer", {ba.InfoTo32(args.target), args.reason} )
			if isplayer(args.target) then
			args.target:Kick(args.reason)
			end
		end)
	elseif banned and (not isplayer(pl) or pl:HasAccess('z')) then
		ba.UpdateBan(ba.InfoTo64(args.target), args.reason, 0, pl, function()
		    ba.notify_all(term.Get('AdminUpdatedBanPerma'), pl, args.target, args.reason)
			 hook.Call( "LogsSend", nil, pl, "AdmUpdBanPPlayer", {ba.InfoTo32(args.target), args.reason} )
			if isplayer(args.target) then
			--print("test")
			args.target:Kick(args.reason)
			end
		end)
	else
		ba.notify_err(pl, term.Get('PlayerAlreadyPermad'))
	end
end)
:AddParam('player_steamid', 'target')
:AddParam('string', 'reason')
:SetFlag 'L'
:SetIcon('icon16/door_open.png')
:SetHelp 'Забанить навсегда.'

-------------------------------------------------
-- Unban
------------------------------------------------- 
ba.cmd.Create('Unban', function(pl, args)
	
	
	ba.Unban(ba.InfoTo64(args.steamid), args.reason.."["..pl:SteamID().."]", function()
	     hook.Call( "LogsSend", nil, pl, "AdmUnBanPlayer", {ba.InfoTo32(args.steamid),  args.reason} )
		ba.notify_all(term.Get('AdminUnbannedPlayer'), pl, args.steamid, args.reason)
	end)
end)
:AddParam('player_steamid', 'steamid')
:AddParam('string', 'reason')
:SetFlag 'L'
:SetIcon('icon16/door_open.png')
:SetHelp 'Разбанить.'


-------------------------------------------------
-- Warn
-------------------------------------------------

term.Add('AdminWarnPlayer', '# выдал warn #. Причина: #')
term.Add('YouWarned', '# выдал вам warn. Причина: #')
term.Add('SelfWarn', 'При выдаче варна себе, необходимо указывать стимайди админа, который провел разборку. \nПример: #')
ba.cmd.Create('warn', function(pl, args)
    if pl == args.target and not args.reason:lower():match('by steam_0:') then return ba.notify_err(pl, term.Get('SelfWarn'), '/warn STEAM_0:0:12345 by STEAM_0:1:54321') end

    ba.notify(args.target, term.Get('YouWarned'), pl, args.reason)
    ba.notify_staff(term.Get('AdminWarnPlayer'), pl, args.target, args.reason)
    hook.Call('AdmWarnPlayer', GAMEMODE, args.target, pl, args.reason)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'reason')
:SetFlag('m')
:SetHelp('Выдать предупреждение игроку\n/warn <Ник/SteamID> <Причина>')
