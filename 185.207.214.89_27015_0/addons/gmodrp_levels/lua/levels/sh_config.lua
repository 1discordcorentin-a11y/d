-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/sh_config.lua
LEVELS.config.need_exp = 100
LEVELS.config.added = 25
LEVELS.config.level_price = 750

LEVELS.config.exp_per_props_step = 10
LEVELS.config.exp_per_props = 10
LEVELS.config.exp_per_props_max = 100

local meta = LEVELS

LEVELS.AW = LEVELS.AW or {}

-- LEVELS.AW.HPBoost(100)
function LEVELS.AW.HPBoost(amount)
    amount = tonumber(amount) or 0
    return function(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        ply._lvl_spawn_hp_bonus = (ply._lvl_spawn_hp_bonus or 0) + amount

        local tid = ('lvl_hp_apply_%s'):format(ply:SteamID64() or ply:UserID())
        timer.Create(tid, 5, 1, function()
            if not IsValid(ply) then return end
            local bonus = ply._lvl_spawn_hp_bonus or 0
            ply._lvl_spawn_hp_bonus = 0
            if eventmenu and eventmenu.EffectsDisabled(ply) then return end
            local newHP = math.max(1, ply:Health() + bonus)
            ply:SetMaxHealth(newHP)
            ply:SetHealth(newHP)
        end)
    end
end

-- LEVELS.AW.SetModelLimit(10000)
function LEVELS.AW.SetModelLimit(value)
    value = tonumber(value) or 500
    return function(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        ply.mmodelLimit = value
    end
end

-- LEVELS.AW.AddIGSLimit("ar_boost", 3)
function LEVELS.AW.AddIGSLimit(ply, item, value)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    ply.igslimits = ply.igslimits or {}
    local now = tonumber(ply.igslimits[item]) or 0
    local newv = now + (tonumber(value) or 0)
    ply.igslimits[item] = newv
    ply:SetNW2Int("IGS_" .. item .. "_limit", newv)
    LEVELS:SaveIGSLimit(ply, item, newv)
end

-- LEVELS.AW.Give('weapon_pistol')
function LEVELS.AW.Give(class)
    return function(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if isstring(class) and class ~= '' and ply.Give then
            ply:Give(class)
        end
    end
end

-- Уровень 1:
--  плюс-лимит и выдача оружия
--  буст ХП +100
--[[meta:CreateAward(1, {
    { once = true, callbacks = {
        LEVELS.AW.SetPlusLimit(10000),
        LEVELS.AW.Give('weapon_pistol'),
        function(ply) ply:GiveAmmo(60, 'Pistol', true) end,
    }},
    { on_spawn = true, callback = LEVELS.AW.HPBoost(100) },
})

-- Уровень 2:
--  буст хп +200
--  выдача ар2
meta:CreateAward(2, {
    { on_spawn = true, callback = LEVELS.AW.HPBoost(200) },
    { once = true, callback = function(ply)
        if ply.Give then ply:Give('weapon_ar2') end
    end },
})
]]
--client:AddMoney( 50000 )
--client:AddLuckyFuel( 5 )

meta:CreateAward(2, {
    {
        text = 'Отмычка',
        model = 'models/weapons/c_crowbar.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "otmichka", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 2,
        --color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(2)
        end
    }
})

meta:CreateAward(3, {
    {
        text = 'Keypad Cracker',
        model = 'models/weapons/w_c4.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "keypadcracker", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 10000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(10000)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 3,
        --color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(3)
        end
    }
})

meta:CreateAward(4, {
    {
        text = 'Stunstick',
        model = 'models/weapons/w_stunbaton.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "wep_stunstick", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 20000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(20000)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 4,
        --color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(4)
        end
    }
})

meta:CreateAward(5, {
    {
        text = 'Даёт купить двойной прыжок',
        icon = 'materials/mrp_f4/menu/actions.png',
        color = Color(255, 63, 63),
        count = 1,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "doublejump", 1)
        end
    },
})

meta:CreateAward(6, {
    {
        text = 'Galil',
        model = 'models/weapons/w_rif_galil.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "ptp_cs_galil", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 30000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(30000)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 5,
        --color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(5)
        end
    }
})

meta:CreateAward(7, {
    {
        text = 'Вейп',
        model = 'models/swamponions/vape.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "vapeds", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 40000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(40000)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 6,
        --color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(6)
        end
    }
})

meta:CreateAward(8, {
    {
        text = 'AK-74',
        model = 'models/weapons/w_tct_ak47.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "m9k_ak74k", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 50000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(50000)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 7,
        --color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(7)
        end
    }
})

meta:CreateAward(9, {
    {
        text = 'Паркур',
        model = 'models/weapons/c_superphyscannon.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "climb_swepp", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 60000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(60000)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 8,
        --color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(8)
        end
    }
})

meta:CreateAward(10, {
    {
        text = 'Аптечка',
        model = 'models/weapons/w_medkit.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "medikkit", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 70000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(70000)
        end
    },
    {
        text = 'Покупка донат доп. брони',
        icon = 'hud/armor.png',
        count = 30,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "ar_boost", 3)
        end
    }
})

--[[meta:CreateAward(11, {
    {
        text = 'Паркур',
        model = 'models/weapons/c_superphyscannon.mdl',
        callback = function(ply)
            IGS.AddToInventory(ply, "climb_swepp", function()
                IGS.Notify(ply, "Предмет помещен в донат инвентарь")
            end)
        end
    },
    {
        text = 'Игровая валюта',
        count = 70000,
        icon = 'battlepass/rewards/money.png',
        callback = function(ply)
            ply:AddMoney(70000)
        end
    },
    {
        text = 'Топливо удачи',
        icon = 'daily_bonus/luckyfuel.png',
        count = 9,
        color = HexToColor('E374FF'),
        callback = function(ply)
            ply:AddLuckyFuel(9)
        end
    }
})]]

meta:CreateAward(15, {
    {
        text = 'Даёт купить Анти-падение',
        count = 1,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "nofalldamage", 1)
        end,
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins1.png',
        count = 40,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(40, 'Награда за уровень')
        end
    },
})

meta:CreateAward(20, {
    {
        text = 'Покупка доп. хп из доната',
        icon = 'hud/health.png',
        count = 50,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins1.png',
        count = 50,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(50, 'Награда за уровень')
        end
    },
})

meta:CreateAward(25, {
    {
        text = 'Покупка донат доп. брони',
        icon = 'hud/armor.png',
        count = 60,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "ar_boost", 3)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins1.png',
        count = 60,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(60, 'Награда за уровень')
        end
    },
})

meta:CreateAward(30, {
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins1.png',
        count = 70,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(70, 'Награда за уровень')
        end
    },
})

meta:CreateAward(35, {
    {
        text = 'Покупка донат доп. брони',
        icon = 'hud/armor.png',
        count = 90,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "ar_boost", 3)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins2.png',
        count = 80,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(80, 'Награда за уровень')
        end
    },
})

-- 40 лвл - 1 бесплатный кейс за час игры в день
meta:CreateAward(40, {
    {
        text = 'Бесплатный кейс в день',
        icon = 'donate/gmodrp_pass.png',
        color = HexToColor('E374FF'),
        count = 1,
        callback = function(ply)
            --LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins2.png',
        count = 90,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(90, 'Награда за уровень')
        end
    },
})

meta:CreateAward(45, {
    {
        text = 'Покупка доп. хп из доната',
        icon = 'hud/health.png',
        count = 100,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins2.png',
        count = 100,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(100, 'Награда за уровень')
        end
    },
})

-- 50 лвл - не слетает лавка если отойти
meta:CreateAward(50, {
    {
        text = 'Не слетает лавка если отойти',
        icon = 'materials/mrp_f4/menu/shop.png',
        color = Color(63, 151, 255),
        count = 1,
        callback = function(ply)
            --LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins2.png',
        count = 110,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(110, 'Награда за уровень')
        end
    },
})

meta:CreateAward(55, {
    {
        text = 'Покупка донат доп. брони',
        icon = 'hud/armor.png',
        count = 120,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "ar_boost", 3)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins3.png',
        count = 120,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(120, 'Награда за уровень')
        end
    },
})

meta:CreateAward(60, {
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins3.png',
        count = 130,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(130, 'Награда за уровень')
        end
    },
})

meta:CreateAward(65, {
    {
        text = 'Покупка доп. хп из доната',
        icon = 'hud/health.png',
        count = 150,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins3.png',
        count = 140,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(140, 'Награда за уровень')
        end
    },
})

-- 70 лвл - 2 попытки открыть крафт, не лимит и не рецепт, за 2 часа в день
meta:CreateAward(70, {
    {
        text = 'Бесплатный крафт в день',
        icon = 'materials/mrp_f4/menu/crafting.png',
        color = Color(255, 178, 63),
        count = 2,
        callback = function(ply)
            --LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins3.png',
        count = 150,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(150, 'Награда за уровень')
        end
    },
})

meta:CreateAward(75, {
    {
        text = 'Покупка донат доп. брони',
        icon = 'hud/armor.png',
        count = 150,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "ar_boost", 3)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins4.png',
        count = 160,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(160, 'Награда за уровень')
        end
    },
})

-- 80 лвл - увеличение лимита с моделей до 500 -> 1000
meta:CreateAward(80, {
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins4.png',
        count = 170,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(170, 'Награда за уровень')
        end
    },
})

meta:CreateAward(85, {
    {
        text = 'Покупка доп. хп из доната',
        icon = 'hud/health.png',
        count = 200,
        callback = function(ply)
            LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins4.png',
        count = 180,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(180, 'Награда за уровень')
        end
    },
})

-- 90 лвл - профы в обход лимита, не считая мера
meta:CreateAward(90, {
    {
        text = 'Профессии сверх лимита',
        icon = 'materials/mrp_f4/menu/jobs.png',
        color = Color(63, 255, 105),
        count = 1,
        callback = function(ply)
            --LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins5.png',
        count = 190,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(190, 'Награда за уровень')
        end
    },
})

meta:CreateAward(95, {
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins5.png',
        count = 200,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(200, 'Награда за уровень')
        end
    },
})

-- 100 лвл - донат охранник на выбор
meta:CreateAward(100, {
    {
        text = 'Любой спец. донат охранник',
        icon = 'materials/mrp_f4/menu/organisation.png',
        color = Color(147, 255, 63),
        count = 1,
        callback = function(ply)
            --LEVELS.AW.AddIGSLimit(ply, "hp_boost", 2)
        end
    },
    {
        text = 'Донат-валюта',
        icon = 'donate/icons/coins5.png',
        count = 210,
        requiresIGS = true,
        callback = function(ply)
            ply:AddIGSFunds(210, 'Награда за уровень')
        end
    },
})

