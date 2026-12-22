-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/achievements.lua
-- Play Time
local function formatTimeProgress(self, progress, total)
	return math.Round(progress/3600, 2) .. '/' .. math.floor(total/3600)
end

nw.Register 'Achs'
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetPlayer()

ACHIEVEMENT_TIME_12HR = rp.achievements.Add {
	Name = 'Пот',
	Description = 'Активно отыграть 12 часов за 1 сеанс',
	Reward = 'Синий ник',
	Icon = 'sup/gui/achievements/sweat.png',
	StoreProgress = false,
	Total = 43200,
	FormatProgress = formatTimeProgress,
	Tick = function(self, pl)
		if !pl.LastGameTick || CurTime()-pl.LastGameTick >= 1 then
			pl.GamerTime = pl.GamerTime or 0

			pl.GamerTime = pl.GamerTime + (CurTime() - (pl.LastGameTick or 0))

			pl.LastGameTick = CurTime()
		end

		if pl.GamerTime and (pl.GamerTime > 43200) then
			rp.achievements.Finish(pl, self.UID)
		else
			pl:SetAchievementProgress(self.UID, pl.GamerTime)
		end
	end
}

ACHIEVEMENT_TIME_250 = rp.achievements.Add {
	Name = 'Начало',
	Description = 'Отыграть 250 часов',
	Icon = 'sup/gui/achievements/hours_250.png',
	Total = 900000,
	FormatProgress = formatTimeProgress,
	Lazy = true,
	GetProgress = function(self, pl)
		return pl:GetPlayTime()
	end,
	StoreProgress = false
}

ACHIEVEMENT_TIME_5K = rp.achievements.Add {
	Name = 'На опыте',
	Description = 'Отыграть 500 часов',
	Reward = 'Золотой ник',
	Icon = 'sup/gui/achievements/hours_5000.png',
	Total = 1800000,
	FormatProgress = formatTimeProgress,
	Lazy = true,
	GetProgress = function(self, pl)
		return pl:GetPlayTime()
	end,
	StoreProgress = false
}

ACHIEVEMENT_TIME_15K = rp.achievements.Add {
	Name = 'Нет личной жизни',
	Description = 'Отыграть 1,000 часов',
	Reward = 'Радужный ник',
	Icon = 'sup/gui/achievements/hours_15000.png',
	Total = 3600000,
	FormatProgress = formatTimeProgress,
	Lazy = true,
	GetProgress = function(self, pl)
		return pl:GetPlayTime()
	end,
	StoreProgress = false
}


-- $$$$
ACHIEVEMENT_CREDITS_1K = rp.achievements.Add {
	Name = 'Грушовый фонд',
	Description = 'Потратить 1,000 рублей',
	Icon = 'sup/gui/achievements/beer.png',
	Total = 1000
}

ACHIEVEMENT_CREDITS_10K = rp.achievements.Add {
	Name = 'Десять ТЫСЯЧ Рублей >:)',
	Description = 'Потратить 10,000 рублей',
	Reward = '1,000 рублей',
	Icon = 'sup/gui/achievements/10k_credits.png',
	Total = 10000,
	OnFinish = function(self, pl)
		pl:AddCredits(1000, '10,000 Рублей ачивка', function()
			if IsValid(pl) then
				pl:ChatPrint('Вы получили 1,000 рублей за ачивку "Десять ТЫСЯЧ Рублей >:)"!')
			end
		end)
	end
}


-- Raiding
ACHIEVEMENT_LOCKPICK = rp.achievements.Add {
	Name = 'Медвежатник',
	Description = 'Взломать 250 замков',
	Icon = 'sup/gui/skills/lockpick.png',
	Total = 250
}

ACHIEVEMENT_HACKER = rp.achievements.Add {
	Name = 'Хакер',
	Description = 'Взломать 250 кейпадов',
	Icon = 'sup/gui/skills/keypadcracking.png',
	Total = 250
}

ACHIEVEMENT_THUG = rp.achievements.Add {
	Name = 'Тук-тук',
	Description = 'Выбить дверь 100 раз',
	Icon = 'sup/gui/skills/thug.png',
	Total = 100
}

ACHIEVEMENT_C4 = rp.achievements.Add {
	Name = 'Не Так Тонко',
	Description = 'Поставить 100 С4',
	Icon = 'sup/gui/achievements/c4.png',
	Total = 100
}


-- Misc
ACHIEVEMENT_HEALER = rp.achievements.Add {
	Name = 'Доктор',
	Description = 'Вылечить 100 игроков',
	Icon = 'sup/gui/skills/medic.png',
	Total = 100
}

ACHIEVEMENT_MERCHANT = rp.achievements.Add {
	Name = 'Торговец',
	Description = 'Купить 100 коробок',
	Icon = 'sup/gui/achievements/merchant.png',
	Total = 100
}

ACHIEVEMENT_CRAFTING = rp.achievements.Add {
	Name = 'DIY',
	Description = 'Скрафтить 250 предметов',
	Icon = 'sup/gui/skills/crafting.png',
	Total = 250
}

ACHIEVEMENT_COOK = rp.achievements.Add {
	Name = 'Шеф',
	Description = 'Продать 2,500 еды',
	Icon = 'sup/gui/skills/hunger.png',
	Total = 2500
}

ACHIEVEMENT_DETECTIVE = rp.achievements.Add {
	Name = 'Детектив',
	Description = 'Обнаружить 100 раз',
	Icon = 'sup/gui/skills/detective.png',
	Total = 100
}

ACHIEVEMENT_SCAVENGER = rp.achievements.Add {
	Name = 'Мусорщик',
	Description = 'Обыскать 250 мусорок',
	Icon = 'sup/gui/skills/scavenger.png',
	Total = 250
}

ACHIEVEMENT_BABIES = rp.achievements.Add {
	Name = 'Следователь',
	Description = 'Найти 20 пропавших детей города',
	Reward = 'Случайная одежда',
	Icon = 'sup/gui/achievements/babies.png',
	StoreProgress = false,
	Total = 20,
	Tick = function(self, pl)
		pl.FoundBabies = pl.FoundBabies or {}

		local count = 0
		for k, v in pairs(pl.FoundBabies) do
			count = count + 1
		end

		pl.LastGamerTime = CurTime()

		if (count >= 20) then
			rp.achievements.Finish(pl, self.UID)
		else
			pl:SetAchievementProgress(self.UID, count)
		end
	end,
	OnFinish = function(self, pl)
		local hats = table.FilterCopy(rp.hats.SortedList, function(v)
			return (not pl:HasApparel(v.UID))
		end)

		local inf = hats[math.random(1, #hats)]

		rp.data.AddApparel(pl, inf.UID, function()
			if IsValid(pl) then
				pl:AddOwnedApparel(inf.UID)
				pl:AddApparel(inf)
				rp.Notify(pl, NOTIFY_SUCCESS, term.Get('WonApparel'), inf.name)
			end
		end)
	end
}

local function formatMoneyProgress(progress, total)
	return rp.FormatMoney(progress) .. '/' .. rp.FormatMoney(total)
end

ACHIEVEMENT_MONEY_1M = rp.achievements.Add {
	Name = 'Миллионер',
	Description = 'Иметь 1 миллион долларов',
	Icon = 'sup/gui/achievements/money_1m.png',
	Total = 1000000,
	formatMoneyProgress,
	GetProgress = function(self, pl)
		return pl:GetMoney()
	end,
	StoreProgress = false
}

ACHIEVEMENT_MONEY_10M = rp.achievements.Add {
	Name = 'Успешный',
	Description = 'Иметь 10 миллион долларов',
	Icon = 'sup/gui/achievements/money_10m.png',
	Total = 10000000,
	formatMoneyProgress,
	GetProgress = function(self, pl)
		return pl:GetMoney()
	end,
	StoreProgress = false
}

/*
if SERVER then
	local str = ''
	for k, v in ipairs(ents.FindByClass('prop_physics')) do
		if (v:GetModel() == 'models/props_c17/doll01.mdl') then
			str = str .. '{\n'
			str = str .. '	Pos = Vector('..string.gsub(tostring(v:GetPos()), ' ', ', ')..'),\n'
			str = str .. '	Ang = Angle('..string.gsub(tostring(v:GetAngles()), ' ', ', ')..'),\n'
			str = str .. '},\n'
		end
	end
	file.Write('babies.txt', str)
end
