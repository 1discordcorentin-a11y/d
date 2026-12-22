-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/darkrp/commands_sh.lua
term.Add('EntityNoOwner', 'У этого предмета нет владельца.')
term.Add('CannotUnown', 'Вы не можете использовать команду unown на эту дверь.')
term.Add('EntityOwnedBy', '# владеет этим предметом.')
term.Add('AdminUnownedYourDoor', '# отнял владение у вашей двери.')
term.Add('AdminUnownedPlayerDoor', '# отнял владение двери у #.')
term.Add('AdminChangedYourJob', '# поменял вашу работу на #.')
term.Add('AdminChangedPlayerJob', '# поменял работу у # на #.')
term.Add('JobNotFound', 'Работа # не найдена')
term.Add('AdminUnwantedYou', '# убрал у вас розыск.')
term.Add('AdminUnwantedPlayer', '# убрал розыск у #.')
term.Add('PlayerNotWanted', '# не в розыске!')
term.Add('AdminUnarrestedYou', '# снял арест у вас.')
term.Add('AdminUnarrestedPlayer', '# убрал арест у #.')
term.Add('PlayerNotArrested', '# не арестован!')
term.Add('AdminArrestedYou', '# выдал арест вам.')
term.Add('AdminArrestedPlayer', '# выдал арест #.')
term.Add('AdminUnwarrantedYou', '# убрал ваш ордер.')
term.Add('AdminUnwarrantedPlayer', '# убрал ордер у #.')
term.Add('PlayerNotWarranted', '# не имеет ордера!')
-- term.Add('EventInvalid', '# is not a valid event!')
-- term.Add('AdminStartedEvent', '# has started a # event for #.')
term.Add('AdminFrozePlayersProps', '# заморозил пропы #')
term.Add('AdminFrozeAllProps', '# заморозил все пропы.')
term.Add('PlayerVoteInvalid', 'No vote for # exists!')
term.Add('AdminDeniedVote', '# has denied #\'s vote.')
term.Add('AdminDeniedTeamVote', '# has denied the # vote.')
term.Add('AdminAddedYourMoney', '# начислил $# на ваш кошелёк.')
term.Add('AdminAddedMoney', 'Вы начислили $# на кошелёк #.')
term.Add('AdminAddedYourCredits', '# начислил # донат-рублей на ваш аккаунт.')
term.Add('AdminAddedCredits', 'Вы начислили на аккаунт # # донат-рублей.')
-- term.Add('AdminMovedPlayers', 'Moved # players to the other server.')
term.Add('PlayerNotFound', 'Игрок # не найден.')
term.Add('AdminSetHealth', '# установил # здоровье на #.')
term.Add('AdminSetYourHealth', '# установил ваше здоровье на #.')
term.Add('AdminSetArmor', '# установил # броню на #.')
term.Add('AdminSetYourArmor', '# установил вашу броню на #.')
term.Add('AdminSetHunger', '# установил # голод на #.')
term.Add('AdminSetYourHunger', '# установил ваш голод на #.')

term.Add('AdminProtectPlayer', '# включил режим защиты #.')
term.Add('AdminUProtectPlayer', '# выключил режим защиты у #.')

term.Add('AdminunFoodPlayer', '# восстановил голод,хп,броню #.')
term.Add('Adminunresfoodyou', '# восстановил вам голод,хп,броню')

-------------------------------------------------
-- protect
-------------------------------------------------
ba.cmd.Create('Protect', function(pl, args)
	if not args.target:Alive() then
		args.target:Spawn()
	end

	if not args.target:HasGodMode() then
		args.target:GodEnable()
		ba.notify_staff(term.Get('AdminProtectPlayer'), pl, args.target)
	else
		args.target:GodDisable()
		ba.notify_staff(term.Get('AdminUProtectPlayer'), pl, args.target)
	end
end)
	:AddParam('player_entity', 'target')
	:SetFlag('s')
	:SetHelp('protect your target')
	:SetIcon('icon16/lock.png')
	:AddAlias('protect')


ba.cmd.Create('Go', function(pl, args)
	local ent = pl:GetEyeTrace().Entity
	local owner = ent:CPPIGetOwner() or ent.ItemOwner
	if IsValid(ent) and IsValid(owner) then
		ba.notify(pl, term.Get('EntityOwnedBy'), pl:IsAdmin() and owner or owner:NameID())
	else
		ba.notify_err(pl, term.Get('EntityNoOwner'))
	end
end)
	:SetHelp 'Узнать владельца пропа'

ba.cmd.Create('Unown', function(pl, args)
	local ent = pl:GetEyeTrace().Entity
	if IsValid(ent) and ent:IsDoor() then
		ba.notify(ent:DoorGetOwner(), term.Get('AdminUnownedYourDoor'), pl)
		ba.notify_staff(term.Get('AdminUnownedPlayerDoor'), pl, ent:DoorGetOwner())
		ent:DoorUnOwn()
	else
		ba.notify_err(pl, term.Get('CannotUnown'))
	end
end)
	:SetFlag 'M'
	:SetHelp 'Убрать владельца двери'

local setjob_whitelist = (SERVER and GmodRPBridge.Config.List("setjob") or {})

ba.cmd.Create('Setjob', function(pl, args)
	for k, v in ipairs(rp.teams) do
		if string.find(v.name:lower(), args.name:lower()) then
			if tobool(v.customCheckInfo) && ! (pl:HasAccess("*") || setjob_whitelist[pl:SteamID()]) then
				return ba.notify(pl, 'Вы не можете сетать профессии которые используются за ' .. v.customCheckInfo .. '!')
			end
			if v.name:lower() == "варонислав бладон" then
				return ba.notify(pl, 'нет')
			end
			ba.notify(args.target, term.Get('AdminChangedYourJob'), pl, v.name)
			ba.notify_staff(term.Get('AdminChangedPlayerJob'), pl, args.target, v.name)
			if not args.target:Alive() then
				args.target:Spawn()
			end
			args.target:ChangeTeam(k, true)
			args.target:Spawn()
			return
		end
	end
	return ba.notify_err(pl, term.Get('JobNotFound'), args.name)
end)
	:AddParam('player_entity', 'target')
	:AddParam('string', 'name')
	:SetFlag 'A'
	:SetHelp 'Установить профессию'

ba.cmd.Create('Force Unwant', function(pl, args)
	if args.target:IsWanted() then
		ba.notify(args.target, term.Get('AdminUnwantedYou'), pl)
		ba.notify_staff(term.Get('AdminUnwantedPlayer'), pl, args.target)
		args.target:UnWanted(pl, false)
	else
		return ba.notify_err(pl, term.Get('PlayerNotWanted'), args.target)
	end
end)
	:AddParam('player_entity', 'target')
	:SetFlag 'A'
	:SetHelp 'Убрать розыск'
	:AddAlias 'funwant'

ba.cmd.Create('Force Unarrest', function(pl, args)
	if args.target:IsArrested() then
		ba.notify(args.target, term.Get('AdminUnarrestedYou'), pl)
		ba.notify_staff(term.Get('AdminUnarrestedPlayer'), pl, args.target)
		args.target:UnArrest(pl, false)
	else
		return ba.notify_err(pl, term.Get('PlayerNotArrested'), args.target)
	end
end)
	:AddParam('player_entity', 'target')
	:SetFlag 'A'
	:SetHelp 'Вытащить из тюрьмы'
	:AddAlias 'funarrest'

ba.cmd.Create('Uncuff', function(pl, args)
	local target = args.target
	if not target:GetNWBool('isHandcuffed') and not target:HasWeapon('weapon_handcuffed') then
		return ba.notify_err(pl, '# не в наручниках!', target)
	end

	if target:GetNWBool('isHandcuffed') then
		target:SetNWBool('isHandcuffed', false)
		for _, v in ipairs(target.HandcuffedWeapons or {}) do
			local weapon = target:Give(v[1], true)
			if IsValid(weapon) and v[2] == true then weapon.donate = true end
		end
		for ammoType, amount in pairs(target.HandcuffedWeaponAmmo or {}) do
			target:SetAmmo(amount, ammoType)
		end
		target:SetWalkSpeed(rp.cfg.WalkSpeed)
		target:SetRunSpeed(rp.cfg.RunSpeed)
	end

	target:StripWeapon('weapon_handcuffed')
	target:SwitchToDefaultWeapon()
	ba.notify(target, '# снял с вас наручники.', pl)
	ba.notify_staff('# снял наручники с #.', pl, target)
end)
	:AddParam('player_entity', 'target')
	:SetFlag 'A'
	:SetHelp 'Снять стяжки и полицейские наручники'

ba.cmd.Create('Force Arrest', function(pl, args)
	if ! args.target:IsArrested() then
		ba.notify(args.target, term.Get('AdminArrestedYou'), pl)
		ba.notify_staff(term.Get('AdminArrestedPlayer'), pl, args.target)
		args.target:Arrest(actor, "test")
	else
		ba.notify_err(pl, term.Get('PlayerNotArrested'), args.target)
	end
end)
	:AddParam('player_entity', 'target')
	:SetFlag('A')
	:SetHelp('Force unarrests a player')
	:AddAlias('arrest')

ba.cmd.Create('Force UnWarrant', function(pl, args)
	if args.target:IsWarranted() then
		ba.notify(args.target, term.Get('AdminUnwarrantedYou'), pl)
		ba.notify_staff(term.Get('AdminUnwarrantedPlayer'), pl, args.target)
		args.target:UnWarrant(pl)
	else
		return ba.notify_err(pl, term.Get('PlayerNotWarranted'), args.target)
	end
end)
	:AddParam('player_entity', 'target')
	:SetFlag 'A'
	:SetHelp 'Убрать ордер'
	:AddAlias 'funwarrant'

ba.cmd.Create('Freeze Props', function(pl, args)
	if IsValid(args.target) then
		ba.notify_staff(term.Get('AdminFrozePlayersProps'), pl, args.target)
		for k, v in ipairs(ents.GetAll()) do
			if IsValid(v) and v:IsProp() and (v:CPPIGetOwner() == args.target) then
				local phys = v:GetPhysicsObject()
				if IsValid(phys) then
					phys:EnableMotion(false)
				end
				constraint.RemoveAll(v)
			end
		end
	else
		ba.notify_staff(term.Get('AdminFrozeAllProps'), pl)
		for k, v in ipairs(ents.GetAll()) do
			if IsValid(v) and v:IsProp() then
				local phys = v:GetPhysicsObject()
				if IsValid(phys) then
					phys:EnableMotion(false)
				end
				constraint.RemoveAll(v)
			end
		end
	end
end)
	:AddParam('player_entity', 'target', 'optional')
	:SetFlag 'A'
	:SetHelp 'Заморозить все пропы'

ba.cmd.Create('Deny Vote', function(pl, args)
	if not pl:IsRoot() then
		pl:ChatPrint('У вас нет доступа!')
		return
	end

	if (not rp.VoteExists(args.target)) then
		ba.notify_err(pl, term.Get('PlayerVoteInvalid'), args.target)
	else
		GAMEMODE.vote.DestroyVotesWithEnt(args.target)
		ba.notify_staff(term.Get('AdminDeniedVote'), pl, args.target)
	end
end)
	:AddParam('player_entity', 'target')
	:SetFlag 'M'
	:SetHelp 'Отметь голосование'

ba.cmd.Create('Deny Team Vote', function(pl, args)
	if not pl:IsRoot() then
		pl:ChatPrint('У вас нет доступа!')
		return
	end

	if (! rp.teamVote.Votes[args.target]) then
		ba.notify_err(pl, term.Get('PlayerVoteInvalid'), args.target)
	else
		rp.teamVote.Votes[args.target] = nil
		for k, v in ipairs(rp.teams) do
			if (v.name == args.target) then
				v.CurVote = nil
			end
		end
		ba.notify_staff(term.Get('AdminDeniedTeamVote'), pl, args.target)
	end
end)
	:AddParam('string', 'target')
	:SetFlag 'M'
	:SetHelp 'Отметь голосование группы'

local addMoneyWhitelist = (SERVER and GmodRPBridge.Config.List("addmoney") or {})

ba.cmd.Create('Add Money', function(pl, args)
	if IsValid(pl) and not pl:IsServerStaff() and (not addMoneyWhitelist[pl:SteamID()]) then
		ba.notify(pl, 'Вам недоступна эта функция!')
		return
	end

	args.target:AddMoney(tonumber(args.amount))
	ba.notify(args.target, term.Get('AdminAddedYourMoney'), pl, args.amount)
	ba.notify(pl, term.Get('AdminAddedMoney'), args.amount, args.target)
end)
	:AddParam('player_entity', 'target')
	:AddParam('string', 'amount')
	:SetFlag '*'
	:SetHelp 'Выдать деньги'


if (SERVER) then util.AddNetworkString('Pocket.Inspect') end

local setHealth = ENTITY._SetHealth or ENTITY.SetHealth
ba.cmd.Create('Set Health', function(pl, args)
	setHealth(args.target, args.health)

	ba.notify_staff(term.Get('AdminSetHealth'), pl, args.target, args.health)
	ba.notify(args.target, term.Get('AdminSetYourHealth'), pl, args.health)
end)
	:AddParam('player_entity', 'target')
	:AddParam('string', 'health')
	:SetFlag 'S'
	:SetHelp 'Установить здоровье'

ba.cmd.Create('Set Armor', function(pl, args)
	args.target:SetArmor(args.armor)

	ba.notify_staff(term.Get('AdminSetArmor'), pl, args.target, args.armor)
	ba.notify(args.target, term.Get('AdminSetYourArmor'), pl, args.armor)
end)
	:AddParam('player_entity', 'target')
	:AddParam('string', 'armor')
	:SetFlag 'S'
	:SetHelp 'Установить броню'


local function addTime(pl, amount, cback)
	local db = ba.data.GetDB()
	db:Query('SELECT * FROM `ba_users` WHERE steamid="' .. pl:SteamID64() .. '";', function(_data)
		local data = _data[1] or {}
		local total = amount * 60 + data.playtime
		db:Query("UPDATE `ba_users` SET `playtime`=" .. total .. " WHERE steamid=" .. pl:SteamID64() .. ";")
		pl:SetNetVar('PlayTime', total)
	end)
end

ba.cmd.Create('Add PlayTimes', function(pl, args)
	addTime(args.target, tonumber(args.amount))
end)
	:AddParam('player_entity', 'target')
	:AddParam('string', 'amount')
	:SetFlag('*')
	:SetHelp('Добавляет время в Минутах')

rp.AddCommand('removeprops', function(pl)
	for k, v in ipairs(ents.GetAll()) do
		if (v:CPPIGetOwner() == pl) then
			v:Remove()
		end
	end
end)

concommand.Add("addplaytime", function(pl, args)
	if pl:GetUserGroup() == "root" then
		addTime(args[0], tonumber(args[1]))
	end
end)

