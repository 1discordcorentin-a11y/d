-- oink.industries
-- lua source: addons/script_badmin/lua/ba/plugins/setplus.lua
local function getSubscription()
	local gmodrp = ba.GmodRPPlus
	local infinity = ba.InfinityPlus
	local preferred = (IsGmodRP and IsGmodRP()) and gmodrp or infinity
	local data = preferred or gmodrp or infinity

	if not data then return end

	return data, (data == gmodrp) and 'GmodRP+' or 'Infinity+'
end

ba.cmd.Param('steamid64')
	:Parse(function(self, pl, cmd, arg, opts)
		local target = player.Find(arg)
		if IsValid(target) then
			return true, target:SteamID64()
		end

		if ba.IsSteamID(arg) then
			return true, util.SteamIDTo64(arg)
		end

		if string.match(arg, '^7656119%d+$') then
			return true, arg
		end

		return false, 'Игрок ' .. arg .. ' не найден, укажите корректный SteamID!'
	end)
	:Complete(function(self, arg, opts)
		if (arg ~= nil) and (ba.IsSteamID(arg) or string.match(arg, '^7656119%d+$')) then
			return {arg}
		end

		local ret = {}
		for _, pl in ipairs(player.GetAll()) do
			if (arg == nil) or string.find(pl:Name():lower(), arg:lower(), 1, true) then
				ret[#ret + 1] = pl:Name()
			end
		end
		return ret
	end)
	:Menu(function(self, parent, w, h, opts)
		ui.Create('DLabel', function(self)
			self:SetPos(7.5, h + 1)
			self:SetText(ba.str.Capital(opts.Key) .. ':')
			self:SizeToContents()
		end, parent)

		local entry = ui.Create('DTextEntry', function(self)
			self:SetSize(w - 85, 25)
			self:SetPos(80, h)
		end, parent)
		return entry, (h + entry:GetTall())
	end)

ba.cmd.Create('SetPlus', function(pl, args)
	if IsValid(pl) and not pl:IsServerStaff() then
		ba.notify_err(pl, 'Вам недоступна эта команда!')
		return
	end

	local data, name = getSubscription()
	if not data then
		ba.notify_err(pl, 'Система подписок не найдена на этом сервере!')
		return
	end

	local hours = tonumber(args.hours)
	if (not hours) or (hours < 0) then
		ba.notify_err(pl, 'Укажите количество часов (0 - забрать подписку)!')
		return
	end

	local steamId64 = args.target
	local target = player.GetBySteamID64(steamId64)
	local label = IsValid(target) and target or util.SteamIDFrom64(steamId64)

	if (hours == 0) then
		if data.Cache and (not data.Cache[steamId64]) then
			ba.notify_err(pl, string.format('У # нет подписки %s!', name), label)
			return
		end

		data.RemoveUser(steamId64)
		ba.notify_staff(string.format('# забрал подписку %s у #', name), pl, label)
		return
	end

	data.AddUser(steamId64, math.floor(hours * 3600), true)
	ba.notify_staff(string.format('# выдал подписку %s игроку # на %s ч.', name, hours), pl, label)

	if IsValid(target) then
		ba.notify(target, string.format('Вам выдана подписка %s на %s ч.!', name, hours))
	end
end)
	:AddParam('steamid64', 'target')
	:AddParam('string', 'hours')
	:SetFlag('*')
	:SetIcon('icon16/ruby.png')
	:SetHelp('Выдать подписку. Пример: /setplus STEAM_0:1:82937240 24 (0 - забрать подписку)')

