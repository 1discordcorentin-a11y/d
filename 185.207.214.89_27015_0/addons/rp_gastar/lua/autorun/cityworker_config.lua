-- oink.industries
-- lua source: addons/rp_gastar/lua/autorun/cityworker_config.lua
CITYWORKER = CITYWORKER or {}

CITYWORKER.Config = CITYWORKER.Config or {}

--[[
  /$$$$$$  /$$   /$$                     /$$      /$$                     /$$                          
 /$$__  $$|__/  | $$                    | $$  /$ | $$                    | $$                          
| $$  \__/ /$$ /$$$$$$   /$$   /$$      | $$ /$$$| $$  /$$$$$$   /$$$$$$ | $$   /$$  /$$$$$$   /$$$$$$ 
| $$      | $$|_  $$_/  | $$  | $$      | $$/$$ $$ $$ /$$__  $$ /$$__  $$| $$  /$$/ /$$__  $$ /$$__  $$
| $$      | $$  | $$    | $$  | $$      | $$$$_  $$$$| $$  \ $$| $$  \__/| $$$$$$/ | $$$$$$$$| $$  \__/
| $$    $$| $$  | $$ /$$| $$  | $$      | $$$/ \  $$$| $$  | $$| $$      | $$_  $$ | $$_____/| $$      
|  $$$$$$/| $$  |  $$$$/|  $$$$$$$      | $$/   \  $$|  $$$$$$/| $$      | $$ \  $$|  $$$$$$$| $$      
 \______/ |__/   \___/   \____  $$      |__/     \__/ \______/ |__/      |__/  \__/ \_______/|__/      
                         /$$  | $$                                                                     
                        |  $$$$$$/                                                                     
                         \______/                                                                      
                                
                                                v1.0.2
                                    By: Silhouhat (76561198072551027)
                                      Licensed to: 76561198045814043

--]]

-- How often should we check (in seconds) for City Workers with no assigned jobs, so we can give them?
CITYWORKER.Config.Time = 20

------------
-- RUBBLE --
------------

CITYWORKER.Config.Rubble = {}

-- Whether or not rubble is enabled or disabled.
CITYWORKER.Config.Rubble.Enabled = true

-- Rubble models and the range of time (in seconds) it takes to clear them.
CITYWORKER.Config.Rubble.Models = {
    ["models/props_debris/concrete_debris128pile001a.mdl"] = { min = 8, max = 15 },
    ["models/props_debris/concrete_debris128pile001b.mdl"] = { min = 8, max = 15 },
    ["models/props_debris/concrete_floorpile01a.mdl"] = { min = 8, max = 15 },
    ["models/props_debris/concrete_cornerpile01a.mdl"] = { min = 8, max = 15 },
    ["models/props_debris/concrete_spawnplug001a.mdl"] = { min = 8, max = 15 },
    ["models/props_debris/plaster_ceilingpile001a.mdl"] = { min = 8, max = 15 },
}

-- Payout per second it takes to clear a given pile of rubble.
-- (i.e. 10 seconds = 10 * 30 = 300)
CITYWORKER.Config.Rubble.Payout = 100

-------------------
-- FIRE HYDRANTS --
-------------------

CITYWORKER.Config.FireHydrant = {}

-- Whether or not fire hydrants are enabled or disabled.
CITYWORKER.Config.FireHydrant.Enabled = true

-- The range for how long it takes to fix a fire hydrant.
-- Maximum value: 255 seconds.
CITYWORKER.Config.FireHydrant.Time = { min = 8, max = 15 }

-- Payout per second it takes to fix a fire hydrant.
CITYWORKER.Config.FireHydrant.Payout = 100

-----------
-- LEAKS --
-----------

CITYWORKER.Config.Leak = CITYWORKER.Config.Leak or {}

-- Whether or not leaks are enabled or disabled.
CITYWORKER.Config.Leak.Enabled = true

-- The range for how long it takes to fix a leak.
-- Maximum value: 255 seconds.
CITYWORKER.Config.Leak.Time = { min = 8, max = 15 }

-- Payout per second it takes to fix a leak.
CITYWORKER.Config.Leak.Payout = 100

--------------
-- ELECTRIC --
--------------

CITYWORKER.Config.Electric = CITYWORKER.Config.Electric or {}

-- Whether or not electrical problems are enabled or disabled.
CITYWORKER.Config.Electric.Enabled = true

-- The range for how long it takes to fix an electrical problem.
-- Maximum value: 255 seconds.
CITYWORKER.Config.Electric.Time = { min = 8, max = 15 }

-- Payout per second it takes to fix an electrical problem.
CITYWORKER.Config.Electric.Payout = 100

----------------------------
-- LANGUAGE CONFIGURATION --
----------------------------

CITYWORKER.Config.Language = {
    ["FireHydrant"]         = "Идет ремнот пожарного гидранта...",
    ["Leak"]                = "Идет устранение утечки...",
    ["Electric"]            = "Ремонт электричества",
    ["Rubble"]              = "Расчистка в процессе",
    ["CANCEL"]              = "'F2' Чтобы отменить действие.",
    ["PAYOUT"]              = "Госсударство выплатило вам %s за починку!",
    ["CANCELLED"]           = "Вы отменили своё действие!",
    ["NEW_JOB"]             = "Для ваш нашлась новая работёнка!",
    ["NOT_CITY_WORKER"]     = "Вы не муниципальный служащий!",
    ["JOB_WORKED"]          = "На этой точке уже чинят!",
    ["ASSIGNED_ELSE"]       = "Эта работа поручена кому-то другому!",
}

