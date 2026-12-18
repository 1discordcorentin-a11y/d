-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/commands_sh.lua
term.Add('EntityNoOwner', 'У этого объекта нету владельца.')
term.Add('CannotUnown', 'Вы не можете продать эту дверь.')
term.Add('EntityOwnedBy', '# владеет этим объектом.')
term.Add('AdminUnownedYourDoor', '# продал вашу дверь.')
term.Add('AdminUnownedPlayerDoor', '# продал дверь #.')
term.Add('AdminChangedYourJob', '# сменил вашу профессию на #.')
term.Add('AdminChangedPlayerJob', '# сменил профессию # на #.')
term.Add('JobNotFound', 'Профессия # не найдена!')
term.Add('AdminUnwantedYou', '# снял с вас розыск.')
term.Add('AdminUnwantedPlayer', '# снял розыск с #.')
term.Add('AdminwantedPlayer', '# повесил розыск на #.')
term.Add('AdminwantedYou', '# повесил на вас розыск.')
term.Add('PlayerWanted', '# уже в розыске!')
term.Add('PlayerNotWanted', '# не разыскивается!')
term.Add('AdminUnarrestedYou', '# освободил вас из тюрьмы.')
term.Add('AdminUnarrestedPlayer', '# освободил из тюрьмы #.')
term.Add('AdminArrestedYou', '# арестовал вас.')
term.Add('AdminArrestedPlayer', '# арестовал #.')
term.Add('PlayerNotArrested', '# не арестован!')
term.Add('AdminUnwarrantedYou', '# отменил ордер на ваш обыск.')
term.Add('AdminUnwarrantedPlayer', '# отменил ордер на обыск #.')
term.Add('PlayerNotWarranted', '# нету ордера!')
term.Add('EventInvalid', '# недопустимый ивент!')
term.Add('AdminStartedEvent', '# запустил ивент # на #.')
term.Add('AdminFrozePlayersProps', '# заморозил пропы #.')
term.Add('AdminFrozeAllProps', '# заморозил все пропы.')
term.Add('PlayerVoteInvalid', 'Голосования на # не запущено!')
term.Add('AdminDeniedVote', '# отменил голосование на увольнение для #.')
term.Add('AdminDeniedTeamVote', '# отменил голосование на профессию #.')
term.Add('AdminAddedYourMoney', '# добавил $# на ваш счет.')
term.Add('AdminAddedMoney', 'Вы добавили $# игроку # на счет.')
term.Add('AdminAddedYourCredits', '# добавил # донат-поинтов на ваш аккаунт.')
term.Add('AdminAddedCredits', 'Вы добавили # донат-поинтов на аккаунт #.')
term.Add('AdminMovedPlayers', 'Переместил # игроков на другой сервер.')
term.Add('PlayerNotFound', 'Не удалось найти игрока #.')
--term.Add('PlayerNotFound', 'Не удалось найти игрока #.')
term.Add('AdminSetYourHealth', '# установил ваше здоровье на #\'%.')
--term.Add('AdminSetArmor', '# has set #\'s armor to #.')
term.Add('AdminSetYourArmor', '# установил вашу броню на #\'%.')
term.Add('AdminSetArmor', '# установил # уровень брони на #\'%.')
term.Add('AdminSetHealth', '# установил # уровень здоровья на #\'%.')
term.Add('AdminSetYourFood', '# установил твой уровень сытости на #\'%.')
term.Add('AdminSetFood', '# установил # уровень сытости на #\'%.')
term.Add('AdminCuffYou', '# снял с вас наручники.')
term.Add('AdminCuffPlayer', '# снял наручники с #.')
term.Add('PlayerNotCuff', '# не в наручниках!')
term.Add('AdminunСuff2You', '# надел на вас наручники.')
term.Add('AdminunСuff1Player', '# надел наручники на #.')
term.Add('PlayerCuff', '# уже в наручниках!')
term.Add('AdminunFoodPlayer', '# восстановил голод, хп, броню # на 100\'%.')
term.Add('Adminunresfoodyou', '# восстановил вам голод, хп, броню на 100\'%.')
term.Add('nopehp', 'Недоступно.')
term.Add('AdminGodPlayer', '# установил godmode #.')
term.Add('AdminUGodPlayer', '# убрал godmode #.')

term.Add('AdmCuffYou', '# надел на вас наручники.')
term.Add('AdmCuffPlayer', '# надел наручники на #.')
term.Add('PlayerCuff', '# уже в наручниках!')

-------------------------------------------------
-- god
-------------------------------------------------
ba.cmd.Create('God', function(pl, args)
	if not args.target:Alive() then
		args.target:Spawn()
	end
		
	if not args.target:HasGodMode() then
		args.target:GodEnable()
		
		ba.notify_staff(term.Get('AdminGodPlayer'), pl, args.target)
		hook.Call("AdmGod", GAMEMODE, args.target, pl)
	else
		args.target:GodDisable()
		ba.notify_staff(term.Get('AdminUGodPlayer'), pl, args.target)
		hook.Call("AdmUnGod", GAMEMODE, args.target, pl)
	end
	args.target:SetNWBool('god', not (args.target:GetNWBool('god') or false))
end)
:AddParam('player_entity', 'target')
:SetFlag('s')
:SetHelp('Выдает/Убирает godmode')
:SetIcon('icon16/emoticon_grin.png')
:AddAlias('god')

ba.cmd.Create('afk', function(pl, args)
	if args.target:IsAFK() then
		ba.notify_err(pl, 'Игрок АФК уже - #', ba.str.FormatTime(args.target:AFKTime()))
	else
		ba.notify_err(pl, 'Последняя активность - # назад.', ba.str.FormatTime(args.target:AFKTime()))
	end
	hook.Call('AdmAfkCheck', GAMEMODE, args.target, pl)
end)
:AddParam('player_entity', 'target')
:SetFlag('m')
:SetHelp('Проверка на АФК')
:SetIcon('icon16/hourglass.png')

ba.cmd.Create('resfood', function(pl, args)
		ba.notify(args.target, term.Get('Adminunresfoodyou'), pl)
		ba.notify_staff(term.Get('AdminunFoodPlayer'), pl, args.target)
		--hook.Call("AdmResFood", GAMEMODE, args.target, pl)
	args.target:HFM_SetHunger(100)
	--args.target:SetHunger(100)
	args.target:SetHealth(100)
	args.target:SetArmor(100)
end)
:AddParam('player_entity', 'target')
:SetFlag('s')
:SetHelp('Устанавливает броню, сытость, здоровье на 100\'%')
:SetIcon('icon16/thumb_up.png')
:AddAlias('resfood')

ba.cmd.Create('setfood', function(pl, args)
    if !isnumber(tonumber(args.amount)) then return end
	if tonumber(args.amount) <= 0 or tonumber(args.amount) > 100 and not pl:HasAccess('*') then
	    ba.notify_err(pl, term.Get('nopehp'))
	return
	end
	args.target:HFM_SetHunger(tonumber(args.amount))
	ba.notify(pl, term.Get('AdminSetYourFood'), args.target, args.amount)
	ba.notify_staff(term.Get('AdminSetFood'), pl, args.target, args.amount)
	hook.Call("AdmSetFood", GAMEMODE, args.target, pl, args.amount)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'amount')
:SetFlag('s')
:SetHelp('Устанавливает уровень сытости')
:SetIcon('icon16/add.png')
:AddAlias('setfood')

ba.cmd.Create('Go', function(pl, args)
	local ent = pl:GetEyeTrace().Entity
	if IsValid(ent) and (ent:CPPIGetOwner() or ent.ItemOwner) then
		ba.notify(pl, term.Get('EntityOwnedBy'), (ent:CPPIGetOwner() or ent.ItemOwner))
	else
		ba.notify_err(pl, term.Get('EntityNoOwner'))
	end
end)
:SetFlag('U')
:SetIcon('icon16/application_form_magnify.png')
:SetHelp('Показывает владельца объекта')

ba.cmd.Create('cid')
:RunOnClient(function(args)
local ent = LocalPlayer():GetEyeTrace().Entity
        if !ent:IsPlayer() then return end
		if (IsValid(ent) or ent:IsPlayer() )then 
		LocalPlayer():ChatPrint('SteamID скопирован — '..ent:Nick()..' ('..ent:SteamID()..')')
		SetClipboardText(ent:SteamID())
		end
 
end)
:SetFlag('u')
:SetHelp('copy steamid')

ba.cmd.Create('Unown', function(pl, args)
	local ent = pl:GetEyeTrace().Entity
	local held = IsValid(ent) and ent:IsDoor() and ent:GetNetVar('DoorData')
	if istable(held) and held.Away then -- [FastRP] дверь вышедшего (rp.Grace): уведомлять некого
		ent:DoorUnOwn()
	elseif IsValid(ent) and ent:IsDoor() and ent:DoorGetOwner() then
		ba.notify(ent:DoorGetOwner(), term.Get('AdminUnownedYourDoor'), pl)
		ba.notify_staff(term.Get('AdminUnownedPlayerDoor'), pl, ent:DoorGetOwner())
		hook.Call("AdmUnOwnDoor", GAMEMODE, pl, ent:DoorGetOwner() or pl)
		ent:DoorUnOwn()

		
	else
		ba.notify_err(pl, term.Get('CannotUnown'))
	end
end)
:SetFlag('H')
:SetIcon('icon16/delete.png')
:SetHelp('Удаляет владельца двери')

ba.cmd.Create('uncuff', function(pl, args)
	if args.target:GetNWBool("isHandcuffed") == true then
		ba.notify(args.target, term.Get('AdminCuffYou'), pl)
		ba.notify_staff(term.Get('AdminCuffPlayer'), pl, args.target)
		args.target:UnHandCuff()
		hook.Call("AdmUnCuff", GAMEMODE, args.target, pl)
	else
		ba.notify_err(pl, term.Get('PlayerNotCuff'), args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('m')
:SetHelp('Снимает наручники')
:SetIcon('icon16/lock_break.png')
:AddAlias('uncuff')

ba.cmd.Create('cuff', function(pl, args)
	if args.target:GetNWBool("HandCuffed") == false then
		ba.notify(args.target, term.Get('AdmCuffYou'), pl)
		ba.notify_staff(term.Get('AdmCuffPlayer'), pl, args.target)
		args.target:HandCuff()
		hook.Call("AdmCuff", GAMEMODE, args.target, pl)
	else
		ba.notify_err(pl, term.Get('PlayerCuff'), args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('m')
:SetHelp('Надевает наручники')
:SetIcon('icon16/lock_add.png')
:AddAlias('cuff')

ba.cmd.Create('Setjob', function(pl, args)
	for k, v in ipairs(rp.teams) do
		if string.find(v.name:lower(), args.name:lower()) then
		    if !rp.data.IsLoaded(args.target) then ba.notify_err(pl, "Игрок не загрузился.") return end
			if args.target:IsBanned() then ba.notify_err(pl, "Игрок забанен.") return end
			ba.notify(args.target, term.Get('AdminChangedYourJob'), pl, v.name)
			ba.notify_staff(term.Get('AdminChangedPlayerJob'), pl, args.target, v.name)
			hook.Call("AdmSetJob", GAMEMODE, args.target, pl, v.name) -- тут тоже посмотри взятие профы хуком, то или нет
			if not args.target:Alive() then
				args.target:Spawn()
			end
			args.target:ChangeTeam(k, true)
			--args.target:SetTeam(k)
			args.target:Spawn()
			return
		end
	end
	ba.notify_err(pl, term.Get('JobNotFound'), args.name)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'name')
:SetFlag('A')
:SetHelp('Устанавливает профессию')
:SetIcon('icon16/user_go.png')

ba.cmd.Create('Force Want', function(pl, args)
	if !args.target:IsWanted() then
		ba.notify(args.target, term.Get('AdminwantedYou'), pl)
		ba.notify_staff(term.Get('AdminwantedPlayer'), pl, args.target)
		args.target:Wanted(pl, "test")
	else
		ba.notify_err(pl, term.Get('PlayerWanted'), args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('*')
:SetHelp('Устанавливает розыск')
:SetIcon('icon16/thumb_up.png')
:AddAlias('fwant')

ba.cmd.Create('forceunwant', function(pl, args)
	if args.target:IsWanted() then
		ba.notify(args.target, term.Get('AdminUnwantedYou'), pl)
		ba.notify_staff(term.Get('AdminUnwantedPlayer'), pl, args.target)
		args.target:UnWanted(pl, false)
		hook.Call("AdmUnWant", GAMEMODE, args.target, pl)
	else
		ba.notify_err(pl, term.Get('PlayerNotWanted'), args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('m')
:SetHelp('Снимает розыск')
:SetIcon('icon16/page_delete.png')
:AddAlias('unwant')

ba.cmd.Create('forceunarrest', function(pl, args)
	if args.target:IsArrested() then
		ba.notify(args.target, term.Get('AdminUnarrestedYou'), pl)
		ba.notify_staff(term.Get('AdminUnarrestedPlayer'), pl, args.target)
		args.target:UnArrest(pl, false)
		hook.Call("AdmUnArrest", GAMEMODE, args.target, pl)
	else
		ba.notify_err(pl, term.Get('PlayerNotArrested'), args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('m')
:SetHelp('Снимает арест')
:SetIcon('icon16/page_delete.png')
:AddAlias('unarrest')

ba.cmd.Create('forcearrest', function(pl, args)
	if !args.target:IsArrested() then
		ba.notify(args.target, term.Get('AdminArrestedYou'), pl)
		ba.notify_staff(term.Get('AdminArrestedPlayer'), pl, args.target)
		args.target:Arrest(actor, "test")
		hook.Call("AdmArrest", GAMEMODE, args.target, pl)
	else
		ba.notify_err(pl, term.Get('PlayerNotArrested'), args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('m')
:SetHelp('Арестовывает')
:SetIcon('icon16/page_add.png')
:AddAlias('arrest')

ba.cmd.Create('forceunwarrant', function(pl, args)
	if args.target:IsWarranted() then
		ba.notify(args.target, term.Get('AdminUnwarrantedYou'), pl)
		ba.notify_staff(term.Get('AdminUnwarrantedPlayer'), pl, args.target)
		args.target:UnWarrant(pl)
		hook.Call("AdmUnWarrant", GAMEMODE, args.target, pl)
	else
		ba.notify_err(pl, term.Get('PlayerNotWarranted'), args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('A')
:SetHelp('Отменяет ордер')
:SetIcon('icon16/page_delete.png')
:AddAlias('unwarrant')

ba.cmd.Create('Freeze Props', function(pl, args)
	if IsValid(args.target) then
		ba.notify_staff(term.Get('AdminFrozePlayersProps'), pl, args.target)
		hook.Call("AdmFreezePropsPlayer1", GAMEMODE, args.target, pl)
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
		hook.Call("AdmFreezeProps", GAMEMODE, pl)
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
:SetFlag('z')
:SetHelp('Замораживает все пропы/пропы игрока')
:SetIcon('icon16/page_world.png')

ba.cmd.Create('Deny Vote', function(pl, args)
	if (not rp.VoteExists(args.target)) then
		ba.notify_err(pl, term.Get('PlayerVoteInvalid'), args.target)
	else
		GAMEMODE.vote.DestroyVotesWithEnt(args.target)
		ba.notify_staff(term.Get('AdminDeniedVote'), pl, args.target)
		hook.Call("AdmDenyVote", GAMEMODE, args.target, pl)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('x')
:SetHelp('Отменяет голосование на увольнение')
:SetIcon('icon16/plugin_disabled.png')

ba.cmd.Create('Deny Team Vote', function(pl, args)
	if (!rp.teamVote.Votes[args.target]) then
		ba.notify_err(pl, term.Get('PlayerVoteInvalid'), args.target)
	else
		rp.teamVote.Votes[args.target] = nil
		for k, v in ipairs(rp.teams) do
			if (v.name == args.target) then
				v.CurVote = nil
			end
		end
		ba.notify_staff(term.Get('AdminDeniedTeamVote'), pl, args.target)
		hook.Call("AdmDenyTeamVote", GAMEMODE, args.target, pl)
	end
end)
:AddParam('string', 'target')
:SetFlag('H')
:SetHelp('Отменяет голосование на профессию')
:SetIcon('icon16/plugin_disabled.png')

ba.cmd.Create('Start Event', function(pl, args)
	local event = string.lower(args.event)
	if (rp.Events[event] == nil) then
		ba.notify_err(pl, term.Get('EventInvalid'), event)
	else
		rp.StartEvent(event, args.time)
		ba.notify_all(term.Get('AdminStartedEvent'), pl, event, args.raw.time)
	end
end)
:AddParam('string', 'event')
:AddParam('time', 'time')
:SetFlag('*')
:SetHelp('Начинает ивент')


ba.cmd.Create('Add Money', function(pl, args)
	args.target:AddMoney(tonumber(args.amount))
	ba.notify(args.target, term.Get('AdminAddedYourMoney'), pl, args.amount)
	ba.notify(pl, term.Get('AdminAddedMoney'), args.amount, args.target)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'amount')
:SetFlag('*')
:SetHelp('Добавляет деньги игроку')
:SetIcon('icon16/coins_add.png')

ba.cmd.Create('Set Armor', function(pl, args)
    if !isnumber(tonumber(args.amount)) then return end 
	if tonumber(args.amount) <= 0 and not pl:HasAccess('*') then
	    ba.notify_err(pl, term.Get('nopehp'))
	return
	end
	args.target:SetArmor(tonumber(args.amount))
	ba.notify(pl, term.Get('AdminSetYourArmor'), args.target, args.amount)
	ba.notify_staff(term.Get('AdminSetArmor'), pl, args.target, args.amount)
	hook.Call("AdmArmSet", GAMEMODE, args.target, pl, args.amount)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'amount')
:SetFlag('a')
:SetHelp('Устанавливает броню')
:SetIcon('icon16/pencil_add.png')
:AddAlias('setarm')

--local setHealth = ENTITY._SetHealth or ENTITY.SetHealth
ba.cmd.Create('Set hp', function(pl, args)
    if !isnumber(tonumber(args.amount)) then return end
    if tonumber(args.amount) <= 0 and not pl:HasAccess('*') then
	    ba.notify_err(pl, term.Get('nopehp'))
	return
	end

	args.target:SetHealth(tonumber(args.amount))
	ba.notify(pl, term.Get('AdminSetYourHealth'), pl, args.amount)
	ba.notify_staff(term.Get('AdminSetHealth'), pl, args.target, args.amount)
	hook.Call("AdmHpSet", GAMEMODE, args.target, pl, args.amount)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'amount')
:SetFlag('a')
:SetHelp('Устанавливает здоровье')
:SetIcon('icon16/pill_add.png')


ba.cmd.Create('Add Credits', function(pl, args)
	if isplayer(args.target) then
		args.target:AddCredits(args.amount, 'Given by ' .. pl:NameID(), function()
			ba.notify(args.target, term.Get('AdminAddedYourCredits'), pl, args.amount)
		end)
	else
		rp.data.AddCredits(ba.InfoTo32(args.target), tonumber(args.amount), 'Given by ' .. pl:NameID())
	end
	ba.notify(pl, term.Get('AdminAddedCredits'), args.target, args.amount)
end)
:AddParam('player_steamid', 'target')
:AddParam('string', 'amount')
:SetFlag('*')
:SetHelp('Добавляет донат-поинты')
:SetIcon('icon16/coins_add.png')

term.Add('rsethp', '# установил hp в радиусе — # на #\'%.')
term.Add('rsetarm', '# установил armor в радиусе — # на #\'%.')

ba.cmd.Create('rsethp', function(pl, args)	
	if (!isnumber(tonumber(args.amount))) then 
		ba.notify_err(pl, "Используйте в аргументах только числа.")
		return 
	end

	if tonumber(args.amount1) <= 0 and not pl:HasAccess('*') then
	    ba.notify_err(pl, "Nope.")
		return
	end

	if tonumber(args.amount) > 1500 and not pl:HasAccess('*') then
	    ba.notify_err(pl, "Nope.")
		return
	end

	for k, ent in ipairs(ents.FindInSphere(pl:GetPos(), args.amount)) do
		if (IsValid(ent) and ent:IsPlayer()) and not (pl == ent) then
			ent:SetHealth((tonumber(args.amount1)))
		end
	end
	ba.notify_staff(term.Get('rsethp'), pl, args.amount, args.amount1)
	hook.Call('AdmRSetHP', GAMEMODE, pl, args.amount, args.amount1)
end)
:AddParam('string', 'amount')
:AddParam('string', 'amount1')
:SetFlag('z')
:SetIcon('icon16/cd_add.png')
:SetHelp('Установить HP вA радиусе')

ba.cmd.Create('rsetarm', function(pl, args)	
	if (!isnumber(tonumber(args.amount))) then 
		ba.notify_err(pl, "Используйте в аргументах только числа.")
		return 
	end

	if tonumber(args.amount1) <= 0 and not pl:HasAccess('*') then
	    ba.notify_err(pl, "Nope.")
		return
	end

	if tonumber(args.amount) > 1500 and not pl:HasAccess('*') then
	    ba.notify_err(pl, "Nope.")
		return
	end

	for k, ent in ipairs(ents.FindInSphere(pl:GetPos(), args.amount)) do
		if (IsValid(ent) and ent:IsPlayer()) and not (pl == ent) then
			ent:SetArmor((tonumber(args.amount1)))
		end
	end
	ba.notify_staff(term.Get('rsetarm'), pl, args.amount, args.amount1)
	hook.Call('AdmRSetARM', GAMEMODE, pl, args.amount, args.amount1)
end)
:AddParam('string', 'amount')
:AddParam('string', 'amount1')
:SetFlag('z')
:SetIcon('icon16/cd_add.png')
:SetHelp('Установить ARMOR в радиусе')

ba.cmd.Create('remprops', function(pl)
	for _, v in ipairs(ents.GetAll()) do
		if (v:CPPIGetOwner() == pl) then
			v:Remove()
		end
	end
	ba.notify(pl, "Вы удалили все пропы и энтити.")
end)
:SetFlag('j')
:SetIcon('icon16/world_delete.png')
:SetHelp('Удалить все пропы и энтити')
:AddAlias('rempr')

ba.cmd.Create('removestuff', function(pl)
	for _, v in ipairs(ents.GetAll()) do
		if (v:CPPIGetOwner() == pl) and (v:GetClass() == 'item_battery' or v:GetClass() == 'item_healthvial' or v:GetClass() == 'item_rpg_round') then
			v:Remove()
		end
	end
	ba.notify(pl, "Вы удалили энтити: броня, аптечка, снаряд RPG.")
end)
:SetFlag('j')
:SetIcon('icon16/world_delete.png')
:SetHelp('Удалить броню, аптечку, снаряд RPG')
:AddAlias('rems')


