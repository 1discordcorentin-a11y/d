-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/skills.lua
rp.skills = {}
rp.skills.SKILL_JAIL = {
	Name = 'Судью на мыло - Уменьшен срок в тюрьме', 
	Icon = 'sup/gui/skills/ziptie.png',
 	Description = 'Уменьшен срок в тюрьме',
 	MaxLevel = 3, 
 	Hooks = {
 		[0] = function() return rp.cfg.ArrestTime        end,
 		[1] = function() return rp.cfg.ArrestTime * 0.85 end, 
 		[2] = function() return rp.cfg.ArrestTime * 0.7  end,
 		[3] = function() return rp.cfg.ArrestTime * 0.4  end
 	}, 
 	Price = {
 		[1] = 150, 
 		[2] = 150, 
 		[3] = 150
 	}
}

rp.skills.SKILL_GIFT = {
	Name = 'Подарки - x2 Шанс выпадения рпг из подарка',
	Icon = 'sup/gui/skills/mystery.png',
	Description = 'x2 Шанс выпадения рпг из подарка',
	Hooks = {
		[0] = function() return 20 end,
		[1] = function() return 40 end,
		[2] = function() return 60 end,
		[3] = function() return 80 end,
	},
	Price = {
		150,
		150,
		150
	}
}

rp.skills.SKILL_LOCKPICK = {
	Name = 'Домушник - Экстра-скорость взлома', 
	Icon = 'sup/gui/skills/lockpick.png',
 	Description = 'Экстра-скорость взлома',
 	MaxLevel = 3, 
 	Hooks = {
 		[0] = function() return 1                  end,
 		[1] = function() return 0.8                end, 
 		[2] = function() return 0.75               end,
 		[3] = function() return 0.65               end
 	}, 
 	Price = {
 		[1] = 150, 
 		[2] = 150, 
 		[3] = 150
 	}
}

--я примерно понял как это делать но я тупой
rp.skills.SKILL_HACK = {
	Name = 'Хакер - Скорость взлома кейпада',
	Icon = 'sup/gui/skills/keypadcracking.png',
	Description = 'Скорость взлома кейпада',
	MaxLevel = 4, 
	Hooks = {
		[0] = function() return 1 end,
		[1] = function() return 0.5 end,
		[2] = function() return 0.35 end,
		[3] = function() return 0.2 end,
	},
	Price = {
	[1]	= 150,
	[2]	= 150,
	[3] = 150,
	[4] = 150
	}
}

rp.skills.SKILL_SCAVENGE = {
	Name = 'Мусорщик - Увеличевает шанс выпадения',
	Icon = 'sup/gui/skills/scavenger.png',
	Description = 'Увеличевает шанс выпадения',
	Hooks = {
		[0] = function() return 20 end,
		[1] = function() return 40 end,
		[2] = function() return 60 end,
		[3] = function() return 80 end,
	},
	Price = {
		150,
		150,
		150
	}
}

rp.skills.SKILL_HUNGER = {
	Name = 'Большой живот - В вас будет вмещатся много еды',
	Icon = 'sup/gui/skills/hunger.png',
	Description = 'В вас будет вмещатся много еды',
	Hooks = {
		[0] = function(HFM_Hunger) return  100 end,
		[1] = function(hHFM_Hunger) return 125 end,
		[2] = function(HFM_Hunger) return 150 end,
		[3] = function(HFM_Hunger) return 175 end,
		[4] = function(HFM_Hunger) return 200 end,
	},
	Price = {
		150,
		150,
		150,
		150
	}
}


rp.skills.SKILL_FALL = {
	Name = 'Лёгкие ноги - маленький урон от падения',
	Icon = 'sup/gui/skills/fall.png',
	Description = 'маленький урон от падения',
	Hooks = {
		--[0] = function(damage) return damage end,
		--[1] = function(damage) return damage * 0.9 end,
		--[2] = function(damage) return damage * 0.85 end,
		--[3] = function(damage) return damage * 0.8 end,
	},
	Price = {
    [1] = 150,
	[2] = 150,
	[3] = 150,
	}
}
rp.skills.SKILL_JUMP = {
    Name = 'Прыгун - Увеличевает высоту прыжка',
    Icon = 'sup/gui/skills/jump.png',
    Description = 'Вверх к небесам',
    MaxLevel = 3,
    Hooks = {
        [0] = function() return 1 end,
        [1] = function() return 1.1 end,
        [2] = function() return 1.15 end,
        [3] = function() return 1.2 end
    },
    Price = {
    [1] = 150,
    [2] = 150,
    [3] = 150
    }
}

rp.skills.SKILL_RUN = {
    Name = 'Бегун - Увеличевает скорость бега',
    Icon = 'sup/gui/skills/run.png',
    Description = 'Беги как Флэш',
    MaxLevel = 5,
    Hooks = {
        [0] = function(speed, max) return 1 end,
        [1] = function(speed, max) return 1.02 end,
        [2] = function(speed, max) return 1.05 end,
        [3] = function(speed, max) return 1.1 end,
    },
    Price = {
    [1] = 150,
    [2] = 150,
    [3] = 150,
    [4] = 150
    }
}
