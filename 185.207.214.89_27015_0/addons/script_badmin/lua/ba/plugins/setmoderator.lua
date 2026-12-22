-- oink.industries
-- lua source: addons/script_badmin/lua/ba/plugins/setmoderator.lua
ba.cmd.Create('SetModerator', function(pl, args)
	if IsValid(pl) and not pl:IsServerStaff() then
		ba.notify_err(pl, 'Вам недоступна эта команда!')
		return
	end

	if (not staff) or (not isfunction(staff.SetModerator)) then
		ba.notify_err(pl, 'Система модераторов не найдена на этом сервере!')
		return
	end

	local steamId64 = args.target
	local target = player.GetBySteamID64(steamId64)
	local label = IsValid(target) and target or util.SteamIDFrom64(steamId64)

	local enabled = not staff.IsModerator(steamId64)

	staff.SetModerator(steamId64, enabled)

	if enabled then
		ba.notify_staff('# выдал # статус модератора', pl, label)

		if IsValid(target) then
			ba.notify(target, 'Вам выдан статус модератора!')
		end
	else
		ba.notify_staff('# лишил # статуса модератора', pl, label)

		if IsValid(target) then
			ba.notify(target, 'У вас забрали статус модератора!')
		end
	end
end)
	:AddParam('steamid64', 'target')
	:SetFlag('*')
	:SetIcon('icon16/shield.png')
	:SetHelp('Переключить статус модератора. Пример: /setmoderator STEAM_0:1:82937240')

