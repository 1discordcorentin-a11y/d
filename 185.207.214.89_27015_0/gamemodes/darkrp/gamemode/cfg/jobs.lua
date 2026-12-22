-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/jobs.lua
local mply = FindMetaTable("Player")
function mply:IsVIP()
    return self:GetUserGroup() != "user"
end

TEAM_CITIZEN = rp.addTeam("Гражданин", {
    color = Color(20, 150, 20, 255),
    model = {
    "models/player/Group02/male_02.mdl",
    "models/player/Group01/male_01.mdl",
    "models/player/Group01/male_03.mdl",
    "models/player/Group01/male_09.mdl",
    "models/player/Group01/male_07.mdl",
    "models/player/Group01/male_08.mdl",
    "models/player/Group01/female_01.mdl",
    "models/player/Group01/female_02.mdl"
    },
    description = [[Гражданин - базовый общественный слой, которым вы можете безпрепятственно стать. У вас нет предопределенной роли в жизни города. Вы можете придумать себе свою собственную профессию и заниматься вашим делом.]],
    weapons = {"surrender", "facepunch", "middlefinger"},
    command = "citizen",
    max = 0,
    salary = 245,
    admin = 0,
    vote = false,
    --vip = true,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

TEAM_NEFT = rp.addTeam("Нефтянник", {
    color = Color(240, 230, 140, 255),
    model = {
        "models/player/hostage/hostage_01.mdl",
        "models/player/hostage/hostage_02.mdl",
        "models/player/hostage/hostage_03.mdl",
        "models/player/hostage/hostage_04.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger"},
    command = "neft",
    max = 5,
    salary = 245,
    admin = 0,
    vote = false,
    spawns = {
        rp_bangclaw = {
            Vector(10279.815430, 2575.150879, 143.920105),
            Vector(9915.348633, 2444.887939, 149.546341),
            Vector(9442.010742, 1628.719238, 149.028336),
            //Vector(9938.719727, 1180.664063, 149.287506),
        },
    },
    --vip = true,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
    end
 })

TEAM_MATHMAKER = rp.addTeam('Варщик мета', {
    color = Color(107, 142, 35),
    model = {
    "models/player/Group02/male_02.mdl",
    "models/player/Group01/male_01.mdl",
    "models/player/Group01/male_03.mdl",
    "models/player/Group01/male_09.mdl",
    "models/player/Group01/male_07.mdl",
    "models/player/Group01/male_08.mdl",
    "models/player/Group01/female_01.mdl",
    "models/player/Group01/female_02.mdl"
    },
    weapons = {},
    command = 'mathmaker',
    max = 5,
    salary = 500,
    category = "Криминальные профессии",
    admin = 0,
    user = true,
    candemote = true,
    mayorCanSetSaly = false
})

 TEAM_BITMINER = rp.addTeam("Битмайнер", {
     color = Color(0, 255, 205, 255),
     model = {"models/player/group02/male_02.mdl"},
     description = [[Битмайнер - Вы должны построить свою ферму и зарабатовать на этой ферме деньги!]],
     weapons = {"surrender", "facepunch", "middlefinger"},
     command = "miner",
     max = 6,
     salary = 120,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Мирные профессии",
 })

 TEAM_PARKOUR = rp.addTeam("Паркурист", {
    color = Color(0, 255, 255, 255),
    model = {"models/player/soldier_stripped.mdl"},
    description = [[Паркурист. Вы с самого детсва занимались побегушками во дворе и по сей день вы продолжаете этим заниматся.]],
    weapons = {"climb_swep"},
    command = "parkour",
    max = 3,
    salary = 40,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

   TEAM_CITYWORKER = rp.addTeam("Разнорабочий", {
     color = Color(0, 255, 205, 255),
     model = {"models/player/group02/male_02.mdl"},
     description = [[]],
     weapons = {"cityworker_shovel", "cityworker_pliers", "cityworker_wrench"},
     command = "cwork",
     max = 4,
     salary = 120,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Мирные профессии",
 })

 TEAM_BANNED = rp.addTeam('Забанен', {
    color = Color(255, 0, 0),
    model = "models/player/skeleton.mdl",
    weapons = {},
    command = 'banned124',
    max = 0,
    salary = 0,
    CannotOwnDoors = true,
    admin = 0,
    nof = true,
    hasLicense = false,
    candemote = false,
    customCheck = function(pl) return pl:IsBanned() end,
    customCheckInfo = "banned",
    CustomCheckFailMsg = 'Данная профессия только для Забаненых!',
    PlayerSpawn = function(ply)
        ply:SetModelScale(0.2, true)
        ply:SetViewOffset(Vector(0, 0, 30))
    end
  })

 TEAM_ADMIN = rp.addTeam("Администрация", {
    color = Color(131, 53, 233, 255),
    model = {"models/custom_models/skeleton_tophat.mdl"},
    description = [[Иди жалобы разбирай что-ли?]],
    weapons = {"weapon_keypadchecker"},
    command = "admin",
    max = 0,
    salary = 500,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = false,
    category = "Администрирование",
    customCheck = function(ply) return ply:IsAdmin() end,
    --customCheckInfo = false, // Не показывать в F4 если нет доступа
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         for k, v in pairs(ents.GetAll()) do
            if v:CPPIGetOwner() == ply then
                v:Remove()
            end
         end
     end
 })

 local policespawns =
 {
    rp_bangclaw = {
        Vector(4356.099121, -774.065369, 72.031250),
        Vector(4358.608887, -683.493164, 72.031250),
        Vector(4360.989746, -574.151733, 72.031250),
        Vector(4229.489258, -572.213623, 72.031250),
        Vector(4228.130371, -655.991272, 72.031250),
        Vector(4225.496582, -776.113831, 72.031250),
    }

 }


 TEAM_MAYOR = rp.addTeam("Мэр", {
    color = Color(150, 20, 20, 255),
    model = {"models/player/putin.mdl"},
    description = [[Вы являетесь мэром этого города, управляйте им, запрещайте в городе наркотические вещества, и оборудования для печатания денег. Вы можете управлять полицейским департаментом, и отрядом SWAT. Вы можете иметь легкое оружие.]],
    weapons = {"arrest_baton", 'unarrest_baton', "weapon_taser", "weapon_fists", "ptp_cs_p228", "wep_jack_job_drpradio", "surrender", "salute"},
    command = 'mayor',
    spawns = {
        rp_bangclaw = {Vector(614, 2398, 144)},
    },
    max = 1,
    salary = 1000,
    playtime = 3600,
    vote = true,
    candemote = false,
    selldoors = true,
    user = true,
    mayor = true,
    admin = 0,
    category = "Правительство",
 })

 TEAM_POLICE = rp.addTeam("Полицейский", {
     color = Color(0, 127, 255, 255),
     model = {
       'models/player/ClannyPolice/Male_07.mdl',
       'models/player/ClannyPolice/Male_04.mdl',
       'models/player/ClannyPolice/Male_02.mdl',
     },
     description = [[Полицейский является защитником каждого, кто живет в городе. Вы можете арестовывать людей, нарушающих законы, участвовать в штурмах, либо патрулировать улицы. Хотим напомнить, что вы обязательно должны выполнять поручения генерала полиции. Если вы пытаетесь задержать преступника, то, помимо огнестрельного оружия, у вас есть полицейская дубинка, которая является отличным инструментом, приводящим нарушителя в чувство. Также, у вас есть ручной таран, который поможет выломать дверь, но не стоит забывать, что для этого нужен ордер на обыск.]],
     weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "ptp_cs_usp", "wep_jack_job_drpradio", "surrender", "salute", "weapon_radio"},
     command = "cp",
     spawns = policespawns,
     max = 5,
     salary = 500,
     playtime = 3600,
     admin = 0,
     vote = false,
     hasLicense = true,
     police = true,
     candemote = true,
     category = "Правительство",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetArmor(0)
     end
 })

 TEAM_POLICE2 = rp.addTeam("Рядовой полиции", {
    hidden = true,
    customCheck = function() return false end,
     color = Color(25, 25, 170, 255),
     model = {
        'models/player/ClannyPolice/Male_07.mdl',
       'models/player/ClannyPolice/Male_04.mdl',
       'models/player/ClannyPolice/Male_02.mdl',
     },
     description = [[Рядовой полиции является защитником каждого, кто живет в городе. Вы можете арестовывать людей, нарушающих законы, участвовать в штурмах, либо патрулировать улицы. Хотим напомнить, что вы обязательно должны выполнять поручения генерала полиции. Если вы пытаетесь задержать преступника, то, помимо огнестрельного оружия, у вас есть полицейская дубинка, которая является отличным инструментом, приводящим нарушителя в чувство. Также, у вас есть ручной таран, который поможет выломать дверь, но не стоит забывать, что для этого нужен ордер на обыск.]],
     weapons = { "arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "weapon_radio", "ptp_cs_usp", "wep_jack_job_drpradio", "surrender", "salute"},
     command = "cp2",
     max = 6,
     spawns = policespawns,
     salary = 500,
     playtime = 3600,
     admin = 0,
     vote = false,
     police = true,
     hasLicense = true,
     candemote = true,
     category = "Правительство",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetArmor(0)
     end
 })

 TEAM_CHIEF = rp.addTeam("Шеф полиции", {
     color = Color(20, 20, 255, 255),
     model = {
        'models/player/ClannyPolice/Male_07.mdl',
       'models/player/ClannyPolice/Male_04.mdl',
       'models/player/ClannyPolice/Male_02.mdl',
     },
     description = [[Шеф полиции является главным среди полицейскихm, координируйте действия сотрудников Полиции, наводя порядок в городе бейте непослушных stunstick'ом.]],
     weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "weapon_radio", "ptp_cs_mp5", "wep_jack_job_drpradio", "surrender", "salute"},
     command = "chief",
     max = 1,
     playtime = 3600,
     spawns = policespawns,
     salary = 695,
     admin = 0,
     vote = false,
     police = true,
     hasLicense = true,
     candemote = true,
     category = "Правительство",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetArmor(0)
     end
 })

 TEAM_SWAT = rp.addTeam("SWAT", {
     color = Color(0, 127, 255, 255),
     model = {
        "models/oldbill/citizen_gsg9_erdim.mdl",
        "models/oldbill/citizen_urban_vance.mdl",
        "models/oldbill/citizen_gsg9_joe.mdl",
        "models/oldbill/citizen_gign_joe.mdl",
        "models/oldbill/citizen_gign_sandro.mdl",
        "models/oldbill/citizen_gign_ted.mdl",
        "models/oldbill/citizen_gign_mike.mdl",
        "models/oldbill/citizen_gsg9_eric.mdl",
        "models/oldbill/citizen_gsg9_art.mdl",
        "models/oldbill/citizen_gign_erdim.mdl",
        "models/oldbill/citizen_gign_vance.mdl",
        "models/oldbill/citizen_gsg9_ted.mdl",
        "models/oldbill/citizen_urban_ted.mdl",
        "models/oldbill/citizen_gsg9_vance.mdl",
        "models/oldbill/citizen_gsg9_van.mdl",
        "models/oldbill/citizen_gign_van.mdl",
        "models/oldbill/citizen_urban_sandro.mdl",
        "models/oldbill/citizen_gsg9_sandro.mdl",
        "models/oldbill/citizen_urban_erdim.mdl",
        "models/oldbill/citizen_urban_mike.mdl",
        "models/oldbill/citizen_urban_van.mdl",
        "models/oldbill/citizen_urban_art.mdl",
        "models/oldbill/citizen_urban_eric.mdl",
        "models/oldbill/citizen_gign_art.mdl",
        "models/oldbill/citizen_gign_eric.mdl",
        "models/oldbill/citizen_urban_joe.mdl",
        "models/oldbill/citizen_gsg9.mdl",

     },
     description = [[Вы являетесь опытным бойцом элитного подразделения вы обязаны служить честью и своей жизнью мэру.]],
     weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "weapon_radio", "ptp_cs_galil", "wep_jack_job_drpradio", "surrender", "salute"},
     command = "swat",
     max = 10,
     salary = 765,
     playtime = 3600,
     spawns = policespawns,
     admin = 0,
     vote = false,
     police = true,
     hasLicense = true,
     candemote = true,
     category = "Правительство",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetArmor(0)
     end
 })

 TEAM_FBI = rp.addTeam("FBI", {
     color = Color(0, 127, 255, 255),
     model = {
        "models/fbi_pack/fbi_02.mdl",
        "models/fbi_pack/fbi_01.mdl",
     },
     description = [[Вы являетесь опытным бойцом элитного подразделения вы обязаны служить честью и своей жизнью мэру.]],
     weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "weapon_radio", "ptp_cs_m4", "bens_detectivesystem", "swep_disguise_briefcase", "wep_jack_job_drpradio", "pass_fbi", "salute"},
     command = "fbi",
     max = 3,
     salary = 765,
     playtime = 3600,
     spawns = policespawns,
     admin = 0,
     vote = false,
     candisguise = true,
     police = true,
     hasLicense = true,
     candemote = true,
     category = "Правительство",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetArmor(0)
     end
 })

 TEAM_CEOFBI = rp.addTeam("Директор FBI", {
     color = Color(0, 127, 255, 255),
     model = {
        "models/fbi_pack/fbi_02.mdl",
        "models/fbi_pack/fbi_01.mdl",
     },
     description = [[Вы - Директор Федеральное Бюро Расследований. Вы отправлены в данный город для непосредственного контроля исполнения законов и помощи местным хранителям правопорядка. Ваша задача — это расследования различных преступлений и слежка за работой других представителей ФБР-ий. Как директору федерального бюро,вы имеете абсолютно все полномочия в городе(в рамках закона),вплоть до организации рейдов вне комендантского часа или слежку за определенным районом или частью города..]],
     weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "weapon_radio", "ptp_cs_m4", "bens_detectivesystem", "swep_disguise_briefcase", "wep_jack_job_drpradio", "pass_fbi", "salute"},
     command = "ceofbi",
     max = 1,
     spawns = policespawns,
     salary = 1530,
     playtime = 3600,
     admin = 0,
     vote = false,
     candisguise = true,
     police = true,
     hasLicense = true,
     candemote = true,
     vip = true,
     category = "Правительство",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetArmor(0)
         //ply:SetPos(table.Random(policespawns))
     end
 })

 TEAM_LSWAT = rp.addTeam("Лидер SWAT", {
     color = Color(0, 127, 255, 255),
     model = {
        "models/oldbill/citizen_gsg9_erdim.mdl",
        "models/oldbill/citizen_urban_vance.mdl",
        "models/oldbill/citizen_gsg9_joe.mdl",
        "models/oldbill/citizen_gign_joe.mdl",
        "models/oldbill/citizen_gign_sandro.mdl",
        "models/oldbill/citizen_gign_ted.mdl",
        "models/oldbill/citizen_gign_mike.mdl",
        "models/oldbill/citizen_gsg9_eric.mdl",
        "models/oldbill/citizen_gsg9_art.mdl",
        "models/oldbill/citizen_gign_erdim.mdl",
        "models/oldbill/citizen_gign_vance.mdl",
        "models/oldbill/citizen_gsg9_ted.mdl",
        "models/oldbill/citizen_urban_ted.mdl",
        "models/oldbill/citizen_gsg9_vance.mdl",
        "models/oldbill/citizen_gsg9_van.mdl",
        "models/oldbill/citizen_gign_van.mdl",
        "models/oldbill/citizen_urban_sandro.mdl",
        "models/oldbill/citizen_gsg9_sandro.mdl",
        "models/oldbill/citizen_urban_erdim.mdl",
        "models/oldbill/citizen_urban_mike.mdl",
        "models/oldbill/citizen_urban_van.mdl",
        "models/oldbill/citizen_urban_art.mdl",
        "models/oldbill/citizen_urban_eric.mdl",
        "models/oldbill/citizen_gign_art.mdl",
        "models/oldbill/citizen_gign_eric.mdl",
        "models/oldbill/citizen_urban_joe.mdl",
        "models/oldbill/citizen_gsg9.mdl",

     },
     description = [[Вы обученый и храбрый человек ваша задача поддерживать дисциплину в рядах S.W.A.T]],
     weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "weapon_radio", "itemstore_checker", "weapon_cuff_police", "ptp_cs_ak47", "wep_jack_job_drpradio", "surrender", "salute"},
     command = "lswat",
     max = 1,
     salary = 840,
     playtime = 3600,
     spawns = policespawns,
     admin = 0,
     vote = false,
     police = true,
     hasLicense = true,
     candemote = true,
     vip = true,
     category = "Правительство",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetArmor(0)
     end
 })

TEAM_BULL = rp.addTeam("Бульдозер", {
    color = Color(0, 127, 255, 255),
    model = {
    "models/player/combine_soldier_prisonguard.mdl"
    },
    description = [[Элитное подразделение гос. органов.]],
    weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "weapon_taser", "weaponchecker", "handcuffs", "ptp_cs_usp", "wep_jack_job_drpradio", "surrender", "salute", "weapon_radio"},
    command = "bull",
    max = 2,
    salary = 805,
    spawns = policespawns,
    admin = 0,
    vote = false,
    police = true,
    hasLicense = false,
    candemote = true,
    category = "Правительство",
    customCheck = function(ply)  return ply:HasMCraftsItem("bulldozer") end, //
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })



TEAM_LEGION = rp.addTeam("Легион", {
     color = Color(66, 245, 242, 255),
     model = {
        "models/player/tfa_kz_helghast_assault_fix.mdl",
     },
     description = [[Вы являетесь опытным бойцом элитного подразделения вы обязаны служить честью.]],
     weapons = {"arrest_baton", 'unarrest_baton', "door_ram", "blink", "weapon_taser", "weaponchecker", "handcuffs", "weapon_radio", "weapon_gauss_rifle", 'weapon_lordi_sledgehammer', 'pass_fbi'},
     command = "legion",
     max = 1,
     salary = 765,
     spawns = policespawns,
     admin = 0,
     vote = false,
     candisguise = true,
     police = true,
     hasLicense = true,
     candemote = true,
     category = "Правительство",
     customCheck = function(ply) return ply:HasMCraftsItem("legion") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)

         timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
        end)
     end
 })

TEAM_MOB = rp.addTeam("Глава мафии", {
     color = Color(127, 127, 127, 255),
     model = {"models/player/gman_high.mdl"},
     description = [[Глава мафии – вы являетесь авторитетом между бандитами, они прислушиваются к вам, так же вы можете устраивать войну между копами. Вы можете иметь любой вид оружия.]],
     weapons = {"lockpick", "weapon_fists", "keypad_cracker", "ptp_cs_fiveseven", "surrender", "middlefinger", "moneychecker"},
     command = "mobboss",
     max = 1,
     salary = 310,
     admin = 0,
     vote = false,
     canrob = true,
     hasLicense = false,
     candemote = true,
     category = "Криминальные профессии",
 })

 TEAM_MAFIA = rp.addTeam("Мафия", {
     color = Color(75, 75, 75, 255),
     model = {
         "models/player/Group03/male_01.mdl",
         "models/player/Group03/male_02.mdl",
         "models/player/Group03/male_03.mdl",
         "models/player/Group03/male_04.mdl",
         "models/player/Group03/male_05.mdl",
         "models/player/Group03/male_06.mdl",
         "models/player/Group03/male_07.mdl",
         "models/player/Group03/male_08.mdl",
         "models/player/Group03/male_09.mdl",
         "models/player/Group03/female_01.mdl",
         "models/player/Group03/female_02.mdl",
         "models/player/Group03/female_03.mdl",
         "models/player/Group03/female_04.mdl",
         "models/player/Group03/female_05.mdl",
         "models/player/Group03/female_06.mdl",
     },
     description = [[Мафия – вы являетесь криминалом этого города, грабьте людей, и терроризируйте город. Вы можете иметь любой вид оружия.]],
     weapons = {"surrender", "middlefinger", "facepunch"},
     command = "mafia",
     max = 8,
     salary = 175,
     admin = 0,
     canrob = true,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Криминальные профессии",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_EMAFIA = rp.addTeam("Элитная Мафия", {
     color = Color(127, 127, 127, 255),
     model = {
        "models/player/Group03/male_01.mdl",
        "models/player/Group03/male_02.mdl",
        "models/player/Group03/male_03.mdl",
        "models/player/Group03/male_04.mdl",
        "models/player/Group03/male_05.mdl",
        "models/player/Group03/male_06.mdl",
        "models/player/Group03/male_07.mdl",
        "models/player/Group03/male_08.mdl",
        "models/player/Group03/male_09.mdl",
        "models/player/Group03/female_01.mdl",
        "models/player/Group03/female_02.mdl",
        "models/player/Group03/female_03.mdl",
        "models/player/Group03/female_04.mdl",
        "models/player/Group03/female_05.mdl",
        "models/player/Group03/female_06.mdl",
     },
     description = [[Элитная Мафия – вы являетесь криминалом этого города, грабьте людей, и терроризируйте город. Вы можете иметь любой вид оружия.]],
     weapons = {"lockpick", "keypad_cracker", "surrender", "middlefinger", "moneychecker"},
     command = "emafia",
     max = 12,
     salary = 275,
     admin = 0,
     vote = false,
     hasLicense = false,
     canrob = true,
     candemote = true,
     category = "Криминальные профессии",
     vip = true,
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_CYBER = rp.addTeam("Кибер мафия", {
    color = Color(122, 52, 235, 255),
    model = {
    "models/sirris/ota/otabloodborne_pm.mdl"
    },
    description = [[Вы являетесь модифицированным человеком.]],
    weapons = {"surrender", "facepunch", "moneychecker", "rust_syringe", 'weapon_gauss_rifle', 'weapon_plasmanade'},
    command = "cyber",
    max = 2,
    salary = 175,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasMCraftsItem("cyber_mafia") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
        end)
    end
 })

 TEAM_THOR = rp.addTeam("Тор", {
    color = Color(0, 0, 102),
    model = {
    "models/kryptonite/inf_thor/inf_thor.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "moneychecker"},
    command = "thor",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).thor end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_GHOSTZ = rp.addTeam("Ghost", {
    color = Color(43, 0, 61),
    model = {
    "models/Keegan.mdl"
    },
    description = [[Вы являетесь наёмником Ghost.]],
    weapons = {"surrender", "facepunch", "moneychecker"},
    command = "ghostz",
    max = 10,
    salary = 2000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    CustomCheckFailMsg = 'Это личная професиия. Приобретается в телеграме',
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).ghost end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

 TEAM_MAFIOZI = rp.addTeam("Девочка Мафиози", {
    color = Color(153, 51, 204),
    model = {
    "models/player/dewobedil/maid_dragon/kanna/default_p.mdl"
    },
    description = [[Вы являетесь девочкой мафиози.]],
    weapons = {"surrender", "facepunch", "moneychecker", "swb_357_a"},
    command = "mafiozi",
    max = 10,
    salary = 2000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    CustomCheckFailMsg = 'Это личная професиия. Приобретается в телеграме',
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).mobster end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

 TEAM_SHENHE = rp.addTeam("ShenHe", {
    color = Color(20, 150, 20, 255),
    model = {
    "models/blacksurvival_nk/rio/rio_bs.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "weapon_mad_2b", "stunstick", "unarrest_baton", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", '2b_and_pod', "weapon_taser", "handcuffs", "weapon_radio"},
    command = "ShenHe",
    max = 10,
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).shenhe end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

  TEAM_MADARA = rp.addTeam("Madara", {
    color = Color(0, 0, 0, 255),
    model = {
    "models/player/naruto/madara.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "death_note", "weapon_mad_gungnir"},
    command = "madara",
    max = 10,
    salary = 175,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasConfigAccess("job_madara") or (ply:GetNetVar('mb_products') or {}).madara end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_LORDE = rp.addTeam("Темный лорд", {
    color = Color(122, 52, 235, 255),
    model = {
    "models/dizcordum/shadowscale_acolyte.mdl"
    },
    description = [[ ]],
    weapons = {"surrender", "moneychecker", "middlefinger"},
    command = "lords",
    max = 1,
    salary = 175,
    admin = 0,
    vote = false,
    canrob = true,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasMCraftsItem("dark_lord") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
        end)
    end
 })

 TEAM_KILLA = rp.addTeam("Killer Killa", {
    color = Color(21, 23, 25),
    model = {
    "models/kerry/killa_suka_blat/killa_blat.mdl"
    },
    description = [[ ]],
    weapons = {"surrender", "moneychecker", "middlefinger", "weapon_lucifer_blaster"},
    command = "killa",
    max = 1,
    salary = 175,
    admin = 0,
    vote = false,
    canrob = true,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasMCraftsItem("killer_killa") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
        end)
    end
 })

 /*

 TEAM_WEED = rp.addTeam("Гровер", {
    color = Color(0, 148, 32),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_03.mdl",
    },
    description = [[.]],
    weapons = {""},
    command = "weed",
    max = 4,
    salary = 765,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = true,
    category = "Криминальные профессии",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetArmor(0)
    end


})

*/

 TEAM_GUN = rp.addTeam("Продавец оружия", {
     color = Color(255, 140, 0, 255),
     model = {"models/player/monk.mdl"},
     description = [[Продавец оружия является единственным человеком, который может легально продавать оружие другим людям.]],
     weapons = {"surrender", "middlefinger", "facepunch"},
     command = "gundealer",
     max = 3,
     salary = 265,
     playtime = 5600,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Мирные профессии",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_DOG = rp.addTeam("Собака", {
     color = Color(0, 129, 161),
     model = {"models/doge_player/doge_player.mdl"},
     description = [[Вы - Собака! Вы можете стать полицейской собакой, дворнягой, или найти себе хозяина.]],
     weapons = {"weapon_dogswep"},
     restrictWeapons = true,
     command = "doge",
     max = 3,
     salary = 0,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Мирные профессии",
 })


 TEAM_NARKOS = rp.addTeam("Наркобарон", {
     color = Color(47, 79, 79, 255),
     model = {"models/player/soldier_stripped.mdl"},
     description = [[Вы Наркобарони торгуете наркотой.]],
     weapons = {"surrender", "middlefinger", "facepunch"},
     command = "narkos",
     max = 4,
     salary = 120,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Криминальные профессии",
     vip = true,
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_MANIAK = rp.addTeam("Маньяк", {
     color = Color(0, 0, 0, 255),
     model = {"models/player/charple.mdl"},
     description = [[Маньяк – вы психопат, который без какой-либо причины убивает людей, заводите свою жертву в темное место, и убивайте ее. Вам можно иметь любой вид ножей. Вам запрещено объединятся с бандитами.]],
     weapons = {"weapon_fists", "csgo_huntsman", "bens_detectivesystem", "swep_disguise_briefcase", "middlefinger", "facepunch"},
     command = "maniak",
     max = 3,
     salary = 0,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     --customCheck = function(ply) return ply:GetNWString("usergroup") == "vip" or ply:GetNWString("usergroup") == "DModerator" or ply:GetNWString("usergroup") == "DAdmin" or ply:GetNWString("usergroup") == "DSAdmin" or ply:GetNWString("usergroup") == "Curator" or ply:IsAdmin() end,
     --customCheckInfo = "VIP +",
     category = "Криминальные профессии",
 })

 TEAM_TERROR = rp.addTeam("Террорист", {
    color = Color(153, 51, 0),
    model = {
    "models/player/kuma/taliban_bomber.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "crester_c4", "weapon_rpg"},
    command = "terror",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasConfigAccess("job_terrorist") or (ply:GetNetVar('mb_products') or {}).terrorist end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
        end)
    end
 })

 TEAM_VOR = rp.addTeam("Вор", {
     color = Color(75, 75, 75, 255),
     model = {"models/player/arctic.mdl"},
     description = [[Ваша задача красть деньги у людей но при этом что бы другие этого не видели.]],
     weapons = {"swep_vorovstvo", "surrender", "middlefinger", "facepunch"},
     command = "vor",
     max = 4,
     salary = 115,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Криминальные профессии",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

-- local bird = {
--     [1] = "models/pigeon.mdl",
--     [2] = "models/crow.mdl",
-- }
-- TEAM_BANNED = rp.addTeam("Птица", {
--     color = Color(0, 0, 0, 255),
--     model = "models/crow.mdl",
--     description = [[You are banned]],
--     command = "iambanned",
--     max = 0,
--     salary = 0,
--     admin = 0,
--     vote = false,
--     hasLicense = false,
--     candemote = false,
--     hobo = true,
--     category = "Разное",
--     PlayerLoadout = function( ply )
--         return true
--     end,
--     PlayerSpawn = function(ply)
--         ply:SetModel(bird[math.random(1,2)])
--         ply:SetViewOffset( Vector(0, 0, 64) * 0.2 )
--         ply:SetViewOffsetDucked( Vector(0, 0, 28) * 0.2 )
--         ply:SetMoveType(MOVETYPE_FLY)
--
--     end,
--     //customCheckInfo = false, // Не показывать в F4 если нет доступа
--     customCheck = function(ply)
--        return table.HasValue({"superadmin"}, ply:GetUserGroup())
--     end,
-- })

/*
TEAM_VORS = rp.addTeam("Вор", {
     color = Color(75, 75, 75, 255),
     model = {"models/player/arctic.mdl"},
     description = [[Ваша задача красть деньги у людей но при этом что бы другие этого не видели.]],
     weapons = {"lockpick", "keypad_cracker", "swep_vorovstvo", "surrender", "middlefinger", "facepunch"},
     command = "vors",
     max = 4,
     salary = 275,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Криминальные профессии",
     customCheck = function(ply) return ply:IsVIP() end,
     customCheckInfo = "VIP +",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
})
*/

 TEAM_GUARD = rp.addTeam("Охранник", {
     color = Color(0, 230, 255, 255),
     model = {"models/player/odessa.mdl"},
     description = [[Ваша задача защищать людей за деньги, вы можете сотрудничать с мафией.]],
     weapons = {"stunstick", "surrender", "middlefinger", "facepunch"},
     command = "guard",
     max = 6,
     salary = 220,
     admin = 0,
     vote = false,
     hasLicense = true,
     candemote = true,
     category = "Мирные профессии",
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_HOBO = rp.addTeam("Бездомный", {
    color = Color(80, 45, 0, 255),
    model = {"models/player/corpse1.mdl"},
    description = [[Бездомный находится в самом низу общественного стоя. Над ним все смеются. У вас нет дома. Вы вынуждены просить еду и деньги. Постройте дом из дощечек и подручного мусора, чтобы укрытся от холода. Вы можете поставить ведро и написать на нем просьбу, что бы вам подали денег. Проявите фантазию, устройте цирковое представление,спойте песню. Таким образом вы можете получить больше денег.]],
    weapons = {"weapon_bugbait", "surrender", "middlefinger", "facepunch"},
    command = "hobo",
    max = 0,
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    hobo = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_HITMAN = rp.addTeam("Наёмник", {
    color = Color(0, 31, 25, 255),
    model = {"models/player/leet.mdl"},
    description = [[Ваша задача выполнять заказы безсшумно получая за это деньги.]],
    weapons = {"bens_detectivesystem", "swep_disguise_briefcase", "surrender", "middlefinger", "facepunch"},
    command = "hitman",
    max = 3,
    salary = 80,
    admin = 0,
    vote = false,
    candisguise = true,
    hasLicense = false,
    candemote = true,
    hitman = true,
    category = "Криминальные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_BIZNES = rp.addTeam("Бизнесмен", {
    color = Color(150, 218, 232, 255),
    model = {"models/player/magnusson.mdl"},
     description = [[Бизнесмен – вы можете делать деньги почти из всего, что можно. Стройте свои предприятия для заработка денег. Вы можете иметь легкое оружие для самообороны. Вам запрещено объединятся с бандитами.]],
    weapons = {"surrender", "middlefinger", "facepunch"},
    command = "biznes",
    max = 2,
    salary = 265,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_BANK = rp.addTeam("Банкир", {
    color = Color(0, 105, 67, 255),
    model = {"models/player/hostage/hostage_02.mdl"},
    description = [[Банкир – вы можете открыть банк и получить лицензию у мэра, чтобы легально держать денежные принтеры. Банкир может иметь свои маники, но не может тупо на них фармиться, он должен открыть банк и работать. Вы можете иметь легкое оружие для самообороны. Вам запрещено объединятся с бандитами.]],
    weapons = {"surrender", "middlefinger", "facepunch"},
    command = "bank",
    max = 2,
    salary = 765,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_VAPE = rp.addTeam("Продавец Вейпов", {
    color = Color(227, 213, 130, 255),
    model = {"models/player/Group02/male_06.mdl"},
    description = [[Вейп нейшан епта.]],
    weapons = {"surrender", "middlefinger", "facepunch"},
    command = "vaper",
    max = 2,
    salary = 165,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_MEDIC = rp.addTeam("Медик", {
    color = Color(47, 79, 79, 255),
    model = {"models/player/Group03m/male_01.mdl", "models/player/Group03m/male_04.mdl", "models/player/Group03m/male_03.mdl", "models/player/Group03m/male_02.mdl", "models/player/Group03m/female_01.mdl", "models/player/Group03m/female_02.mdl", "models/player/Group03m/female_06.mdl"},
    description = [[]],
    weapons = {"med_kit", "surrender", "middlefinger", "facepunch"},
    command = "medic",
    max = 0,
    salary = 750,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    medic = true,
    category = "Мирные профессии",
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })

 TEAM_JUGGER = rp.addTeam("Джаггернаут", {
     color = Color(25, 25, 170, 255),
     model = {"models/player/combine_soldier_prisonguard.mdl"},
     description = [[Вы являетесь опытным бойцом элитного подразделения вы обязаны служить честью и своей жизнью мэру.]],
     weapons = {"arrest_baton", 'unarrest_baton', "weaponchecker", "handcuffs", "ptp_cs_usp", "weapon_taser", "wep_jack_job_drpradio", "surrender", "salute"},
     command = "jugger",
     max = 2,
     salary = 120,
     playtime = 3600,
     admin = 0,
     vote = false,
     hasLicense = true,
     candemote = true,
     category = "Правительство",
     vip = true,
     PlayerSpawn = function(ply)
         ply:SetSkin( 1 )

         ply:SetMaxHealth( 100 )
         ply:SetHealth( 100 )

         ply:SetMaxArmor( 100 )
         ply:SetArmor( 0 )
     end
 })

 TEAM_SLAVER = rp.addTeam("Работорговец", {
     color = Color(222, 222, 222, 255),
     model = {"models/player/gman_high.mdl"},
     description = [[]],
     weapons = {"weapon_cuff_rope", "surrender", "middlefinger", "facepunch"},
     command = "slaver",
     max = 1,
     salary = 120,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Криминальные профессии",
     vip = true,
 })

 TEAM_ASSASSIN = rp.addTeam("Ассасин", {
     color = Color(110, 110, 110, 255),
     model = {"models/player/ezio.mdl"},
     description = [[Ваша задача выполнять заказы безсшумно получая за это деньги.]],
     weapons = {"bens_detectivesystem", "ptp_cs_knife", "climb_swep", "swep_disguise_briefcase", "surrender", "middlefinger", "facepunch"},
     command = "assassin",
     max = 1,
     salary = 80,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     hitman = true,
     category = "Криминальные профессии",
     vip = true,
     PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
      end
  })

TEAM_VIPER = rp.addTeam("Viper", {
    color = Color(0, 50, 255, 255),
    model = {
    "models/kryptonite/black_widow_endgame/black_widow_endgame.mdl"
    },
    description = [[Профессиональный наёмник. ]],
    weapons = {"surrender", "facepunch", "middlefinger", "blink", "weapon_dmcscythe", "bens_detectivesystem"},
    command = "viper",
    max = 2,
    salary = 805,
    admin = 0,
    vote = false,
    hitman = true,
    candisguise = true,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasMCraftsItem("viper") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
     end
 })


 TEAM_SECKTA = rp.addTeam("Священник", {
    hidden = true,
    customCheck = function() return false end,
     color = Color(111, 54, 5, 255),
     model = {
         "models/player/monk.mdl"
     },
     description = [[Священник - представитель духовенства, одной из ступеней христианской церковной иерархии]],
     command = "adept",
     weapons = {"weapon_sveshenik", "surrender", "middlefinger", "facepunch"},
     max = 4,
     PlayerLoadout = function(ply)
         ply:SetHealth(100) -- ХП
     end,
     salary = 0,
     admin = 0,
     vote = false,
     hasLicense = false,
     candemote = true,
     category = "Мирные профессии",
 })


--TEAM_CLADMAN = rp.addTeam("Кладмен", {
--    color = Color(20, 150, 20, 255),
--    model = {
--        "models/player/Group01/female_02.mdl",
--        "models/player/Group01/female_01.mdl",
--        "models/player/Group01/male_01.mdl",
--        "models/player/Group01/male_03.mdl",
--        "models/player/Group01/male_09.mdl",
--        "models/player/Group01/male_07.mdl",
--        "models/player/Group01/male_08.mdl",
--        "models/player/Group02/male_02.mdl",
--     },
--    description = [[Кладмен - первая ступень в криминальном мире. У вас нет каких либо полномочий. Вы можете только лишь раскладывать закладки по городу и получать за это копейки.]],
--    weapons = {"surrender", "middlefinger", "facepunch"},
--    command = "cladman",
--    max = 0,
--    salary = 245,
--    admin = 0,
--    vote = false,
--    hasLicense = false,
--    candemote = true,
--    category = "Криминальные профессии",
--})

local sspa = {
    rp_bangclaw = {
        Vector(10371.972656, -3865.806641, 87.331497)
    }
}

  TEAM_SHADOW1 = rp.addTeam("Тень «Альфа»", {
    color = Color(20, 10, 20, 255),
    model = {
    "models/themaskedshooter/themaskedshooter.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "ptp_cs_m4", "ptp_cs_usp", "weapon_cuff_police"},
    command = "shadow1",
    max = 20,
    salary = 10,
    spawns = sspa,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Тени",
    customCheck = function(ply) return ply:HasMCraftsItem("shadow_set") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })

  TEAM_SHADOW2 = rp.addTeam("Тень «Ученый»", {
    color = Color(20, 10, 20, 255),
    model = {
    "models/themaskedshooter/themaskedshooter.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "ptp_cs_mp5", "ptp_cs_p228", "weapon_cuff_police"},
    command = "shadow2",
    max = 5,
    salary = 2,
    admin = 0,
    vote = false,
    spawns = sspa,
    hasLicense = false,
    candemote = true,
    category = "Тени",
    customCheck = function(ply) return ply:HasMCraftsItem("shadow_set") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })

TEAM_SHADOW3 = rp.addTeam("Тень «Генерал»", {
    color = Color(20, 10, 20, 255),
    model = {
    "models/themaskedshooter/themaskedshooter.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "weapon_cuff_police", "ptp_cs_m4", "ptp_cs_mac10", "m9k_1887winchester"},
    command = "shadow3",
    max = 1,
    salary = 1,
    admin = 0,
    vote = false,
    spawns = sspa,
    hasLicense = false,
    candemote = true,
    category = "Тени",
    customCheck = function(ply) return ply:HasMCraftsItem("shadow_set") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })

TEAM_MEI = rp.addTeam("Мэй", {
    color = Color(20, 255, 20, 255),
    model = {
    "models/player/Yuuka.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "sanctum2_sr", "sanctum2_smg"},
    command = "mei",
    max = 1,
    salary = 1,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasMCraftsItem("mei") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })

TEAM_ZOMB = rp.addTeam("Мутант", {
    color = Color(204, 18, 111, 255),
    model = {
    "models/player/zombie_classic.mdl"
    },
    description = [[]],
    weapons = {"weapon_fists"},
    restrictWeapons = true,
    command = "zomb",
    max = 3,
    salary = 1,
    spawns = {
        rp_bangclaw = {
            Vector(10180.590820, -3827.652588, 136.031250),
            Vector(10332.422852, -3606.091553, 136.031250),
            Vector(10040.858398, -3574.191895, 136.031250)
        }
    },
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
    customCheck = function(ply) return end,
    customCheckInfo = "НЕЛЬЗЯ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })

TEAM_UNDERTAKER = rp.addTeam("Гробовщик", {
    hidden = true,
    customCheck = function() return false end,
    color = Color(75, 75, 75, 255),
    model = {
    "models/player/Group02/male_02.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "unclen8_l115", "weapon_lordi_sledgehammer", "blink"},
    command = "UNDERTAKER",
    max = 1,
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })

TEAM_JASON = rp.addTeam("Джейсон", {
    color = Color(168, 50, 50, 255),
    model = {
    "models/player/Hostage/Hostage_04.mdl"
    },
    description = [[]],
    weapons = {"weapon_throwable_axe", "csgo_butterfly_slaughter", "csgo_karambit_lore", "weapon_lo_machete"},
    command = "jason",
    max = 1,
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    candisguise = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasMCraftsItem("jason") end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
         ply:SetMaxHealth(100)
         ply:SetHealth(100)
         ply:SetMaxArmor(100)
         ply:SetArmor(0)
     end
 })

 TEAM_PREDIK = rp.addTeam("Хищник", {
    color = Color(30, 17, 18),
    model = {
    "models/player/MH/armor.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "weapon_camo", "weapon_thehiddenblade"},
    command = "predik",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).predator end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_ISTREB = rp.addTeam("Истребитель", {
    color = Color(255, 36, 0),
    model = {
    "models/Justice/Helltaker/rstar/Justice/Justice.mdl",
     },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "stunstick", "unarrest_baton", "weapon_radio", "wep_jack_job_drpradio", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", "handcuffs"},
    command = "Istreb",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = true,
    spawns = policespawns,
    police = true,
    candemote = true,
    category = "Правительство",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).exterminator end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

 TEAM_WARMALE = rp.addTeam("Вермейл", {
    color = Color(55, 40, 59),
    model = {
    "models/hololive/YamadaLaplus.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "death_note", "moneychecker"},
    command = "warmale",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).vermeil end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_MERCK = rp.addTeam("Мерк", {
    color = Color(106, 22, 156),
    model = {
        "models/fbi_pack/fbi_02.mdl",
        "models/fbi_pack/fbi_01.mdl",
     },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "stunstick", "unarrest_baton", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", "handcuffs", "pist_deagon"},
    command = "Merck",
    max = 10,
    salary = 3000,
    admin = 0,
    vote = false,
    hasLicense = true,
    spawns = policespawns,
    police = true,
    candemote = true,
    category = "Правительство",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).merck end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

 TEAM_OSOBIST = rp.addTeam("Особист", {
    color = Color(30, 30, 30),
    model = {
    "models/player/rico/chefgestapo.mdl",
     },
    description = [[]],
    weapons = {"surrender", "m9k_lugeradm", "middlefinger", "stunstick", "unarrest_baton", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", "handcuffs"},
    command = "Osobist",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = true,
    spawns = policespawns,
    police = true,
    candemote = true,
    category = "Правительство",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).specialist end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

 TEAM_SANSIK = rp.addTeam("Sans", {
    color = Color(0, 142, 204),
    model = {
    "models/sansplayer/sansplayer.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "blink", "weapon_lordi_sledgehammer", "weapon_undertale_sans_admin_red"},
    command = "sansik",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).sans end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_DURA = rp.addTeam("Дурында", {
    color = Color(235, 52, 192, 255),
    model = {
    "models/player/dewobedil/maid_dragon/kanna/default_p.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "weapon_taser", "wii_wiimote", "m9k_lugeradm", "weapon_undertale_sans"},
    command = "dura",
    max = 10,
    salary = 15000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).dura end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

TEAM_ZAHVAT = rp.addTeam("Захватчица", {
    color = Color(255, 102, 255),
    model = {
    "models/durandal/honkai/durandal.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "moneychecker"},
    command = "zahvat",
    max = 10,
    salary = 2500,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasConfigAccess("job_captor") or (ply:GetNetVar('mb_products') or {}).captor end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

TEAM_TAGILLA = rp.addTeam("Tagilla", {
    color = Color(21, 23, 25),
    model = {
    "models/Griesmar_WorkShop/SMP/Penguin/Penguin_Player.mdl"
    },
    description = [[]],
    weapons = {"the_hand", "weapon_lordi_sledgehammer", "moneychecker"},
    command = "tagilla",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasConfigAccess("job_tagilla") or (ply:GetNetVar('mb_products') or {}).tagilla end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_MINATO = rp.addTeam("Минато", {
    color = Color(255, 153, 0, 255),
    model = {
        "models/player/demonic/minato.mdl"
    },
    description = [[]],
    weapons = {
        "weaponchecker",
        "facepunch",
        "arrest_baton",
        "unarrest_baton",
        "door_ram",
        "handcuffs",
        "minato_kunai"
    },
    command = "minato",
    max = 3,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = true,
    canrob = false,
    candemote = true,
    spawns = {
        rp_bangclaw = {
            Vector(4356.099121, -774.065369, 72.031250),
            Vector(4358.608887, -683.493164, 72.031250),
            Vector(4360.989746, -574.151733, 72.031250),
            Vector(4229.489258, -572.213623, 72.031250),
            Vector(4228.130371, -655.991272, 72.031250),
            Vector(4225.496582, -776.113831, 72.031250),
        }
    },
    police = true,
    category = "Правительство",
    customCheck = function(pPlayer)
        return pPlayer:GetMCasesClaimed()["job_minato"]
    end,
    CustomCheckFailMsg = "Эту профессию можно выбить из кейса, пропиши в чат /case чтобы открыть или нажми F2",
    customCheckInfo = "Кейсы",
    PlayerSpawn = function(pPlayer)
        pPlayer:SetMaxHealth(100)
        pPlayer:SetHealth(100)
        pPlayer:SetMaxArmor(100)
        pPlayer:SetArmor(0)

        timer.Simple(2, function()
            if IsValid(pPlayer) then
                pPlayer:SetRunSpeed(rp.cfg.RunSpeed)
                pPlayer.Megaspeed = 400
            end
        end)
    end
})

TEAM_REBECCA = rp.addTeam("Ребекка", {
    color = Color(207, 150, 216),
    model = {
        "models/dih/Rebecca.mdl"
    },
    description = [[]],
    weapons = {
        "surrender",
        "facepunch",
        "weapon_blanchammer",
        "moneychecker"
    },
    command = "rebecca",
    max = 3,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(pPlayer)
        return pPlayer:GetMCasesClaimed()["job_rebecca"]
    end,
    CustomCheckFailMsg = "Эту профессию можно выбить из кейса, пропиши в чат /case чтобы открыть или нажми F2",
    customCheckInfo = "Кейсы",
    PlayerSpawn = function(pPlayer)
        pPlayer:SetMaxHealth(100)
        pPlayer:SetHealth(100)
        pPlayer:SetMaxArmor(100)
        pPlayer:SetArmor(0)

        timer.Simple(2, function()
            if IsValid(pPlayer) then
                pPlayer:SetRunSpeed(rp.cfg.RunSpeed)
                pPlayer.Megaspeed = 400
            end
        end)
    end
})

TEAM_CHROMIUM = rp.addTeam("Хромиум", {
    color = Color(93, 86, 94),
    model = {
        "models/Killzone 3/Capture/Capture Trooper_playermodel.mdl"
    },
    description = [[]],
    weapons = {
        "bens_detectivesystem",
        "swep_disguise_briefcase",
        "surrender",
        "facepunch",
        "weapon_camo",
        "moneychecker"
    },
    command = "chromium",
    max = 3,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    canrob = true,
    candemote = true,
    hitman = true,
    category = "Криминальные профессии",
    customCheck = function(pPlayer)
        return pPlayer:GetMCasesClaimed()["job_chromium"]
    end,
    CustomCheckFailMsg = "Эту профессию можно выбить из кейса, пропиши в чат /case чтобы открыть или нажми F2",
    customCheckInfo = "Кейсы",
    PlayerSpawn = function(pPlayer)
        pPlayer:SetMaxHealth(100)
        pPlayer:SetHealth(100)
        pPlayer:SetMaxArmor(100)
        pPlayer:SetArmor(0)

        timer.Simple(2, function()
            if IsValid(pPlayer) then
                pPlayer:SetRunSpeed(rp.cfg.RunSpeed)
                pPlayer.Megaspeed = 400
            end
        end)
    end
})

TEAM_CRU = rp.addTeam("Агент ЦРУ", {
    color = Color(25, 25, 112),
    model = {
    "models/player/RAID/RAID_03.mdl",
     },
    description = [[]],
    weapons = {"bens_detectivesystem", "swep_disguise_briefcase", "stunstick", "unarrest_baton", "weapon_radio", "wep_jack_job_drpradio", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", "handcuffs", "pass_fbi"},
    command = "cru",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = true,
    spawns = policespawns,
    police = true,
    candemote = true,
    candisguise = true,
    category = "Правительство",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).cia end,
    customCheckInfo = "ЛИЧНАЯ",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

 TEAM_NEMEZIS = rp.addTeam("Немезис", {
    color = Color(0, 0, 255),
    model = {
    "models/gfl2/drhunter/peritya/peritya_r_pm.mdl",
     },
    description = [[]],
    weapons = {"surrender", "facepunch", "middlefinger", "stunstick", "unarrest_baton", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", "handcuffs", "pist_deagon"},
    command = "Nemezis",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = true,
    spawns = policespawns,
    police = true,
    candemote = true,
    category = "Правительство",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).nemesis end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

 TEAM_SHADOWGIRL = rp.addTeam("Shadow Girl", {
    color = Color(28, 28, 28),
    model = {
    "models/captainbigbutt/vocaloid/shadow_miku_append.mdl"
    },
    description = [[]],
    weapons = {"surrender", "weapon_lordi_sledgehammer", "money_checker", "blink"},
    command = "shadowgirl",
    max = 10,
    salary = 2000,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return ply:HasConfigAccess("job_shadowgirl") or (ply:GetNetVar('mb_products') or {}).shadowgirl end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_LITTLE = rp.addTeam("Little Evil", {
    color = Color(28, 28, 28),
    model = {
    "models/amni3d/inabakumori/inabakumori.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "money_checker", "weapon_mad_2b"},
    command = "little",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).little end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_KOKONA = rp.addTeam("Kokona Shiki", {
    color = Color(54, 179, 116),
    model = {
    "models/Jackal/honkai_impact/rstar/Jackal/Jackal.mdl"
    },
    description = [[]],
    weapons = {"surrender", "facepunch", "money_checker"},
    command = "kokona",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).kokona end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

 TEAM_REINA = rp.addTeam("Тритоновая Рейна", {
    color = Color(255, 20, 147),
    model = {
    "models/player/kuma/taliban_bomber.mdl"
    },
    description = [[]],
    weapons = {"pass_fbi", "facepunch", "swep_disguise_briefcase", "bens_detectivesystem"},
    command = "reina",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    candisguise = true,
    hasLicense = false,
    canrob = true,
    candemote = true,
    hitman = true,
    category = "Криминальные профессии",
    customCheck = function(ply) return (ply:GetNetVar('mb_products') or {}).reina end,
    customCheckInfo = "Личная",
    CustomCheckFailMsg = 'Это личная профессия. Для приобретения пройдите в телеграм',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
    end
 })

TEAM_SOVIET = rp.addTeam("Совет 108", {
    color = Color(48, 68, 171),
    model = {
    "models/player/RAID/RAID_03.mdl",
     },
    description = [[]],
    weapons = {"surrender", "middlefinger", "stunstick", "unarrest_baton", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", "handcuffs", "weapon_long_golden_revolver_admin"},
    command = "soviet",
    max = 10,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = true,
    spawns = policespawns,
    police = true,
    candemote = true,
    category = "Правительство",
    customCheck = function(ply) return ply:HasConfigAccess("job_soviet") or (ply:GetNetVar('mb_products') or {}).soviet end,
    customCheckInfo = "ЛИЧНАЯ",
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })

  TEAM_SUPERGIRL = rp.addTeam("Супергёрл", {
    color = Color(0, 153, 247, 255),
    model = {
    "models/DCLegends/Supergirl.mdl"
    },
    description = [[Профессия доступна за крафт.]],
    weapons = {"surrender", "facepunch", "middlefinger", "sm_weapon_homelander", "stunstick", "unarrest_baton", "weaponchecker", "moneychecker", "arrest_baton", "door_ram", "handcuffs"},
    command = "supergirl",
    max = 1,
    salary = 5000,
    vote = false,
    hasLicense = true,
    spawns = policespawns,
    police = true,
    candemote = true,
    category = "Правительство",
    customCheck = function(ply)
        local item = BATTLEPASS.GetMCraftsItem( 'Супергёрл' )
        return ply:HasMCraftsItem(item)
    end,
    customCheckInfo = "КРАФТ",
    CustomCheckFailMsg = 'Нет доступа!',
    PlayerSpawn = function(ply)
        ply:SetMaxHealth(100)
        ply:SetHealth(100)
        ply:SetMaxArmor(100)
        ply:SetArmor(0)

        timer.Simple(2, function()
            ply:SetRunSpeed(rp.cfg.RunSpeed)
            ply.Megaspeed = 400
        end)
     end
 })




--
-- Configs
--
-- Group Chat
rp.addGroupChat(TEAM_SUPERGIRL, TEAM_JUGGER, TEAM_POLICE, TEAM_CHIEF, TEAM_MAYOR, TEAM_SWAT, TEAM_CEOFBI, TEAM_FBI, TEAM_LSWAT, TEAM_POLICE2, TEAM_ISTREB, TEAM_BULL, TEAM_MINATO, TEAM_CRU, TEAM_OSOBIST, TEAM_NEMEZIS, TEAM_MERCK)
rp.addGroupChat(TEAM_HOBO, TEAM_HOBOKING)
-- Deault Team
rp.DefaultTeam = TEAM_CITIZEN

-- Police classes
rp.CivilProtection = {
    [TEAM_SUPERGIRL] = true,
    [TEAM_JUGGER] = true,
    [TEAM_MAYOR] = true,
    [TEAM_POLICE] = true,
    [TEAM_POLICE2] = true,
    [TEAM_CHIEF] = true,
    [TEAM_SWAT] = true,
    [TEAM_FBI] = true,
    [TEAM_CEOFBI] = true,
    [TEAM_LSWAT] = true,
    [TEAM_BULL] = true,
    [TEAM_SOVIET] = true,
    [TEAM_MINATO] = true,
    [TEAM_ISTREB] = true,
    [TEAM_CRU] = true,
    [TEAM_OSOBIST] = true,
    [TEAM_NEMEZIS] = true,
    [TEAM_MERCK] = true
}

-- Mayor
rp.MayorTeam = TEAM_MAYOR

-- Gov classes
rp.Government = {
    [TEAM_MAYOR] = true
}

TEAM_BARTENDER = rp.addTeam("Продавец алкоголя", {
    color = Color(184, 133, 62),
    model = {"models/player/Group02/male_02.mdl"},
    description = [[Откройте бар Micvol’s alco. Купите пустую станцию и отдельный запас алкоголя. Возьмите заправку на E и поднесите к своей станции. Наливайте напитки вручную: перелив тратит запас впустую. Передавайте готовые напитки посетителям и договаривайтесь о цене.]],
    weapons = {"surrender", "facepunch", "middlefinger"},
    command = "bartender",
    max = 3,
    salary = 245,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = true,
    category = "Мирные профессии",
})


