-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/logs/loghooks_sh.lua
local term = ba.logs.Term

-- Damage
local damageLogs = {}

ba.logs.AddTerm('Damage', '#(#) нанес # урона #(#) с # # раз # секунд назад', {
	'Никнейм атакующего',
	'SteamID атакующего',
	[4] = 'Ник',
	[5] = 'SteamID',
})

local dmgLog = ba.logs.Create 'Урон'
	dmgLog:Hook('EntityTakeDamage', function(self, ent, dmginfo)
		local attacker = dmginfo:GetAttacker()

		if ent:IsPlayer() and attacker:IsPlayer() and (not ent:IsBanned()) then
			local wep 		= attacker:GetActiveWeapon()
			local wepClass 	= IsValid(wep) and wep:GetClass() or 'unknown'

			local key = ent:SteamID() .. attacker:SteamID() .. wepClass

			local tab = damageLogs[key] or {
				FirstDamage 	= CurTime(),
				PlayerName 		= ent:Name(),
				PlayerSteamID 	= ent:SteamID(),
				AttackerName 	= attacker:Name(),
				AttackerSteamID = attacker:SteamID(),
				Weapon  		= wepClass,
				Damage 			= 0,
				Times			= 0,
			}

			tab.LastDamage	= CurTime()
			tab.Damage 		= tab.Damage + math.Round(dmginfo:GetDamage(), 0)
			tab.Times 		= tab.Times + 1

			damageLogs[key] = tab
		end
	end)

if SERVER then
	timer.Create('ba.logs.PushDamageLogs', 1, 0, function()
		for k, v in pairs(damageLogs) do
			if ((CurTime() - v.LastDamage) > 2) then
				dmgLog:Log(term('Damage'), v.AttackerName, v.AttackerSteamID, v.Damage, v.PlayerName, v.PlayerSteamID, v.Weapon, v.Times, math.Round(CurTime() - v.FirstDamage, 2))
				-- [GMRP] 11.12.2026: урон пишется не через PlayerLog, поэтому в базу логов кладём отдельно
				if DEDRUSS and DEDRUSS.Logs and DEDRUSS.Logs.Raw then
					local ok, err = pcall(DEDRUSS.Logs.Raw, util.SteamIDTo64(v.AttackerSteamID), 'Damage', {v.AttackerName, v.AttackerSteamID, v.Damage, v.PlayerName, v.PlayerSteamID, v.Weapon, v.Times, math.Round(CurTime() - v.FirstDamage, 2)})
					if not ok then ErrorNoHalt('[logs_web] damage: ' .. tostring(err) .. '\n') end
				end
				damageLogs[k] = nil
			end
		end
	end)
end


-- Props
ba.logs.AddTerm('Prop', '#(#) создал #', {
	'Ник',
	'SteamID',
})

ba.logs.Create 'Пропы'
	:SetColor(Color(50,175,255))
	:Hook('PlayerSpawnProp', function(self, pl, mdl)
		if (not pl:IsBanned()) and (not pl.SpawningDupeProp) then 
			self:PlayerLog(pl, term('Prop'), pl:Name(), pl:SteamID(), mdl)
		end
	end)

-- Dupes
ba.logs.AddTerm('Dupe', '#(#) заспавнил дубликат с # энтити', {
	'Ник иницатора',
	'SteamID',
})

ba.logs.Create 'Дубликаты'
	:SetColor(Color(153,102,255))
	:Hook('PlayerSpawnDupe', function(self, pl, file, ents)
		self:PlayerLog(pl, term('Dupe'), pl:Name(), pl:SteamID(), #ents)
	end)

-- Tools

ba.logs.AddTerm('Tool', '#(#) использовал тул на #, владелец #(#). Инструмент "#"', {
	'Имя',
	'SteamID',
	[4] = 'Имя владельца',
	[5] = 'SteamID владельца',
})

ba.logs.Create 'Тулы'
	:Hook('PlayerToolEntity', function(self, pl, ent, tool)
		if IsValid(ent) then
			if IsValid(ent:CPPIGetOwner()) then
				self:PlayerLog(pl, term('Tool'), pl:Name(), pl:SteamID(), ent:GetClass(), ent:CPPIGetOwner():Name(), ent:CPPIGetOwner():SteamID(), tool)
			else
				self:PlayerLog(pl, term('Tool'), pl:Name(), pl:SteamID(), ent:GetClass(), 'Unknown', 'STEAM:0:0', tool)
			end
		end
	end)


-- Physgun
ba.logs.AddTerm('Physgun', '#(#) зафизганил #, принадлежащий #(#)', {
	'Ник иницатора',
	'SteamID',
	[4] = 'Ник владельца',
	[5] = 'SteamID владельца',
})

ba.logs.AddTerm('Physgunp', '#(#) взял физганом #(#)', {
	'Ник иницатора',
	'SteamID',
	[4] = 'Ник владельца',
	[5] = 'SteamID владельца',
})
ba.logs.Create('Физ-Ган', false)
	:Hook('PlayerPhysgunEntity', function(self, pl, ent)
		if IsValid(ent:CPPIGetOwner()) then
			self:PlayerLog(pl, term('Physgun'), pl:Name(), pl:SteamID(), ent:GetClass(), ent:CPPIGetOwner():Name(), ent:CPPIGetOwner():SteamID(), tool)
		else
			self:PlayerLog(pl, term('Physgunp'), pl:Name(), pl:SteamID(), ent:Nick(), ent:SteamID(), tool)
		end
	end)


-- Actions
ba.logs.AddTerm('RunRPCommand', '#(#) использовал команду # #', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('Rungame', '#(#) использовал игру # результат #', {
	'Ник',
	'SteamID',
})

local function stingify(v)
	if isplayer(v) and IsValid(v) then
		return v:Name()
	end
	return tostring(v)
end

local function concatargs(args)
	local str
	for k, v in pairs(args) do
		str =  (str and (str .. ', ') or ', ') .. stingify(v)
	end
	return str or ''
end

local badcmds = {
	['weaponcolor'] = true,
	['model'] = true,
	['roll'] = true,
	['dice'] = true,
	['cards'] = true,
	['coins'] = true,
	['playercolor'] = true
}
ba.logs.Create 'РП команды'
	:Hook('cmd.OnCommandRun', function(self, pl, cmdobj, args)
		if (cmdobj:GetConCommand() == 'rp') and (not badcmds[cmdobj:GetName()]) then
			self:PlayerLog(pl, term('RunRPCommand'), pl:Name(), pl:SteamID(), cmdobj:GetName(), concatargs(args))
		end
	end)
	
	
ba.logs.Create 'РП игры'
	:Hook('rpusedgame', function(self, pl, cmdobj, args)
			self:PlayerLog(pl, term('Rungame'), pl:Name(), pl:SteamID(), cmdobj, args)
	end)
	

-- Transactions
ba.logs.AddTerm('DropMoney', '#(#) выбросил $# (осталось: $#)', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('DropMoneybox', '#(#) подобрал с коробки $# (осталось: $#)', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('WinRulet', '#(#) победил в рулетке $# (осталось: $#)', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('luseRulet', '#(#) проиграл в рулетке $# (осталось: $#)', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('kioskbuy', '#(#) купил в киоске #(#) предмет # в количестве #  за $# (осталось: $#)', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('addkiosk', '#(#)  выставил на продажу # в количестве #  за  $#  (осталось: $#)', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('remkioskitem', '#(#) убрал с продажи # в количестве #', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('PickupMoney', '#(#) подобрал $# (осталось: $#)', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('PickupMonebox', '#(#)  положил  $# в коробку  #(#) (осталось: $#)', {
	'Ник',
	'SteamID',
})
-- ba.logs.AddTerm('DropCheck', '#(#) выписал чек #(#) на $# (осталось: $#)', {
-- 	'Ник',
-- 	'SteamID',
-- 	'Ник цели',
-- 	'SteamID цели'
-- })
-- ba.logs.AddTerm('PickupCheck', '#(#) подобрал чек #(#) на $# (осталось: $#)', {
-- 	'Ник',
-- 	'SteamID',
-- 	'Giver Name',
-- 	'Giver SteamID'
-- })
-- ba.logs.AddTerm('VoideCheck', '#(#) разорвал чек #(#) на $# (осталось: $#)', {
-- 	'Ник',
-- 	'SteamID',
-- 	'Ник цели',
-- 	'SteamID цели'
-- })

ba.logs.AddTerm('robbery', '#(#) ограбил #(#) на $# (осталось: $#)', {
	'Ник иницатора',
	'SteamID',
	'Ник цели',
	'SteamID цели'
})
ba.logs.AddTerm('BuyItem', '#(#) купил # за $# (осталось: $#)', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('GiveMoney', '#(#) дал $# to #(#) (осталось: $# и $#)', {
	'Ник иницатора',
	'SteamID',
	[4] = 'Ник цели',
	[5] = 'SteamID цели'
})

ba.logs.Create 'История денег'
	:Hook('PlayerDropRPMoney', function(self, pl, amt, newcash)
		self:PlayerLog(pl, term('DropMoney'), pl:Name(), pl:SteamID(), amt, newcash)
	end)
	:Hook('usemoneybox', function(self, pl, amt, newcash)
		self:PlayerLog(pl, term('DropMoneybox'), pl:Name(), pl:SteamID(), amt, newcash)
	end)
	:Hook('winruletgame', function(self, pl, amt, newcash)
		self:PlayerLog(pl, term('WinRulet'), pl:Name(), pl:SteamID(), amt, newcash)
	end)
	:Hook('luseruletgame', function(self, pl, amt, newcash)
		self:PlayerLog(pl, term('luseRulet'), pl:Name(), pl:SteamID(), amt, newcash)
	end)
	:Hook('PlayerPickupRPMoney', function(self, pl, amt, newcash)
		self:PlayerLog(pl, term('PickupMoney'), pl:Name(), pl:SteamID(), amt, newcash)
	end)
	:Hook('PlayerPickupRPMoneybox', function(self, pl, amt, target, newcash)
		self:PlayerLog(pl, term('PickupMonebox'), pl:Name(), pl:SteamID(), amt, target:Name(), target:SteamID(), newcash)
	end)
	:Hook('PlayerBuyKiosk', function(self, pl, target, item, count, amt, newcash)
		self:PlayerLog(pl, term('kioskbuy'), pl:Name(), pl:SteamID(), target:Name(), target:SteamID(), item, count, amt, newcash)
	end)
	:Hook('PlayerAddKiosk', function(self, pl, item, count, amt, newcash)
		self:PlayerLog(pl, term('addkiosk'), pl:Name(), pl:SteamID(), item, count, amt, newcash)
	end)
	:Hook('PlayerRemKiosk', function(self, pl, item, count)
		self:PlayerLog(pl, term('remkioskitem'), pl:Name(), pl:SteamID(), item, count)
	end)
	-- :Hook('PlayerDropRPCheck', function(self, pl, topl, amt, newcash)
	-- 	self:PlayerLog(pl, term('DropCheck'), pl:Name(), pl:SteamID(), topl:Name(), topl:SteamID(), amt, newcash)
	-- end)
	-- :Hook('PlayerPickupRPCheck', function(self, pl, frompl, amt, newcash)
	-- 	self:PlayerLog(pl, term('PickupCheck'), pl:Name(), pl:SteamID(), frompl:Name(), frompl:SteamID(), amt, newcash)
	-- end)
	-- :Hook('PlayerVoidedRPCheck', function(self, pl, topl, amt, newcash)
	-- 	self:PlayerLog(pl, term('VoideCheck'), pl:Name(), pl:SteamID(), topl:Name(), topl:SteamID(), amt, newcash)
	-- end)
	:Hook('roblog', function(self, pl, topl, amt, newcash)
		self:PlayerLog(pl, term('robbery'), pl:Name(), pl:SteamID(), topl:Name(), topl:SteamID(), amt, newcash)
	end)
	:Hook('PlayerBoughtItem', function(self, pl, item, amt, newcash)
		self:PlayerLog(pl, term('BuyItem'), pl:Name(), pl:SteamID(), item, amt, newcash)
	end)
	:Hook('PlayerGaveMoney', function(self, pl, pl2, amt, newcash, newcash2)
		self:PlayerLog({pl, pl2}, term('GiveMoney'), pl:Name(), pl:SteamID(), amt, pl2:Name(), pl2:SteamID(), newcash, newcash2)
	end)


-- Police
ba.logs.AddTerm('Warranted', '#(#) запросил ордер на #(#) за #', {
	'Ник офицера',
	'SteamID офицера',
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('UnWarranted', '#(#) убрал ордер на #(#)', {
	'Ник офицера',
	'SteamID офицера',
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('Wanted', '#(#) подал в розыск #(#) за #', {
	'Ник офицера',
	'SteamID офицера',
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('UnWanted', '#(#) убрал розыск с #(#)', {
	'Ник офицера',
	'SteamID офицера',
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('Arrested', '#(#) посадил в тюрьму #(#)', {
	'Ник офицера',
	'SteamID офицера',
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('UnArrested', '#(#) выпустил из тюрьмы #(#)', {
	'Ник офицера',
	'SteamID офицера',
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('Stunned', '#(#) ударил демократизатором #(#)', {
	'Ник иницатора',
	'SteamID',
	'Ник цели',
	'SteamID цели'
})

	ba.logs.AddTerm('PlayerCheckWep_term', '#(#) проверил оружие у #(#)', {
		'Ник',
		'SteamID',
	})


ba.logs.AddTerm('taser_term', '#(#) использовал тазер на  #(#)', {
		'Ник',
		'SteamID',
	})
	ba.logs.AddTerm('PlayerHandCuff_term', '#(#) надел наручники на  #(#)', {
		'Ник',
		'SteamID',
	})
	ba.logs.AddTerm('PlayerUnHandCuff_term', '#(#) снял наручники с #(#)', {
		'Ник',
		'SteamID',
	})

ba.logs.AddTerm('callcp', '#(#) вызвал полицию по причине #', {
	'Ник',
	'SteamID',
})	
	



ba.logs.Create 'Полиция'
	:SetColor(Color(20,0,255))
	:Hook('PlayerWarranted', function(self, pl, actor, reason)
		if IsValid(actor) then
			self:PlayerLog({pl, actor}, term('Warranted'), actor:Name(), actor:SteamID(), pl:Name(), pl:SteamID(), reason)
		end
	end)
	:Hook('callcpl', function(self, pl, reason)
		if IsValid(pl) then
			self:PlayerLog({pl}, term('callcp'), pl:Name(), pl:SteamID(), reason)
		end
	end)
	:Hook('PlayerUnWarranted', function(self, pl, actor)
		if IsValid(actor) then
			self:PlayerLog({pl, actor}, term('UnWarranted'), actor:Name(), actor:SteamID(), pl:Name(), pl:SteamID())
		end
	end)
	:Hook('PlayerWanted', function(self, pl, actor, reason)
		if IsValid(actor) then
			self:PlayerLog({pl, actor}, term('Wanted'), actor:Name(), actor:SteamID(), pl:Name(), pl:SteamID(), reason)
		end
	end)
	:Hook('PlayerUnWanted', function(self, pl, actor, reason)
		if IsValid(actor) then
			self:PlayerLog({pl, actor}, term('UnWanted'), actor:Name(), actor:SteamID(), pl:Name(), pl:SteamID())
		end
	end)
	:Hook('PlayerArrested', function(self, pl, actor, reason)
		if IsValid(actor) then
			self:PlayerLog({pl, actor}, term('Arrested'), actor:Name(), actor:SteamID(), pl:Name(), pl:SteamID())
		end
	end)
	:Hook('PlayerUnArrested', function(self, pl, actor, reason)
		if IsValid(actor) then
			self:PlayerLog({pl, actor}, term('UnArrested'), actor:Name(), actor:SteamID(), pl:Name(), pl:SteamID())
		end
	end)
	:Hook('PlayerCheckWep', function(self, pl, target)
	if IsValid(pl) and IsValid(target) then
			self:PlayerLog(pl, term('PlayerCheckWep_term'), pl:Name(), pl:SteamID(),target:Name(), target:SteamID() )
		end
	end)
	:Hook('PlayerHandCuff', function(self, pl, target)
	     if IsValid(pl) and IsValid(target) then
			self:PlayerLog(pl, term('PlayerHandCuff_term'), pl:Name(), pl:SteamID(),target:Name(), target:SteamID() )
			end
		end)
	:Hook('taseruser', function(self, pl, target)
	     if IsValid(pl) and IsValid(target) then
			self:PlayerLog(pl, term('taser_term'), pl:Name(), pl:SteamID(),target:Name(), target:SteamID() )
			end
		end)
	:Hook('PlayerUnHandCuff', function(self, pl, target)
	if IsValid(pl) and IsValid(target) then
		self:PlayerLog(pl, term('PlayerUnHandCuff_term'), pl:Name(), pl:SteamID(),target:Name(), target:SteamID() )
		end
	end)
	:Hook('PlayerStunPlayer', function(self, pl, target)
		if IsValid(pl) and IsValid(target) then
			self:PlayerLog({pl, target}, term('Stunned'), pl:Name(), pl:SteamID(), target:Name(), target:SteamID())
		end
	end)
	


-- Mayor
ba.logs.AddTerm('StartLotto', '#(#) начал лотерею', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('StartLockdown', '#(#) начал комендантский час (Причина: #)', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('EndLockdown', '#(#) отменил комендантский час', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('ChangeLaws', '#(#) изменил законы города', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('killrobery', '#(#) убил грабителя казны  #(#)', {
	'Убийца Ник',
	'Убийца SteamID',
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('startrobmayor', '#(#) начал грабить казну города', {
	'Ник',
	'SteamID',
})

ba.logs.AddTerm('finishrob', '#(#) успешно ограбил казну города', {
	'Ник',
	'SteamID',
})
	

	

	
ba.logs.Create 'Глава города'
	:SetColor(Color(200,0,0))
	:Hook('lotteryStarted', function(self, pl)
		self:PlayerLog(pl, term('StartLotto'), pl:Name(), pl:SteamID())
	end)
	:Hook('LockdownStarted', function(self, pl, reason)
		self:PlayerLog(pl, term('StartLockdown'), pl:Name(), pl:SteamID(), reason)
	end)
	:Hook('LockdownEnded', function(self, pl)
		self:PlayerLog(pl, term('EndLockdown'), pl:Name(), pl:SteamID())
	end)
	:Hook('mayorSetLaws', function(self, pl)
		self:PlayerLog(pl, term('ChangeLaws'), pl:Name(), pl:SteamID())
	end)
	:Hook('mayorResetLaws', function(self, pl)
		if IsValid(pl) then
			self:PlayerLog(pl, term('ChangeLaws'), pl:Name(), pl:SteamID())
		end
	end)

  	:Hook('playerkillmyorrobery', function(self, pl, target)
		self:PlayerLog({pl, target}, term('killrobery'), pl:Name(), pl:SteamID(), target:Name(), target:SteamID())
	end)
	:Hook('startrobmayor', function(self, pl)
		if IsValid(pl) then
			self:PlayerLog(pl, term('startrobmayor'), pl:Name(), pl:SteamID())
		end
	end)
    :Hook('finishrobmayor', function(self, pl)
		if IsValid(pl) then
			self:PlayerLog(pl, term('finishrob'), pl:Name(), pl:SteamID())
		end
	end)

-- Hit logs
ba.logs.AddTerm('PlayerRequestHit', '#(#) заказал #(#)', {
	'Requester Name',
	'Requester SteamID',
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('CompleteHit', '#(#) выполнил заказ на #(#)', {
	'Hitman Name',
	'Hitman SteamID',
	'Ник',
	'SteamID',
})

ba.logs.Create 'Заказы'
	:SetColor(Color(204,204,0))
	:Hook('playerRequestedHit', function(self, pl, target)
		self:PlayerLog({pl, target}, term('PlayerRequestHit'), pl:Name(), pl:SteamID(), target:Name(), target:SteamID())
	end)
	:Hook('playerCompletedHit', function(self, pl, target)
		self:PlayerLog({pl, target}, term('CompleteHit'), pl:Name(), pl:SteamID(), target:Name(), target:SteamID())
	end)


-- RP
ba.logs.AddTerm('ChangeName', '#(#) изменил ник на "#"', {
	'Ник',
	'SteamID',
})



ba.logs.AddTerm('DemotePlayer', '#(#) начал увольнять #(#) за "#"', {
	'Demoter Name',
	'Demoter SteamID',
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('Chnage', '#(#) сменил работу на # с #', {
	'Ник',
	'SteamID',
})

ba.logs.Create 'Ролеплей'
	:SetColor(Color(100,50,20))
	:Hook('playerChangedRPName', function(self, pl, newname)
		self:PlayerLog(pl, term('ChangeName'), pl:Name(), pl:SteamID(), newname)
	end)
	:Hook('playerDemotePlayer', function(self,  pl, target, reason)
		self:PlayerLog({pl, target}, term('DemotePlayer'), pl:Name(), pl:SteamID(), target:Name(), target:SteamID(), reason)
	end)
	:Hook('OnPlayerChangedTeam', function(self, pl, oldt, newt)
		self:PlayerLog(pl, term('Chnage'), pl:Name(), pl:SteamID(), team.GetName(newt), team.GetName(oldt))
	end)



	








	


-- NLR
ba.logs.AddTerm('EnterNLR', '#(#) зашел в нлр зону с остатком # секунд', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('ExitNLR', '#(#) вышел из нлр зоны с остатком # секунд', {
	'Ник',
	'SteamID',
})

ba.logs.Create 'НЛР'
	:SetColor(Color(255,100,0))
	:Hook('PlayerEnterNLRZone', function(self, pl, time)
		self:PlayerLog(pl, term('EnterNLR'), pl:Name(), pl:SteamID(), math.Round(time, 0))
	end)
	:Hook('PlayerLeaveNLRZone', function(self, pl, time)
		self:PlayerLog(pl, term('ExitNLR'), pl:Name(), pl:SteamID(), math.Round(time, 0))
	end)


-- Raid
ba.logs.AddTerm('PlaceC4', '#(#) поставил с4 на #', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('PlaceC4On', '#(#) поставил с4 на проп #, принадлежащий #(#)', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('DropC4', '#(#) поставил c4', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('StartKeypadCrack', '#(#) начал взламывать кейпад, принадлежащий #(#)', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('FinishKeypadCrack', '#(#) закончил взламывать кейпад, принадлежащий #(#)', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('StartLockpickOwner', '#(#) начал взламывать дверь, принадлежащую #(#)', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('StartLockpickGroup', '#(#) начал взламывать дверь, принадлежащую #', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('FinishLockpickOwner', '#(#) закончил взламывать дверь, принадлежащую #(#)', {
	'Ник',
	'SteamID',
})
ba.logs.AddTerm('FinishLockpickGroup', '#(#) закончил взламывать дверь, принадлежащую #', {
	'Ник',
	'SteamID',
})

ba.logs.Create 'Рейды'
	:Hook('PlayerPlaceC4', function(self, pl, ent)
		if IsValid(ent) then
			local owner = ent:CPPIGetOwner() or ent.ItemOwner or (ent:IsDoor() and ent:DoorGetOwner())
			if IsValid(owner) then
				self:PlayerLog(pl, term('PlaceC4On'), pl:Name(), pl:SteamID(), ent:GetClass(), owner:Name(), owner:SteamID())
			else
				self:PlayerLog(pl, term('PlaceC4'), pl:Name(), pl:SteamID(), ent:GetClass())
			end
		else
			self:PlayerLog(pl, term('DropC4'), pl:Name(), pl:SteamID())
		end
	end)
	:Hook('PlayerStartKeypadCrack', function(self, pl, ent)
		self:PlayerLog(pl, term('StartKeypadCrack'), pl:Name(), pl:SteamID(), ent:CPPIGetOwner():Name(), ent:CPPIGetOwner():SteamID())
	end)
	:Hook('PlayerFinishKeypadCrack', function(self, pl, ent)
		self:PlayerLog(pl, term('FinishKeypadCrack'), pl:Name(), pl:SteamID(), ent:CPPIGetOwner():Name(), ent:CPPIGetOwner():SteamID())
	end)
	:Hook('PlayerStartLockpicking', function(self, pl, ent)
		if IsValid(ent:DoorGetOwner()) then
			self:PlayerLog(pl, term('StartLockpickOwner'), pl:Name(), pl:SteamID(), ent:DoorGetOwner():Name(), ent:DoorGetOwner():SteamID())
		else
			self:PlayerLog(pl, term('StartLockpickGroup'), pl:Name(), pl:SteamID(), (ent:DoorGetGroup() or team.GetName(ent:DoorGetTeam())))
		end
	end)
	:Hook('PlayerFinishLockpicking', function(self, pl, ent)
		if IsValid(ent:DoorGetOwner()) then
			self:PlayerLog(pl, term('FinishLockpickOwner'), pl:Name(), pl:SteamID(), ent:DoorGetOwner():Name(), ent:DoorGetOwner():SteamID())
		else
			self:PlayerLog(pl, term('FinishLockpickGroup'), pl:Name(), pl:SteamID(), (ent:DoorGetGroup() or team.GetName(ent:DoorGetTeam())))
		end
	end)


-- ba.logs.AddTerm('Robbery', '#(#) ограбил #(#) на $# (осталось: $#)', {
-- 	'Ник иницатора',
-- 	'SteamID',
-- 	'Ник цели',
-- 	'SteamID цели'
-- })


-- ba.logs.Create 'Карманник'
-- 	:Hook('RobberyPlayer', function(self, pl, target, amt, newcash)
-- 		self:PlayerLog({pl, target}, term('Robbery'), pl:Name(), pl:SteamID(), target:Name(), target:SteamID(), amt, newcash)
-- 	end)

--[[
ba.logs.AddTerm('SwitchedWep', '#(#) переключился на #', {
	'Ник',
	'SteamID'


ba.logs.Create 'Оружие'
	:Hook('PlayerSwitchWeapon', function(self, pl, oldWep, newWep)
		self:PlayerLog(pl, term('SwitchedWep'), pl:Name(), pl:SteamID(), (IsValid(newWep) and newWep:GetClass() or 'nothing'))
	end)
]]--
	ba.cmd.Create('AltSearch', function(pl, args)
		ba.data.CreateKey(pl, function()
			pl:SendLua([[ba.ui.OpenURL('https://desk.fastrp.ru/a/altsearch.php?steamid=]] .. ba.InfoTo32(args.target) .. [[&authcode=]] .. pl:GetBVar('LastKey') .. [[')]])
		end)
	end)
	:AddParam('player_steamid', 'target')
	:SetFlag('*')
	:SetHelp('List\'s all accounds linked to a player by IP')
