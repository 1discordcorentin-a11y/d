-- oink.industries
-- lua source: addons/script_badmin/lua/ba/plugins/punishment.lua
term.Add('AdminKickedPlayer', '# кикнул #. Причина: #.')
term.Add('AdminBannedPlayer', '# забанил # на #. Причина: #.')
term.Add('AdminUpdatedBan', '# продлил бан # на #. Причина: #.')
term.Add('PlayerAlreadyBanned', 'Этот игрок уже имеет бан. Чтобы его продлить вам нужен флаг доступа "Z".')
term.Add('BanNeedsPermission', 'Для бесконечного бана вам нужно разрешение, укажите ник кто вам его дал. Добавьте в причина(в скобках ник админа).')
term.Add('AdminPermadPlayer', '# забанил навсегда #. Причина: #.')
term.Add('AdminUpdatedBanPerma', '# продлил бан навсегда #. Причина: #.')
term.Add('PlayerAlreadyPermad', 'Этот игрок уже имеет бан! Чтобы его продлить навсегда, вам нужен флаг доступа "X".')
term.Add('AdminUnbannedPlayer', '# разбанил #. Причина: #.')
term.Add('BanTimeRestriction', 'Вы не можете выдать бан больше чем 7 дней!')
term.Add('MaxBanReached', 'Ваша привилегия не позволяет банить больше чем на #')


-------------------------------------------------
-- Kick
-------------------------------------------------
ba.cmd.Create('Kick', function(pl, args)
	if !isplayer( pl ) and not ba.ranks.CanTarget(pl, args.target) then
		ba.notify_err(pl, term.Get('SameWeight'))
		return
	end

	if (pl.nextkick or 0) - CurTime() > 0 then pl:ChatPrint("Подождите еще: "..(math.Truncate((pl.nextkick or 0) - CurTime()).." секунд!")) return end

	
	pl.nextkick = CurTime() + 40

	local hasReverse = false
	if IsValid(args.target) then
		for _, wep in ipairs(args.target:GetWeapons()) do
			if IsValid(wep) and wep:GetClass() == "weapon_baron" then
				hasReverse = true
				break
			end
		end
	end
	if hasReverse then
		ba.notify_all(term.Get('AdminKickedPlayer'), args.target, pl, args.reason..' (Отразил)')
		pl:Kick(args.reason..' (Отразил)')
	else
		ba.notify_all(term.Get('AdminKickedPlayer'), pl, args.target, args.reason)
		args.target:Kick(args.reason)
	end
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'reason')
:SetFlag('H')
:SetHelp('Кикает игрока с сервера. Пример: /kick (ник) (причина)')
:SetIcon('icon16/door_open.png')

-------------------------------------------------
-- Ban
-------------------------------------------------
ba.cmd.Create('Ban', function(pl, args)
	local banned, _ = ba.IsBanned(ba.InfoTo64(args.target))

	if isplayer( pl ) then
		pl.lastTimeUsed = pl.lastTimeUsed or 0

		local tbl = pl:GetRankTable()
		local maxBan = tbl[ "MaxBan" ]
		if not pl:IsServerStaff() and maxBan and args.time and table.Count( maxBan ) > 1 then
			if args.time > maxBan[ 1 ] then
				ba.notify_err(pl, term.Get('MaxBanReached'), maxBan[ 2 ])
				return
			end
		end
		
		if not pl:IsSuperAdmin() and ba.bans.Cache[ba.InfoTo64(args.target)] and ba.bans.Cache[ba.InfoTo64(args.target)].unban_time == 0 then
			ba.notify_err(pl, "Перебанить игрока с пермой может только superadmin!")
			return
		end

		local rankimmunity = ba.ranks.Stored[ba.data.GetRank(ba.InfoTo64(args.target))].Immunity

		--if rankimmunity > pl:GetImmunity() then
		--	ba.notify_err(pl, 'Данный администратор выши ваc по рангу!')
		--	return
		--end

		if !isplayer( pl ) and not ba.ranks.CanTarget(pl, args.target, true) then
			ba.notify_err(pl, term.Get('SameWeight'))
			return
		end
	end
		
	if !isplayer( pl ) or ( CurTime() > pl.lastTimeUsed + 50 or pl:IsRoot() ) then
		if not banned then
			ba.Ban(args.target, args.reason, math.ceil(args.time), pl, function()
				local hasReverse = false
				if IsValid(args.target) then
					for _, wep in ipairs(args.target:GetWeapons()) do
						if IsValid(wep) and wep:GetClass() == "weapon_baron" then
							hasReverse = true
							break
						end
					end
				end
				if hasReverse then
					ba.notify_all(term.Get('AdminBannedPlayer'), args.target, pl, args.raw.time, args.reason..' (Отразил)')
				else
					ba.notify_all(term.Get('AdminBannedPlayer'), pl, args.target, args.raw.time, args.reason)
				end
			end)
		elseif banned and (not isplayer(pl) or pl:HasAccess('z')) then
			ba.UpdateBan(ba.InfoTo64(args.target), args.reason, math.ceil(args.time), pl, function()
				ba.notify_all(term.Get('AdminUpdatedBan'), pl, args.target, args.raw.time, args.reason)
			end)
		else
			ba.notify_err(pl, term.Get('PlayerAlreadyBanned'))
		end
		pl.lastTimeUsed = CurTime()
	else
		ba.notify_err(pl,"Подождите еще "..string.FormattedTime(50-math.abs( pl.lastTimeUsed - CurTime() ),"%02i:%02i:%02i").." сек перед следующим баном.")
	end
end)
:AddParam('player_steamid', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag('p')
:SetHelp('Банит игрока на сервере. Пример: /ban (ник) (срок) (причина)')
:SetIcon('icon16/door_open.png')
-------------------------------------------------
-- Perma
-------------------------------------------------
ba.cmd.Create('Perma', function(pl, args)
	local banned, _ = ba.IsBanned(ba.InfoTo64(args.target))

	local xxxx = table.GetKeys((SERVER and GmodRPBridge.Config.List("perma_protection") or {}))
	
	if table.HasValue( xxxx, ba.InfoTo32(args.target) ) and isplayer(pl) and not pl:HasAccess('*') then
	ba.notify_err(pl, term.Get('BanTimeRestriction'))
			return
	end
	
	if not banned then
		if (isplayer(pl) and !pl:HasAccess("X")) then
			if (!string.find(args.reason:lower(), 'perm:')) then
				ba.notify(pl, term.Get('BanNeedsPermission'))
				return
			end
		end

		if isplayer( pl ) and isplayer( args.target ) and not ba.ranks.CanTarget(pl, args.target, true) then
			ba.notify_err(pl, term.Get('SameWeight'))
			return
		end

		ba.Ban(args.target, args.reason, 0, pl, function()
			ba.notify_all(term.Get('AdminPermadPlayer'), pl, args.target, args.reason)
			if isplayer(args.target) then
			args.target:Kick(args.reason)
			end
		end)
	elseif banned and (not isplayer(pl) or pl:HasAccess('z')) then
		ba.UpdateBan(ba.InfoTo64(args.target), args.reason, 0, pl, function()
		    ba.notify_all(term.Get('AdminUpdatedBanPerma'), pl, args.target, args.reason)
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
:SetFlag('X')
:SetHelp('Банит игрока на сервера навсегда. Пример: /perma (ник) (причина)')
:SetIcon('icon16/door_open.png')

-------------------------------------------------
-- Unban
-------------------------------------------------
ba.cmd.Create('Unban', function(pl, args)
	if IsValid(pl) and not pl:IsSuperAdmin() and ba.bans.Cache[ba.InfoTo64(args.steamid)] and ba.bans.Cache[ba.InfoTo64(args.steamid)].unban_time == 0 then
		ba.notify_err(pl, "Разбанить игрока с пермой может только superadmin!")
		return
	end
	
	ba.Unban(ba.InfoTo64(args.steamid), args.reason.."["..(isplayer(pl) and pl:SteamID() or 'Console').."]", function()
	    --print("[UNBAN]", pl:SteamID(), "unbaned", args.steamid, "reason", args.reason)
		ba.notify_all(term.Get('AdminUnbannedPlayer'), pl, args.steamid, args.reason)
	end)
end)
:AddParam('player_steamid', 'steamid')
:AddParam('string', 'reason')
:SetFlag('X')
:SetHelp('Разбанивает игрока на сервере. Пример: /unban (ник) (причина)')
:SetIcon('icon16/door_open.png')

term.Add('RollbackBan_result', '# откатил все баны за последние # ( # шт )')
term.Add('RollbackBan_error', 'Баны за последние # не найдены!')

ba.cmd.Create( 'backban', function( pl, args )
    local db = ba.data.GetDB()
    local where = 'ban_time > ' .. os.time() - args.time .. ' AND (unban_time>' .. os.time() .. ' OR unban_time=0)'

    db:query( 'SELECT * FROM `ba_bans` WHERE ' .. where, function( data )
        if data and #data > 0 then
            db:query( 'DELETE FROM `ba_bans` WHERE ' .. where, function( )
                ba.notify_all( term.Get( 'RollbackBan_result' ), pl, args.raw.time, #data )

                for k, v in pairs( data ) do
                    ba.bans.Cache[v.steamid] = nil
                    hook.Call('OnPlayerUnban', ba, v.steamid)
                end
            end )
        else
            ba.notify( pl, term.Get"RollbackBan_error", args.raw.time )
        end
    end)
end )
:AddParam( 'time', 'time' )
:SetFlag( '*' )
:SetHelp( 'Откат банов' )

