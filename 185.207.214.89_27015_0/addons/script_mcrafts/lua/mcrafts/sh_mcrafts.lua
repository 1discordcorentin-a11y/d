-- oink.industries
-- lua source: addons/script_mcrafts/lua/mcrafts/sh_mcrafts.lua
MCRAFTS_TYPES_GUN = 1
MCRAFTS_TYPES_PET = 2
MCRAFTS_TYPES_JOB = 3
MCRAFTS_TYPES_ACCESSORY = 4
MCRAFTS_TYPES_OTHER = 5
MCRAFTS_TYPES_EFFECT = 6
MCRAFTS_TYPES_TRAIL = 7
MCRAFTS_TYPES_AURA = 8
MCRAFTS_TYPES_ZONE = 9
MCRAFTS_TYPES_HEAD = 10
MCRAFTS_TYPES_NONE = 0

MCRAFTS_UPGRADETYPES_COMMON = 1
MCRAFTS_UPGRADETYPES_RARE = 2
MCRAFTS_UPGRADETYPES_OVERRARE = 3
MCRAFTS_UPGRADETYPES_EPIC = 4
MCRAFTS_UPGRADETYPES_LEGENDARY = 5

MCRAFTS_SUBTYPES_HAT = 1
MCRAFTS_SUBTYPES_FACE = 2
MCRAFTS_SUBTYPES_BODY = 3
MCRAFTS_SUBTYPES_BOOT = 4


MCrafts = MCrafts or {}

file.CreateDir("imgur")
local imgurCache, matPlaceholder = {}, Material("icon16/error.png")
function ImgurImage(filename, params)
    if (!filename || filename == "" || filename == " ") then return matPlaceholder end
    if (imgurCache[filename]) then return imgurCache[filename] end
    if (file.Exists("imgur/"..filename, "DATA")) then
        local mat = Material("data/imgur/"..filename, params)
        imgurCache[filename] = mat
        return mat
    end

    http.Fetch("https://i.imgur.com/"..filename, function(body)
        file.Write("imgur/"..filename, body)
        if (file.Exists("imgur/"..filename, "DATA")) then
            imgurCache[filename] = Material("data/imgur/"..filename, params)
        end
    end)

    return imgurCache[filename] || matPlaceholder
end



MCrafts.lists = {//MCrafts.lists or
     {
         name = "Маска берсерка",
         uid = "berserker_mask",
         craftDisabled = true,
         costs = {rub = 99, game = 5000000, repair_rub = 99, repair_game = 5000000},
         icon = WebMaterial("mcrafts/berserker_mask.png", "smooth noclamp"),
         description = "Эта легендарная маска, которая принадлежала самому сильному воину, но она он отправил её на мир смертных и достанется эта маска только избранным! ",
         type = MCRAFTS_TYPES_ACCESSORY,
         subtype = MCRAFTS_SUBTYPES_HAT,
         chance = 6,
         minprice = 400,
         target = "BerserkMask",
         ////time = 15,
         callback = function(ply)
         end,
         upgrades = {
              {
                   type = MCRAFTS_UPGRADETYPES_COMMON,
                   costs = {rub = 65, game = 1000000},
                   name = "+ 50 к броне",
                   color = Color(20, 190, 25),
                   description = "Дает +50 к текущей броне",
                   callback = function(ply)
                        ply:SetArmor(ply:Armor() + 50)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_RARE,
                   costs = {rub = 65, game = 1500000},
                   name = "+100 к хп",
                   color = Color(20, 140, 255),
                   description = "Дает +100 к текущему здоровью",
                   callback = function(ply)
                        ply:SetHealth(ply:Health() + 100)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_LEGENDARY,
                   costs = {rub = 95, game = 2000000},
                   name = "Регенерация",
                   color = Color(20, 0, 255),
                   description = "Восстанавливает 15 хп в секунду",
                   callback = function(ply)
                        //if timer.Exists(ply:SteamID64().."berserk") then //timer.Remove(ply:SteamID64().."berserk") end
                        timer.Create(ply:Name().."berserk", 1, 15, function()
                             if eventmenu and eventmenu.EffectsDisabled(ply) then return end
                             if !ply:GetMCraftsEquiped("BerserkMask") then return end //timer.Exists(ply:SteamID64().."berserk") then //timer.Remove(ply:SteamID64().."berserk")
                             if ply:Health() + 15 >= ply:GetMaxHealth() then return end
                             ply:SetHealth(ply:Health() + 15)
                        end)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_EPIC,
                   costs = {rub = 65, game = 3000000},
                   name = "Поджог",
                   color = Color(20, 10, 255),
                   description = "Поджигает цель с вероятностью 30%",
                   callback = function(ply) ply.shouldignite = 10 end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_LEGENDARY,
                   costs = {rub = 49, game = 3000000},
                   name = "Увеличение скорости",
                   color = Color(20, 45, 255),
                   description = "Увеличивает текущую скорость",
                   callback = function(ply)
                        local speed =  190
                        //if //timer.Exists(ply:SteamID64().."speed") then //timer.Remove(ply:SteamID64().."speed") end
                        timer.Create(ply:Name().."speed", 1, 0, function()
                             if eventmenu and eventmenu.EffectsDisabled(ply) then return end
                             if !ply:GetMCraftsEquiped("BerserkMask") then return end//timer.Exists(ply:SteamID64().."speed") then ply:SetRunSpeed(speed) //timer.Remove(ply:SteamID64().."speed")
                             if (ply.Megaspeed or 0) <= 400 then
                                ply:SetRunSpeed(400)
                                ply.Megaspeed = 400
                             end 
                        end)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_LEGENDARY,
                   costs = {rub = 145, game = 3000000},
                   name = "Бессмертие",
                   color = Color(20, 45, 255),
                   description = "Дает временное бессмертие каждые 5мин",
                   callback = function(ply)

                   end
              }
         }
    },
    {
         name = "Плащ бога",
         uid = "god_cape",
         craftDisabled = true,
         costs = {rub = 89, game = 5000000, repair_rub = 99, repair_game = 5000000},
         icon = WebMaterial("mcrafts/god_cape.png", "smooth noclamp"),
         description = "Единственная вещь, оставшаяся от самого Бога. Составляет идеальную пару с маской, заполучив этот плащ вас никто не сможет остановить!",
         type = MCRAFTS_TYPES_ACCESSORY,
         subtype = MCRAFTS_SUBTYPES_BODY,
         chance = 6,
         minprice = 400,
         target = "GodCape",
         callback = function(ply)

         end,
         upgrades = {
              {
                   type = MCRAFTS_UPGRADETYPES_COMMON,
                   costs = {rub = 65, game = 1000000},
                   name = "+50 к броне",
                   color = Color(20, 190, 25),
                   description = "Дает +50 к текущей броне",
                   callback = function(ply)
                        ply:SetArmor(ply:Armor() + 50)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_RARE,
                   costs = {rub = 65, game = 1500000},
                   name = "+100 к хп",
                   color = Color(20, 140, 255),
                   description = "Дает +100 к текущему здоровью",
                   callback = function(ply)
                        ply:SetHealth(ply:Health() + 100)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_OVERRARE,
                   costs = {rub = 95, game = 2000000},
                   name = "Регенерация",
                   color = Color(20, 0, 255),
                   description = "Восстанавливает 15 хп в секунду",
                   callback = function(ply)
                        //if //timer.Exists(ply:SteamID64().."god") then //timer.Remove(ply:SteamID64().."god") end
                        timer.Create(ply:SteamID64().."god", 1, 0, function()
                             if eventmenu and eventmenu.EffectsDisabled(ply) then return end
                             if !ply:GetMCraftsEquiped("GodCape") then return end //timer.Exists(ply:SteamID64().."god") then //timer.Remove(ply:SteamID64().."god")
                             if ply:Health() + 15 >= ply:GetMaxHealth() then return end
                             ply:SetHealth(ply:Health() + 15)
                        end)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_EPIC,
                   costs = {rub = 65, game = 3000000},
                   name = "Вампиризм",
                   color = Color(20, 10, 255),
                   description = "Дает часть от хп жертвы",
                   callback = function(ply) ply.shouldvampire = true end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_LEGENDARY,
                   costs = {rub = 65, game = 3000000},
                   name = "Улучшение",
                   color = Color(20, 45, 255),
                   description = "Увеличивает прыжок",
                   callback = function(ply)
                        ply:SetJumpPower(400)
                   end
              },
              {
                   type = MCRAFTS_UPGRADETYPES_LEGENDARY,
                   costs = {rub = 90, game = 3000000},
                   name = "Улучшение",
                   color = Color(20, 45, 255),
                   description = "Увеличивает текущую броню",
                   callback = function(ply)
                        local armor = ply:Armor() - ply:Armor() / 100 * 5
                        ply:Armor(ply:Armor() + armor)
                        ply:SetMaxArmor(ply:Armor() + armor)
                   end
              }
         }
    },
    {
       name = "Броня джаггернаута",
       uid = "jagger_armor",
       costs = {rub = 49, game = 5000000, repair_rub = 99, repair_game = 5000000},
       icon = ImgurImage("WlxLtw2.png"),
       description = "Единственная броня, что может выдержать огромное количество пуль. Может быть она и тяжёлая, но ничего лучше нет для вашей безопасности.",
       type = MCRAFTS_TYPES_ACCESSORY,
       subtype = MCRAFTS_SUBTYPES_BODY,
       chance = 6,
       minprice = 400,
       blocked = true,
       target = "Jagger",
       callback = function(ply)

       end,
       upgrades = {
            {
                 type = MCRAFTS_UPGRADETYPES_COMMON,
                 costs = {rub = 5, game = 1500000},
                 name = "Увеличение  брони",
                 color = Color(20, 190, 25),
                 description = "Увеличивает броню на 50",
                 callback = function(ply) ply:SetArmor(ply:Armor() + 50) end
            },
            {
                 type = MCRAFTS_UPGRADETYPES_RARE,
                 costs = {rub = 5, game = 2000000},
                 name = "Увеличение  брони",
                 color = Color(20, 190, 25),
                 description = "Увеличивает броню на 150",
                 callback = function(ply) ply:SetArmor(ply:Armor() + 150) end
            },
            {
                 type = MCRAFTS_UPGRADETYPES_OVERRARE,
                 costs = {rub = 10, game = 3000000},
                 name = "Увеличение  брони",
                 color = Color(20, 190, 25),
                 description = "Увеличивает броню на 300",
                 callback = function(ply) ply:SetArmor(ply:Armor() + 300) end
            },
            {
                 type = MCRAFTS_UPGRADETYPES_EPIC,
                 costs = {rub = 10, game = 3000000},
                 name = "Увеличение  брони",
                 color = Color(20, 190, 25),
                 description = "Увеличивает броню на 450",
                 callback = function(ply) ply:SetArmor(ply:Armor() + 450) end
            },
            {
                 type = MCRAFTS_UPGRADETYPES_LEGENDARY,
                 costs = {rub = 10, game = 3000000},
                 name = "Улучшение",
                 color = Color(20, 45, 255),
                 description = "Увеличение своей брони на 10%",
                 callback = function(ply) ply:SetArmor(ply:Armor() + (ply:Armor() - ply:Armor() / 100 * 10)) end
            },
            {
                 type = MCRAFTS_UPGRADETYPES_LEGENDARY,
                 costs = {rub = 15, game = 3000000},
                 name = "Улучшение",
                 color = Color(20, 45, 255),
                 description = "Восстанавливает 15 брони в секунду",
                 callback = function(ply)
                      timer.Create(ply:SteamID64().."reactive", 1, 0, function()
                             if eventmenu and eventmenu.EffectsDisabled(ply) then return end
                           if ply:Armor() < 50 or ply:Armor() < 1000 then
                                ply:SetArmor(ply:Armor() + 15)
                           end
                      end)
                 end
            }
       }
    },
    {
       name = "Темный лорд",
       uid = "dark_lord",
       costs = {rub = 399, game = 15000000, repair_rub = 99, repair_game = 5000000},
       icon = WebMaterial("mcrafts/dark_lord.png", "smooth noclamp"),
       description = " Вы единственный в своём роде повелитель тьмы. Вы имеете гораздо большую скорость бега, а так же высоту прыжка. В своем распоряжении у вас есть Kainess Sword, который подчиняется полностью вам, защищая вас от пуль и нанося колоссальный урон по жертве, отправляя ее в ад. Не забудьте открыть правила, там расписано всё про профессию.",
       type = MCRAFTS_TYPES_JOB,
       chance = 4,
       minprice = 2500,
       target = "GodCape",
       ////time = 10,
       callback = function(ply)

       end
    },
    {
       name = "Viper",
       uid = "viper",
       costs = {rub = 99, game = 7000000, repair_rub = 99, repair_game = 7000000},
       chance = 20,
       minprice = 1200,
       icon = WebMaterial("mcrafts/viper.png", "smooth noclamp"),
       description = "Вы контрактный специалист-химик из США. Вы искусно владеете своим оружием-косой, а так же своей способностью - блинком (мгновенная телепортация в любые места).  Вы выполняете заказы на различных людей с целью получения средств на свою прокачку. Не забудьте открыть правила, там расписано всё про профессию.",
       type = MCRAFTS_TYPES_JOB,
       callback = function(ply)
       end
    },
    {
         name = "Кибер мафия",
         uid = "cyber_mafia",
         costs = {rub = 99, game = 7000000, repair_rub = 99, repair_game = 7000000},
         chance = 20,
         minprice = 1200,
         icon = WebMaterial("mcrafts/cyber_mafia.png", "smooth noclamp"),
         description = "Вы робот, боевой механизм, созданный, чтобы покорить криминальный мир. Для этого, в вашем распоряжении имеется легендарная Гаусс-пушка, граната-купол, а также транквилизатор для лечения. Ваши робо-конечности увеличивают вашу дальность прыжка и скорость бега. Не забудьте открыть правила, там расписано всё про профессию.",
         type = MCRAFTS_TYPES_JOB,
         callback = function(ply)
         end
    },
    {
         name = "Бульдозер",
         uid = "bulldozer",
         costs = {rub = 49, game = 7000000, repair_rub = 99, repair_game = 7000000},
         icon = WebMaterial("mcrafts/bulldozer.png", "smooth noclamp"),
         chance = 20,
         minprice = 900,
         description = 'Бульдозер - Это ходячая тяжелая броня спецназа. Они носят военные ультра прочные костюмы, типичные для саперных отрядов, благодаря которым способны "впитать в себя" неимоверное количество урона, а так же у вас колоссальное кол-во хп. Не забудьте открыть правила, там расписано всё про профессию.',
         type = MCRAFTS_TYPES_JOB,
         callback = function(ply)
         end
    },
    {
         name = "Plasma grenade",
         uid = "plasma_grenade",
         costs = {rub = 129, game = 1000000, repair_rub = 99, repair_game = 1000000},
         minprice = 500,
         icon = WebMaterial("mcrafts/plasma_grenade.png", "smooth noclamp"),
         description = "граната в стиле киберпанк, которая при контакте сильно разрывается синим пламенем и наносит огромный урон.",
         chance = 60,
         type = MCRAFTS_TYPES_GUN,
         //time = 10,
         chance = 60,
         blocked = false,
         target = "weapon_plasmanade",
         callback = function(ply)
         end
    },
    {
         name = "Гантелька",
         uid = "dumbbell",
         costs = {rub = 29, game = 1000000, repair_rub = 99, repair_game = 1000000},
         icon = WebMaterial("mcrafts/dumbbell.png", "smooth noclamp"),
         description = "50 килограмм чистого железа. В свободное время можно подкачаться, а в остальное... тут мы умолчим.",
         type = MCRAFTS_TYPES_GUN,
         chance = 10,
         minprice = 200,
          ///time = 10,
         chance = 60,
         target = "weapon_dumbbell",
         callback = function(ply)
         end,

    },
    {
         name = "",
         costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
         icon = ImgurImage(""),
         description = " ",
         blocked = true,
         type = MCRAFTS_TYPES_NONE,
         callback = function(ply)
         end
    },
    {
         name = "Набор организации Тень",
         uid = "shadow_set",
         costs = {rub = 30, game = 7000000, repair_rub = 99, repair_game = 1000000},
         icon = WebMaterial("mcrafts/shadow_set.png", "smooth noclamp"),
         minprice = 200,
         description = "Друг, да ты, именно ты, сможешь получить доступ к данному уникальному набору и творить хаус в городе постоянно создавая мутантов.",
         chance = 20,
         type = MCRAFTS_TYPES_JOB,
         callback = function(ply)
         end
    },
    {
         name = "Лазерный лук",
         uid = "laser_bow",
         costs = {rub = 499, game = 50000000, repair_rub = 99, repair_game = 1000000},
         icon = ImgurImage("m5Rqvyo.png"),
         blocked = true,
         description = " ",
         chance = 10,
         target = "weapon_chargebow",
         type = MCRAFTS_TYPES_GUN,
         callback = function(ply)
         end
    },
    {
         name = "Мэй",
         uid = "mei",
         costs = {rub = 399, game = 15000000, repair_rub = 99, repair_game = 1000000},
         minprice = 2500,
         icon = WebMaterial("mcrafts/mei.png", "smooth noclamp"),
         description = "Организация “Тень” вывела новый штамм вируса и с помощью него создало уникальное создание. Мей как обычная девушка 19 лет, но она не чувствует боли и ей не присуждено чувствовать эмоции, спустя время она обрела свой собственный разум и получила артефакт зонтик.",
         type = MCRAFTS_TYPES_JOB,
         chance = 4,
         callback = function(ply)
         end
    },
    {
         name = "Мина",
         uid = "mina",
         costs = {rub = 499, game = 35000000, repair_rub = 99, repair_game = 1000000},
         icon = ImgurImage("uXsOpbD.png"),
         description = " ",
         chance = 20,
         minprice = 2500,
         blocked = true,
         target = "sanctum2_mine",
         type = MCRAFTS_TYPES_GUN,
         callback = function(ply)
         end
    },
    {
         name = "Плазменный гранатомет",
         uid = "plasma_grenade_old",
         costs = {rub = 499, game = 35000000, repair_rub = 99, repair_game = 1000000},
         icon = ImgurImage("4mVWULB.png"),
         description = " ",
         chance = 6,
         blocked = true,
         target = "sanctum2_bc",
         type = MCRAFTS_TYPES_GUN,
         callback = function(ply)
         end
    },
    {
         name = "Плазменная винтовка",
         uid = "plasma_rifle",
         costs = {rub = 499, game = 35000000, repair_rub = 99, repair_game = 1000000},
         icon = ImgurImage("qdtdYP0.png"),
         description = " ",
         chance = 6,
         blocked = true,
         target = "sanctum2_sr",
         type = MCRAFTS_TYPES_GUN,
         callback = function(ply)
         end
    },
    {
         name = "Квантумный гранатомет",
         uid = "quantum_launcher",
         costs = {rub = 499, game = 35000000, repair_rub = 99, repair_game = 1000000},
         icon = ImgurImage("1i1kGjl.png"),
         description = " ",
         chance = 6,
         blocked = true,
         target = "sanctum2_rex",
         type = MCRAFTS_TYPES_GUN,
         callback = function(ply)
         end
    },
    {
       name = "SMG Ультра",
       uid = "smg_ultra",
       costs = {rub = 499, game = 35000000, repair_rub = 99, repair_game = 1000000},
       icon = ImgurImage("PfWHmGV.png"),
       description = " ",
       chance = 6,
       blocked = true,
       target = "sanctum2_smg",
       type = MCRAFTS_TYPES_GUN,
       callback = function(ply)
       end
    },
    {
       name = "Purple haze",
       uid = "purple_haze",
       costs = {rub = 199, game = 15000000, repair_rub = 99, repair_game = 1000000},
       icon = ImgurImage("twMn959.png"),
       description = " ",
       chance = 4,
       blocked = true,
       target = "",
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
            ply:SetAccessoryCust()
       end
    },
    {
       name = " ",
       uid = "item",
       costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
       icon = ImgurImage(""),
       chance = 20,
       blocked = true,
       description = " ",
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
    },
     {
       name = "Гробовщик",
       uid = "gravedigger",
       craftDisabled = true,
       costs = {rub = 399, game = 15000000, repair_rub = 99, repair_game = 1000000},
       icon = WebMaterial("mcrafts/gravedigger.png", "smooth noclamp"),
       description = "Странное создание в точности повторяющее облик человека, он не знает где он, кто он. Единственная поставленная задача - искать могилы. Имеет при себе неплохую кувалду, и способности к телепортации на небольшое расстояние из за мутационных генов.",
       chance = 4,
       minprice = 2500,
       type = MCRAFTS_TYPES_JOB,
       callback = function(ply)
       end
     },
     {
       name = "Джейсон",
       uid = "jason",
       costs = {rub = 29, game = 1500000, repair_rub = 99, repair_game = 1000000},
       icon = WebMaterial("mcrafts/jason.png", "smooth noclamp"),
       minprice = 200,
       description = "Тот самый легендарный маньяк вернулся (ну или не очень легендарный). маньяк-убийца, известный кровавыми способами расправ над жертвами. «Фирменное» орудие убийства — мачете. Не чувствует жалости, его главная задача издеваться над жертвой и впоследствии убить. ",
       chance = 40,
       type = MCRAFTS_TYPES_JOB,
       callback = function(ply)
       end
     },

     {
       name = "Набор анимаций",
       uid = "anim_set",
       costs = {rub = 30, game = 5000000, repair_rub = 99, repair_game = 1000000},
       icon = WebMaterial("mcrafts/anim_set.png", "smooth noclamp"),
       description = " ",
       chance = 70,
       minprice = 250,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Рио",
       uid = "rio",
       costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/rio.png", "smooth noclamp"),
       nogame = true,
       minprice = 1000,
       description = "ей, это что модель той самой восьмиклассницы из старшей школы в Японии? Попробуй получить ее, и отбоя от любителей аниме не будет.",
       target = "models/blacksurvival_nk/rio/rio_bs.mdl",
       chance = 4,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
    },
     {
       name = "Рюко Матой",
       uid = "ryuko_matoi",
       costs = {rub = 90, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/ryuko_matoi.png", "smooth noclamp"),
       nogame = true,
       description = "Убить или быть убитым, слышал такое? При выборе данной модели ты должен понимать что это означает.",
       target = "models/player/Ryuko.mdl",
       chance = 20,
       minprice = 1000,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Диппер",
       uid = "dipper",
       costs = {rub = 399, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/dipper.png", "smooth noclamp"),
       nogame = true,
       description = "Ты станешь тем самым 12 летним пацаном который разгадывает разные загадки, ну и уменьшишься в размерах.",
       target = "models/Nya/dipper.mdl",
       chance = 4,
       minprice = 1900,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Девочка зайка",
       uid = "bunny_girl",
       costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/bunny_girl.png", "smooth noclamp"),
       nogame = true,
       description = "Мимимишная тянка в колготках не оставит тебя равнодушным, о, да она еще и в костюме зайки.",
       target = "models/pacagma/seishun_buta_yarou_wa_bunny_girl_senpai_no_yume_wo_minai/mai_sakurajima_bunny/mai_sakurajima_bunny_player.mdl",
       chance = 4,
       minprice = 1000,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Люси",
       uid = "lucy",
       costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/lucy.png", "smooth noclamp"),
       nogame = true,
       description = "Вот это сис… ХМ, имеется ввиду прикольно выглядишь.",
       target = "models/player/dewobedil/maid_dragon/lucoa/default_p.mdl",
       chance = 20,
       minprice = 1000,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Кот",
       uid = "cat",
       costs = {rub = 49, game = 0, repair_rub = 0, repair_game = 0},
       icon = ImgurImage("KVAytVf.png"),
       nogame = true,
       blocked = true,
       description = "Поздравляю, с этого моменты ты кот, иди занимайся своими кошачьими делами и не забудь поспать на клавиатуре.",
       target = "models/Luria/Night_in_the_Woods/Playermodels/Mae.mdl",
       chance = 4,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Уолтер Вайт",
       uid = "walter_white",
       costs = {rub = 49, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/walter_white.png", "smooth noclamp"),
       nogame = true,
       description = "Ты лысый и суровый мужик, что еще нужно для счастья?",
       target = "models/Agent_47/agent_47.mdl",
       chance = 20,
       minprice = 700,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Сочная Блондинка",
       uid = "blonde_girl",
       costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/blonde_girl.png", "smooth noclamp"),
       nogame = true,
       description = "Я был не против если бы она сбила меня на порше…",
       target = "models/Player_ZssSamusU.mdl",
       chance = 4,
       nogame = true,
       minprice = 1000,
       type = MCRAFTS_TYPES_OTHER,
       callback = function(ply)
       end
     },
     {
       name = "Ракета",
       uid = "rocket_pet",
       costs = {rub = 49, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/rocket_pet.png", "smooth noclamp"),
       description = "Ты бы хотел запустить ее в своего друга? Это неплохая идея… Так ведь?",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('rocket')
       end
     },
     {
       name = "Сканер",
       uid = "scanner_pet",
       costs = {rub = 69, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/scanner_pet.png", "smooth noclamp"),
       description = "Сканирует тебя на наличие денег, бери не пожалеешь)))",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('scanner')
       end
     },
     {
       name = "Кубик рубика",
       uid = "rubic_pet",
       costs = {rub = 89, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/rubic_pet.png", "smooth noclamp"),
       description = "Собери его, либо он соберет тебя.",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('rubic')
       end
     },
     {
       name = "Гунгнир",
       uid = "gungnir_pet",
       costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/gungnir_pet.png", "smooth noclamp"),
       description = "Красная вилка? А не, это же длинное копье? Или же все таки вилка.",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('gungnir')
       end
     },
     {
       name = "Истребутель",
       uid = "samolet_pet",
       costs = {rub = 49, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/samolet_pet.png", "smooth noclamp"),
       description = " ",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('samolet')
       end
     },
     {
       name = "Kaine Sword",
       uid = "kaine_pet",
       costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/kaine_pet.png", "smooth noclamp"), // "5bET52R.png"
       description = "Мини версия легендарного меча, с ней ты будешь изумительно прекрасен.",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('kaine')
       end
     },
     {
       name = "Бомбочка",
       uid = "bomb_pet",
       costs = {rub = 89, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/bomb_pet.png", "smooth noclamp"),
       description = "Неплохое средство для устранения конфликтов.",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('bomb')
       end
     },
     {
       name = "Ховербол",
       uid = "hover_pet",
       costs = {rub = 49, game = 0, repair_rub = 0, repair_game = 0},
       icon = WebMaterial("mcrafts/hover_pet.png", "smooth noclamp"),
       description = "Похоже оно как то связано с темной материей, ну либо черной дырой, выбирай что тебе по душе.",
       chance = 4,
       nogame = true,
       minprice = 700,
       type = MCRAFTS_TYPES_PET,
       callback = function(ply)
          ply:CustPet('hover')
       end
     },

     {
       name = "",
       costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
       icon = ImgurImage(""),
       description = " ",
       blocked = true,
       type = MCRAFTS_TYPES_NONE,
       callback = function(ply)
       end
     },

     {
        name = "",
        costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
        icon = ImgurImage(""),
        description = " ",
        blocked = true,
        type = MCRAFTS_TYPES_NONE,
        callback = function(ply)
        end
     },
      {
        name = "",
        costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
        icon = ImgurImage(""),
        description = " ",
        blocked = true,
        type = MCRAFTS_TYPES_JOB,
        callback = function(ply)
        end
     },

     {
       name = "Легион",
       uid = "legion",
       costs = {rub = 399, game = 0, repair_rub = 0, repair_game = 0},
       minprice = 2500,
       icon = WebMaterial("mcrafts/legion.png", "smooth noclamp"), // "5bET52R.png"
       description = "Славится своей жестокостью, машина из параллельной вселенной, имеет огромный запас HP и AR. По предположениям должен был быть построен в 2026 году. ",
       chance = 4,
       nogame = true,
       type = MCRAFTS_TYPES_JOB,
       callback = function(ply)
       end
     },

     {
        name = "",
        costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
        icon = ImgurImage(""),
        description = " ",
        blocked = true,
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Адам",
        uid = "adam",
        costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/adam.png", "smooth noclamp"),
        description = "Кто ты по жизни? Теперь ты будешь каким то беловолосым мужиком.",
        nogame = true,
        chance = 20,
        minprice = 1000,
        target = "models/Eva.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Nier: Automata 2B",
        uid = "nier_2b",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/nier_2b.png", "smooth noclamp"),
        description = "Как же хочется разнести весь мир, вот бы была такая возможность... ну мечты это же не плохо?",
        nogame = true,
        chance = 4,
        minprice = 1400,
        target = "models/jazzmcfly/neir/2b/2b.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Snoop Dogg",
        uid = "snoop_dogg",
        costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/snoop_dogg.png", "smooth noclamp"),
        description = "Раскуримся где нибудь в подворотне или у какого то левого мужика и потом пойдем писать треки.",
        nogame = true,
        minprice = 1000,
        chance = 20,
        target = "models/player/voikanaa/snoop_dogg.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Undertale Sans",
        uid = "undertale_sans",
        costs = {rub = 399, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/undertale_sans.png", "smooth noclamp"),
        description = "Стань реальным скелетом, это не проблема при нынешних технологиях, ну или это не совсем технологии...",
        nogame = true,
        chance = 4,
        minprice = 1900,
        target = "models/sansplayer/sansplayer.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Тенген Узуи",
        uid = "tengen_uzui",
        costs = {rub = 399, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/tengen_uzui.png", "smooth noclamp"),
        description = "У тебя по идее есть 2 кинжала для того чтобы разнести всех демонов в этом мире, но по сути ты обычный накаченный анимешник.",
        nogame = true,
        chance = 4,
        minprice = 1900,
        target = "models/Tengen/Tengen.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Фейтан",
        uid = "feitan",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/feitan.png", "smooth noclamp"),
        description = "Здесь пауки, мы поколение, со мной редан",
        nogame = true,
        chance = 20,
        minprice = 1400,
        target = "models/feitan00_bane.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Yuno Gasai",
        uid = "yuno_gasai",
        costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/yuno_gasai.png", "smooth noclamp"),
        description = "Полюби типа, а потом вынеси его девушку, а еще, не забудь взять с собой нож",
        nogame = true,
        chance = 20,
        minprice = 1000,
        target = "models/player/yuno_gasai.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Zero Two",
        uid = "zero_two",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/zero_two.png", "smooth noclamp"),
        description = "ВТФ че у нее с таблом? Она че раскумарилась где то? Кто нибудь наденьте пакет ей на голову.",
        nogame = true,
        chance = 4,
        minprice = 1400,
        target = "models/CyanBlue/DarlingFranxx/ZeroTwo/ZeroTwo.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Zhongli",
        uid = "zhongli",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/zhongli.png", "smooth noclamp"),
        description = "Чин чан чен чин геншин, или че это такое? Будь пацаном из аниме, ну либо он будет тобой.",
        nogame = true,
        chance = 4,
        minprice = 1400,
        target = "models/cyanblue/genshin_impact/zhongli/zhongli.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Re:Zero",
        uid = "rezero_emilia",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/rezero_emilia.png", "smooth noclamp"),
        description = "НЕЕЕЕЕТ, я люблю Эмилию.",
        nogame = true,
        chance = 4,
        minprice = 1400,
        target = "models/Maximo/rezero/emilia_playermodel.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Neptunia",
        uid = "neptunia_irisheart",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/neptunia_irisheart.png", "smooth noclamp"),
        description = "Хз, вроде ты попал в киберпанк, а вроде тот же гмод, ну иди и выбей ее, давай же.",
        nogame = true,
        chance = 4,
        minprice = 1400,
        target = "models/neptunia/player/irisheart.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Reisen Udongein",
        uid = "reisen_udongein",
        costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/reisen_udongein.png", "smooth noclamp"),
        description = "Че за? Че у них с именами, какие рейзин ундоген, это че название дошика?",
        nogame = true,
        chance = 20,
        minprice = 1000,
        target = "models/reisen/reisen_leisure.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Spacesuit",
        uid = "spacesuit",
        costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/spacesuit.png", "smooth noclamp"),
        description = "О да, отправляйся на орбиту юпитера вместе со мной, можно просто так, а можно и под трипом.",
        nogame = true,
        chance = 20,
        minprice = 1000,
        target = "models/player/spacesuit.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "BigBabyTape",
        uid = "big_baby_tape",
        costs = {rub = 99, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/big_baby_tape.png", "smooth noclamp"),
        description = "Эй гений, когда нью альбом с Кизару? Выбей его и запиши треки, уже 100500 лет ждем.",
        nogame = true,
        minprice = 1000,
        chance = 20,
        target = "models/player/big_baby_tape.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "NosTras",
        uid = "nostras",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/nostras.png", "smooth noclamp"),
        description = "Увернись от пули, либо пуля отвернется от такого как ты.",
        nogame = true,
        chance = 4,
        minprice = 1400,
        target = "models/player/cheddar/mcnd/karter_ethik.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Travis Scott",
        uid = "travis_scott",
        costs = {rub = 299, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/travis_scott.png", "smooth noclamp"),
        description = "Давай, давай, купи этого сочного мужика, посмотри на его пресс, он же шикарен, разве я не прав?",
        nogame = true,
        chance = 4,
        minprice = 1700,
        target = "models/player/fortnite/tscott/tscott.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "",
        costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
        icon = ImgurImage(""),
        description = " ",
        blocked = true,
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Jackal",
        uid = "jackal",
        costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
        icon = ImgurImage(""),
        description = " ",
        blocked = true,
        p = true,
        type = MCRAFTS_TYPES_OTHER,
        target = "models/jackal/honkai_impact/rstar/jackal/jackal.mdl",
        callback = function(ply)
        end
     },
     {
        name = "Kaneki Ken",
        uid = "kaneki_ken",
        costs = {rub = 299, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/kaneki_ken.png", "smooth noclamp"),
        description = 'Ты чувствуешь себя Dead Insideom? Справся со своим вторым "я" и иди становись настоящим zxc гулем!',
        nogame = true,
        chance = 4,
        minprice = 3000,
        target = "models/hopwire/tokyoghoul/KanekiTorturePM.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Satoru Gojo",
        uid = "satoru_gojo",
        costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/satoru_gojo.png", "smooth noclamp"),
        description = "И глазом не успеешь моргнуть пока он сделает свои грязные делишки)",
        nogame = true,
        chance = 10,
        minprice = 1000,
        target = "models/gojo_kuroso.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Ghoul Noro",
        uid = "ghoul_noro",
        costs = {rub = 239, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/ghoul_noro.png", "smooth noclamp"),
        description = "Самый таинственный гуль из всех. Как же ему удается постоянно регенерироваться!?",
        nogame = true,
        chance = 10,
        minprice = 3000,
        target = "models/kryptonite/noro/noro.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "",
        costs = {rub = 0, game = 0, repair_rub = 0, repair_game = 0},
        icon = ImgurImage(""),
        description = " ",
        blocked = true,
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Suzuya Juzo",
        uid = "suzuya_juzo",
        costs = {rub = 329, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/suzuya_juzo.png", "smooth noclamp"),
        description = "Одновременно милый и очень сильный паренек!.... А может девочка?",
        nogame = true,
        chance = 4,
        minprice = 3000,
        target = "models/player/RainBee/TG/Suzuya.mdl",
        type = MCRAFTS_TYPES_OTHER,
        callback = function(ply)
        end
     },
     {
        name = "Archer Crossbow",
        uid = "archer_crossbow",
        costs = {rub = 499, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/archer_crossbow.png", "smooth noclamp"),
        description = "Модифицированный арбалет, который может свободно зацеплять за любую поверхность и летать. А так же имеет в своем арсенале горящие и разрывные патроны.",
        nogame = true,
        chance = 4,
        minprice = 1500,
        target = "weapon_archerxbow",
        type = MCRAFTS_TYPES_GUN,
        callback = function(ply)
        end
     },
     {
        name = "Molotov Cocktail",
        uid = "molotov_cocktail",
        costs = {rub = 399, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/molotov_cocktail.png", "smooth noclamp"),
        description = "Всеми известный коктейль молотова - при контакте с чем-либо бытылка разрывается на осколки и вся территория охватывается красным пламенем!",
        nogame = true,
        chance = 4,
        minprice = 1500,
        target = "weapon_molotov",
        type = MCRAFTS_TYPES_GUN,
        callback = function(ply)
        end
     },
     {
        name = "Throwable Axe",
        uid = "throwable_axe",
        costs = {rub = 245, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/throwable_axe.png", "smooth noclamp"),
        description = "топорик из TF2, который может нагнать твою жертву путем броска его в спину.... ну или в лицо.",
        nogame = true,
        chance = 4,
        minprice = 500,
        target = "weapon_throwable_axe",
        type = MCRAFTS_TYPES_GUN,
        callback = function(ply)
        end
     },
     {
        name = "Laser Pistol",
        uid = "laser_pistol",
        costs = {rub = 499, game = 0, repair_rub = 0, repair_game = 0},
        icon = WebMaterial("mcrafts/laser_pistol.png", "smooth noclamp"),
        description = "Киберпанк пистолет, который излучает лазерные излучения со скоростью света.",
        nogame = true,
        chance = 4,
        minprice = 1500,
        target = "weapon_galactic_gatling",
        type = MCRAFTS_TYPES_GUN,
        callback = function(ply)
        end
     },
     {
          name = "Магические сферы",
          uid = "sphere_effect",
          costs = {rub = 490, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/sphere_effect.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 7000,
          recipe = true,
          target = "sphere_effect",
          type = MCRAFTS_TYPES_EFFECT,
          subtype = MCRAFTS_SUBTYPES_BODY,
     },
     {
          name = "Дьяволица",
          uid = "devil",
          limit = 10,
          costs = {rub = 880, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/devil.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/jazzmcfly/muffler/muffler.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Девочка-космос",
          uid = "mushroomgirl",
          limit = 10,
          costs = {rub = 880, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/mushroomgirl.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/tnrp/player/mushroomgirl/mycena.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Демон",
          uid = "demon_violinist",
          limit = 10,
          costs = {rub = 575, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/demon_violinist.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/player/demon_violinist/demon_violinist.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Killua",
          uid = "killua",
          limit = 10,
          costs = {rub = 880, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/killua.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/hxh/killua.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Killer Killa",
          uid = "killer_killa",
          costs = {rub = 349, game = 15000000, repair_rub = 99, repair_game = 5000000},
          icon = WebMaterial("mcrafts/killer_killa.png", "smooth noclamp"),
          description = "Вы самый беспощадный и сильный убийца криминального мира. В вашем распоряжении Миниган Души, который впитал в себя урон всех убитых вами душ, а их было оооочень не мало!",
          type = MCRAFTS_TYPES_JOB,
          chance = 4,
          minprice = 2500,
          callback = function(ply)
          end
     },
     {
          name = "Кирито",
          uid = "kirito",
          costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/kirito.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/player_kiritosao.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Yagami Light",
          uid = "yagami_light",
          costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/yagami_light.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/konnie/jumpforce/lightyagami.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Леви",
          uid = "levi",
          costs = {rub = 249, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/levi.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/levi/levi.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Meliodas",
          uid = "meliodas",
          costs = {rub = 249, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/meliodas.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/player/meliodas/meliodas.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Луффи",
          uid = "luffy",
          costs = {rub = 199, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/luffy.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/player/luffy/luffy_pm.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Todoroki",
          uid = "todoroki",
          costs = {rub = 249, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/todoroki.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/kryptonite/shoto_todoroki/shoto_todoroki.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "JoJo",
          uid = "jojo",
          limit = 10,
          costs = {rub = 750, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/jojo.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/player/jojo3/jtr.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Соник",
          uid = "sonic",
          limit = 10,
          costs = {rub = 990, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/sonic.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/Shadow_the_Hedgehog/Shadow/Shadow_pm.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Сайтама",
          uid = "saitama",
          costs = {rub = 270, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/saitama.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/kaesar/saitama/saitama.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Kitagawa",
          uid = "kitagawa",
          costs = {rub = 350, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/kitagawa.png", "smooth noclamp"),
          nogame = true,
          minprice = 2000,
          description = "Свежая новинка",
          target = "models/Marin_Kitagawa/Bisque_Doll/rstar/Marin_Kitagawa/Marin_Kitagawa.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Esdeath",
          uid = "esdeath",
          costs = {rub = 295, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/esdeath.png", "smooth noclamp"),
          nogame = true,
          minprice = 1700,
          description = "Свежая новинка",
          target = "models/Esdeath/Akame_Ga_Kill/rstar/Esdeath/Esdeath.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Nico Robin",
          uid = "nico_robin",
          costs = {rub = 190, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/nico_robin.png", "smooth noclamp"),
          nogame = true,
          minprice = 1200,
          description = "Свежая новинка",
          target = "models/player/robin/robin_pm.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Алукард",
          uid = "alucard",
          costs = {rub = 369, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/alucard.png", "smooth noclamp"),
          nogame = true,
          minprice = 2000,
          description = "Свежая новинка",
          target = "models/players/artel/alucard/alucard2.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Цири",
          uid = "ciri",
          costs = {rub = 230, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/ciri.png", "smooth noclamp"),
          nogame = true,
          minprice = 2300,
          description = "Свежая новинка",
          target = "models/player/RatedR4Ryan/Ciri_TW3.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Dante",
          uid = "dante",
          costs = {rub = 320, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/dante.png", "smooth noclamp"),
          nogame = true,
          minprice = 2900,
          description = "Свежая новинка",
          target = "models/lskovfoged/dmc4/dante/dante.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Kratos",
          uid = "kratos",
          costs = {rub = 300, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/kratos.png", "smooth noclamp"),
          nogame = true,
          minprice = 2500,
          description = "Свежая новинка",
          target = "models/player/grey_kratos_nojiggle.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Kitana",
          uid = "kitana",
          costs = {rub = 350, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/kitana.png", "smooth noclamp"),
          nogame = true,
          minprice = 3000,
          description = "Свежая новинка",
          target = "models/player/mkx_kitana.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Widow",
          uid = "widowmaker",
          costs = {rub = 200, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/widowmaker.png", "smooth noclamp"),
          nogame = true,
          minprice = 2000,
          description = "Свежая новинка",
          target = "models/player/tfa_widowmaker.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Человек-паук",
          uid = "spiderman_miles_morales",
          costs = {rub = 369, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/spiderman_miles_morales.png", "smooth noclamp"),
          nogame = true,
          minprice = 3500,
          description = "Свежая новинка",
          target = "models/kryptonite/spiderman_miles_morales/spiderman_miles_morales.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Kirisame",
          uid = "kirisame_marisa",
          costs = {rub = 190, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/kirisame_marisa.png", "smooth noclamp"),
          nogame = true,
          minprice = 1900,
          description = "Свежая новинка",
          target = "models/marisa_r/marisa_r_pm.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Танос",
          uid = "thanos",
          costs = {rub = 700, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/thanos.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/kryptonite/fn_thanos/fn_thanos.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Tatsumaki",
          uid = "tatsumaki",
          costs = {rub = 790, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/tatsumaki.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/cyanblue/opm/tatsumaki/tatsumaki.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Вайфу",
          uid = "waifu",
          costs = {rub = 850, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/waifu.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/Silverwolf/honkai_star_rail/rstar/Silverwolf/Silverwolf.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Фурри",
          uid = "furry",
          costs = {rub = 990, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/furry.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/player/blackjack.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Мистер икс",
          uid = "mister_x",
          costs = {rub = 850, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/mister_x.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/tyrant_mrx.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Рошан",
          uid = "roshan",
          costs = {rub = 1500, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/roshan.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/RoshanS.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Power",
          uid = "power",
          costs = {rub = 800, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/power.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/dih/Power2.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Человек-бензопила",
          uid = "chainsaw_man",
          costs = {rub = 789, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/chainsaw_man.png", "smooth noclamp"),
          nogame = true,
          limit = 10,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/dih/Denji.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Пудж",
          uid = "pudge",
          costs = {rub = 789, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/pudge.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Коллекционная модель",
          target = "models/player/pudge.mdl",
          chance = 4,
          recipe = true,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Стив",
          uid = "steve",
          costs = {rub = 400, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/steve.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Коллекционная модель",
          target = "models/player/blockdude.mdl",
          chance = 4,
          recipe = true,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Тун Тун Тун Сахур",
          uid = "tuntun_tun_sahur",
          costs = {rub = 550, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/tuntun_tun_sahur.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Коллекционная модель",
          target = "models/PM/sahur.mdl",
          chance = 4,
          recipe = true,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Эрен Йегер",
          uid = "eren_yeager",
          costs = {rub = 550, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/eren_yeager.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Коллекционная модель",
          target = "models/player/roguetitan/roguetitan.mdl",
          chance = 4,
          recipe = true,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Спинозавр",
          uid = "spinoraptor",
          costs = {rub = 500, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/spinoraptor.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Коллекционная модель",
          target = "models/echo/jwe/spinoraptor_pm.mdl",
          chance = 4,
          recipe = true,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Черная дыра",
          uid = "black_hole",
          costs = {rub = 490, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/black_hole.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 7000,
          new = true,
          recipe = true,
          target = "black_hole",
          type = MCRAFTS_TYPES_EFFECT,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Ядро энергии",
          uid = "energy_core",
          costs = {rub = 490, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/energy_core.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 7000,
          new = true,
          recipe = true,
          target = "energy_core",
          type = MCRAFTS_TYPES_EFFECT,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Взрывные ракеты",
          uid = "explosive_rockets",
          costs = {rub = 490, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/explosive_rockets.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 7000,
          new = true,
          recipe = true,
          target = "explosive_rockets",
          type = MCRAFTS_TYPES_EFFECT,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Радужный след",
          uid = "rainbow_trail",
          costs = {rub = 790, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/rainbow_trail.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "rainbow_trail",
          type = MCRAFTS_TYPES_TRAIL,
          subtype = MCRAFTS_SUBTYPES_BOOT
     },
     {
          name = "Ледяной след",
          uid = "frost_trail",
          costs = {rub = 790, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/frost_trail.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "frost_trail",
          type = MCRAFTS_TYPES_TRAIL,
          subtype = MCRAFTS_SUBTYPES_BOOT
     },
     {
          name = "Огненный след",
          uid = "fire_trail",
          costs = {rub = 790, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/fire_trail.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "fire_trail",
          type = MCRAFTS_TYPES_TRAIL,
          subtype = MCRAFTS_SUBTYPES_BOOT
     },
     {
          name = "Голубой огонек",
          uid = "blue_fire",
          costs = {rub = 690, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/blue_fire.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "blue_fire_head",
          type = MCRAFTS_TYPES_HEAD,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Огонь",
          uid = "fire",
          costs = {rub = 690, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/fire.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "fire_head",
          type = MCRAFTS_TYPES_HEAD,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Кровавый огонь",
          uid = "blood_fire",
          costs = {rub = 690, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/blood_fire.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "blood_fire_head",
          type = MCRAFTS_TYPES_HEAD,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Фиолетовый огонь",
          uid = "purple_fire",
          costs = {rub = 690, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/purple_fire.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "purple_fire_head",
          type = MCRAFTS_TYPES_HEAD,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Изумрудный огонь",
          uid = "green_fire",
          costs = {rub = 690, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/green_fire.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 10000,
          new = true,
          recipe = true,
          target = "green_fire_head",
          type = MCRAFTS_TYPES_HEAD,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Гравитация",
          uid = "grav_curve",
          costs = {rub = 900, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/grav_curve.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 12000,
          new = true,
          recipe = true,
          target = "grav_curve",
          type = MCRAFTS_TYPES_ZONE,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Гроза",
          uid = "storm",
          costs = {rub = 900, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/storm.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 12000,
          new = true,
          recipe = true,
          target = "arcs_electric",
          type = MCRAFTS_TYPES_ZONE,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Излучатель",
          uid = "radiator",
          costs = {rub = 900, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/radiator.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 12000,
          new = true,
          recipe = true,
          target = "magic_portal",
          type = MCRAFTS_TYPES_ZONE,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Ядовитая лужа",
          uid = "toxic_puddle",
          costs = {rub = 900, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/toxic_puddle.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 12000,
          new = true,
          recipe = true,
          target = "toxic_puddle",
          type = MCRAFTS_TYPES_ZONE,
          subtype = MCRAFTS_SUBTYPES_HAT
     },
     {
          name = "Проклятая аура",
          uid = "cursed_aura",
          costs = {rub = 1200, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/cursed_aura.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "cursed_aura",
          type = MCRAFTS_TYPES_AURA,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Электро-аура",
          uid = "electro_aura_p",
          costs = {rub = 1200, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/electro_aura_p.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "electro_aura_p",
          type = MCRAFTS_TYPES_AURA,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Огненная аура",
          uid = "fire_aura",
          costs = {rub = 1200, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/fire_aura.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "fire_aura",
          type = MCRAFTS_TYPES_AURA,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Изумрудная аура",
          uid = "green_aura",
          costs = {rub = 1200, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/green_aura.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "green_aura",
          type = MCRAFTS_TYPES_AURA,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Золотая аура",
          uid = "golden_energy",
          costs = {rub = 1200, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/golden_energy.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "golden_energy",
          type = MCRAFTS_TYPES_AURA,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Лечебная аура",
          uid = "heal_buff",
          costs = {rub = 1200, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/heal_buff.png", "smooth noclamp"),
          description = "Косметический эффект",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "heal_buff",
          type = MCRAFTS_TYPES_AURA,
          subtype = MCRAFTS_SUBTYPES_BODY
     },
     {
          name = "Зомбарь",
          uid = "zomboid",
          costs = {rub = 650, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/zomboid.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Коллекционная модель",
          target = "models/player/zombie_classic.mdl",
          chance = 4,
          new = true,
          recipe = true,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Тесла-пушка",
          uid = "tesla_gun",
          costs = {rub = 790, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/tesla_gun.png", "smooth noclamp"),
          description = "Можно создать без рецепта",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "weapon_ss2_beamgun",
          type = MCRAFTS_TYPES_GUN,
          callback = function(ply)
          end
     },
     {
          name = "BFG-9000",
          uid = "bfg_9000",
          costs = {rub = 790, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/bfg_9000.png", "smooth noclamp"),
          description = "Можно создать без рецепта",
          nogame = true,
          chance = 4,
          minprice = 15000,
          new = true,
          recipe = true,
          target = "weapon_doom3_bfg",
          type = MCRAFTS_TYPES_GUN,
          callback = function(ply)
          end
     },
     {
          name = "Супергёрл",
          uid = "supergirl",
          costs = {rub = 1500, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/supergirl.png", "smooth noclamp"),
          description = "Профессия с аддоном, который умеет летать и стрелять лазерами из глаз\nи пробивает отражатели урона",
          type = MCRAFTS_TYPES_JOB,
          nogame = true,
          new = true,
          recipe = true,
          chance = 4,
          minprice = 30000,
          target = "supergirl",
          callback = function(ply)
          end
    },
     {
          name = "Хедкрабик",
          uid = "headcrab",
          costs = {rub = 1490, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/headcrab.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Коллекционная модель",
          target = "models/zekkriel/headcrab.mdl",
          chance = 4,
          new = true,
          recipe = true,
          type = MCRAFTS_TYPES_OTHER
     },
     {
          name = "Наруто",
          uid = "naruto",
          costs = {rub = 490, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/naruto.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/player/naruto_sixpath/naruto_sixpath.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER,
          new = true
     },
     {
          name = "Саске",
          uid = "saske",
          costs = {rub = 490, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/saske.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/player/sasuke_boruto/sasuke_boruto.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER,
          new = true
     },
     {
          name = "Хоумлендер",
          uid = "houmlender",
          costs = {rub = 549, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/houmlender.png", "smooth noclamp"),
          nogame = true,
          minprice = 1500,
          description = "Свежая новинка",
          target = "models/theboys/homelander.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER,
          new = true
     },
     {
          name = "Сиреноголовый",
          uid = "sirenogolovyy",
          costs = {rub = 780, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/sirenogolovyy.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/siren_head_player_jq1991.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER,
          new = true,
          limit = 10
     },
     {
          name = "Мегумин",
          uid = "megumin",
          costs = {rub = 850, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/megumin.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/player/Ciel/Megumin/megumin.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER,
          new = true,
          limit = 10
     },
     {
          name = "Аня Форджер",
          uid = "anya_fordzher",
          costs = {rub = 990, game = 0, repair_rub = 0, repair_game = 0},
          icon = WebMaterial("mcrafts/anya_fordzher.png", "smooth noclamp"),
          nogame = true,
          minprice = 15000,
          description = "Косметическая модель игрока.",
          target = "models/spyxfamily/Anya Forger.mdl",
          chance = 4,
          type = MCRAFTS_TYPES_OTHER,
          new = true,
          limit = 10
     },
}

MCrafts.listsById = {}
for _, craftConfig in pairs( MCrafts.lists ) do
    if craftConfig.name == "" or craftConfig.name == " " then
        continue
    end

    if !craftConfig.uid then
        craftConfig.uid = craftConfig.name
        ErrorNoHaltWithStack( "WARNING! Missing uid for craft '" .. craftConfig.name .. "'\n" )
    end
    if MCrafts.listsById[craftConfig.uid] then
        ErrorNoHaltWithStack( "WARNING! Duplicate uid for craft '" .. craftConfig.name .. "'\n" )
    end
    MCrafts.listsById[craftConfig.uid] = craftConfig
end

MCrafts.Models = {
     [ "pudge" ] = {
          model = "models/player/pudge.mdl",
          name = "pudge"
     },
     [ "steve" ] = {
          model = "models/player/blockdude.mdl",
          name = "steve"
     },
     [ "sahur" ] = {
          model = "models/PM/sahur.mdl",
          name = "sahur"
     },
     [ "eren" ] = {
          model = "models/player/roguetitan/roguetitan.mdl",
          name = "eren"
     },
     [ "spinoraptor" ] = {
          model = "models/echo/jwe/spinoraptor_pm.mdl",
          name = "spinoraptor"
     },
     [ "zomboid" ] = {
          model = "models/player/zombie_classic.mdl",
          name = "zomboid"
     },
     [ "headcrab" ] = {
          model = "models/zekkriel/headcrab.mdl",
          name = "headcrab"
     },
     ["moon"] = {
          model = "models/silent/zzz/nicole/nicole.mdl",
          name = "Moon 239"
     },
     ["satoshik"] = {
          model = "models/player/naruto/madara.mdl",
          name = "satosh ik"
     },
     ["goofy"] = {
          model = "models/lightshoro_workshop/goofycat/boykisser_v2o.mdl",
          name = "goofy"
     },
     ["mufler"] = {
          model = "models/jazzmcfly/muffler/muffler.mdl",
          name = "mufler"
     },
     ["basil"] = {
          model = "models/modelanascreation/basil_dw/Basil_ANDW_PM.mdl",
          name = "basil"
     },
     ["orangutan"] = {
          model = "models/vedatys/orangutan.mdl",
          name = "orangutan"
     },
     ["soniks"] = {
          model = "models/Shadow_the_Hedgehog/Shadow/Shadow_pm.mdl",
          name = "soniks"
     },
     ["jojos"] = {
          model = "models/player/jojo3/jtr.mdl",
          name = "jojos"
     },
     ["polnareff"] = {
          model = "models/player/sdcrevamp/poln.mdl",
          name = "polnareff"
     },
     ["kilua"] = {
          model = "models/hxh/killua.mdl",
          name = "kilua"
     },
     ["alva"] = {
          model = "models/alvaroports/mayastarclothPM.mdl",
          name = "alva"
     },
     ["akio"] = {
          model = "models/Yuffka/Protogen/rstar/Yuffka/Yuffka.mdl",
          name = "Akio Fujihara"
     },
     ["penguin"] = {
          model = "models/Griesmar_WorkShop/SMP/Penguin/Penguin_Player.mdl",
          name = "penguin"
     },
     ["shadow"] = {
          model = "models/captainbigbutt/vocaloid/shadow_miku_append.mdl",
          name = "shadow"
     },
     ["sukuna"] = {
          model = "models/moon/Ryomen_Sukuna/Ryomen_Sukuna.mdl",
          name = "sukuna"
     },
     ["albedo"] = {
          model = "models/IKanadeA/Albedo/Albedo_pm.mdl",
          name = "albedo"
     },
     ["kijja"] = {
          model = "models/theboys/soldierboy.mdl",
          name = "kijja"
     },
     ["alpha"] = {
          model = "models/Alpha/TEiS/rstar/Alpha/Alpha.mdl",
          name = "alpha"
     },
     ["kanna"] = {
          model = "models/player/dewobedil/maid_dragon/kanna/default_p.mdl",
          name = "kanna"
     },
     ["poyo"] = {
          model = "models/jazzmcfly/poyo/poyo.mdl",
          name = "poyo"
     },
     ["toro"] = {
          model = "models/croissant/dokodemo/toro_pm.mdl",
          name = "toro"
     },
     ["rudeus"] = {
          model = "models/mad_rudeus.mdl",
          name = "rudeus"
     },
     ["vader"] = {
          model = "models/player/darth_vader.mdl",
          name = "vader"
     },
     ["zombie"] = {
          model = "models/a_thing/pvzgw2/discozombie_pm.mdl",
          name = "zombie"
     },
     ["rainbeats"] = {
          model = "models/Herrscher_Elysia/honkai_impact/rstar/Herrscher_Elysia/Herrscher_Elysia.mdl",
          name = "rain agent"
     },
     ["lisa"] = {
          model = "models/tnrp/player/lisacomfy/lisacomfy.mdl",
          name = "lisa"
     },
     ["luka"] = {
          model = "models/player/Ciel/Luka/luka.mdl",
          name = "luka"
     },
     ["honkai"] = {
          model = "models/Shigure_Kira/honkai_impact/rstar/Shigure_Kira/Shigure_Kira.mdl",
          name = "honkai"
     },
     ["yuudachi"] = {
          model = "models/daniao/yuudachi/yuudachi_player.mdl",
          name = "yuudachi"
     },
     ["enrique"] = {
          model = "models/player/bleach/fullhollow.mdl",
          name = "enrique"
     },
     ["simpson"] = {
          model = "models/hellinspector/homerharm/homerfm_pm.mdl",
          name = "simpson"
     },
     ["jackal"] = {
          model = "models/jackal/honkai_impact/rstar/jackal/jackal.mdl",
          name = "jackal"
     },
     ["pompom"] = {
          model = "models/kapuyas/honkai/starrail/pompom/hsr_pompom_pm.mdl",
          name = "pompom"
     },
     ["peritya"] = {
          model = "models/gfl2/drhunter/peritya/peritya_r_pm.mdl",
          name = "peritya"
     },
     ["albanec"] = {
          model = "models/player/albanec/albanec.mdl",
          name = "albanec"
     },
     ["osobiest"] = {
          model = "models/player/rico/chefgestapo.mdl",
          name = "osobiest"
     },
     ["chibi"] = {
          model = "models/survivors/chibi_lime_light.mdl",
          name = "chibi"
     },
     ["eshadow"] = {
          model = "models/Shadow/TEiS/rstar/Shadow/Shadow.mdl",
          name = "EShadow"
     },
     ["azuki"] = {
          model = "models/player/shi/Azuki.mdl",
          name = "azuki"
     },
     ["starshena"] = {
          model = "models/player/starshena/starshena.mdl",
          name = "starshena"
     },
     ["boothill"] = {
          model = "models/hsr/Boothill/Boothill_pm.mdl",
          name = "boothill"
     },
     ["darcinda"] = {
          model = "models/darcinda/anon/anon.mdl",
          name = "darcinda"
     },
     ["miracle"] = {
          model = "models/mowgli/Miracle_Girls_Festival/Kirima_Syaro/Kirima_Syaro_player.mdl",
          name = "miracle"
     },
     ["ina"] = {
          model = "models/amni3d/inabakumori/ina_shade.mdl",
          name = "ina"
     },
     ["silver"] = {
          model = "models/Silverwolf/honkai_star_rail/rstar/Silverwolf/Silverwolf.mdl",
          name = "silver"
     },
     ["hani"] = {
          model = "models/Elysia_Maid/honkai_impact/rstar/Elysia_Maid/Elysia_Maid.mdl",
          name = "hani sweat"
     },
     ["hezly"] = {
          model = "models/gfl/drhunter/sfump9/xiera/xiera_b_com_pm.mdl",
          name = "hezly"
     },
     ["hantengu"] = {
          model = "models/mad_models/mad_hantengu.mdl",
          name = "hantengu"
     },
     ["kosmos"] = {
          model = "models/tnrp/player/mushroomgirl/mycena.mdl",
          name = "kosmos"
     },
     ["sansik"] = {
          model = "models/sansplayer/sansplayer.mdl",
          name = "sansik"
     },
     ["ganuy"] = {
          model = "models/cyanblue/genshin_impact/ganyu/ganyu.mdl",
          name = "ganuy"
     },
     ["lucia"] = {
          model = "models/Lucia_Pyroath/PGR/rstar/Lucia_Pyroath/Lucia_Pyroath.mdl",
          name = "lucia"
     },
     ["jeff"] = {
          model = "models/Splinks/Jeff_The_Killer/Jeff.mdl",
          name = "jeff"
     },
     ["asuna"] = {
          model = "models/kaesar/saticia_asuna/saticia_asuna.mdl",
          name = "asuna"
     },
     ["yamada"] = {
          model = "models/hololive/YamadaLaplus.mdl",
          name = "Yamada"
     },
     ["cofi"] = {
          model = "models/Mr.L/cof1/mrl_simon_hoodie.mdl",
          name = "cofi"
     },
     ["spooky"] = {
          model = "models/hainzofelps/sjsm_spooky/spooky_pm.mdl",
          name = "spooky"
     },
     ["sorasaki"] = {
          model = "models/azimuth/bluearchive/hina/Sorasaki_Hina.mdl",
          name = "sorasaki"
     },
     ["karasik"] = {
          model = "models/player/karasik.mdl",
          name = "karasik"
     },
     [ "furry" ] = {
          model = "models/player/blackjack.mdl",
          name = "furry"
     },
     [ "misterx" ] = {
          model = "models/tyrant_mrx.mdl",
          name = "misterx"
     },
     [ "roshan" ] = {
          model = "models/RoshanS.mdl",
          name = "roshan"
     },
     [ "power" ] = {
          model = "models/dih/Power2.mdl",
          name = "power"
     },
     [ "kotachi" ] = {
          model = "models/Kotachi/aether_gaze/rstar/Kotachi/kefir.mdl",
          name = "kotachi"
     },
     [ "chainsaw" ] = {
          model = "models/dih/Denji.mdl",
          name = "chainsaw"
     },

     ["sirenhead"] = {
          model = "models/siren_head_player_jq1991.mdl",
          name = "Сиреноголовый"
     },
     ["megumin"] = {
          model = "models/player/Ciel/Megumin/megumin.mdl",
          name = "Мегумин"
     },
     ["anya"] = {
          model = "models/spyxfamily/Anya Forger.mdl",
          name = "Аня Форджер"
     },
     ["cat"] = {
          model = "models/ebmage/adanza/cat.mdl",
          name = "Кот"
     },
     ["garfield"] = {
          model = "models/player/garfield/buff_garfield.mdl",
          name = "garfield"
     },
     ["olive"] = {
          model = "models/lightshoro_workshop/olive/olive.mdl",
          name = "olive"
     },
}

MCrafts.accessories = {
     ["BerserkMask"] = {
          model = 'models/hollowmask/hollowmask.mdl',
          bone = "ValveBiped.Bip01_Head1",
          pos = function(pos, ang)
               ang:RotateAroundAxis(ang:Forward(), -90)
               ang:RotateAroundAxis(ang:Right(), -80)

               pos = pos + (ang:Forward() * 6)
               pos = pos + (ang:Up() * 2)

               return pos, ang
          end
     },
     ["GodCape"] = {
          model = 'models/models/hazo/aigledargent/cape_aigle.mdl',
          bone = "ValveBiped.Bip01_Neck1",
          pos = function(pos, ang)
               ang:RotateAroundAxis(ang:Forward(), -90)
		     ang:RotateAroundAxis(ang:Right(), -110)

               pos = pos + (ang:Forward() * 1.5)
               pos = pos + (ang:Up() * -3)

               return pos, ang
          end
     },
     ["Jagger"] = {
          model = 'models/armor/suit_top.mdl',
          bone = "ValveBiped.Bip01_Neck1",
          pos = function(pos, ang)
               return pos, ang
          end
     }
}

MCrafts.Limits = MCrafts.Limits or {}
if SERVER and MCrafts.LoadLimits then
    MCrafts.LoadLimits( )
end

function MCrafts.PrintIDs( )
    for k, v in pairs( MCrafts.lists ) do
        print( v.name .. " ID: " .. k )
    end
end

function MCrafts.GetById( id )
    if isnumber( id ) then
        ErrorNoHaltWithStack( "id is number, it is deprecated now, should be a string!\n" )
        return MCrafts.lists[id]
    end

    return MCrafts.listsById[id]
end

MCrafts.GUARANTEED_ATTEMPTS_NORMAL = 30
MCrafts.GUARANTEED_ATTEMPTS_SPECIAL = 50

function MCrafts.GetGuaranteedAttempts( uid )
    local item = MCrafts.GetById( uid )
    if item and (item.limit or item.recipe) then
        return MCrafts.GUARANTEED_ATTEMPTS_SPECIAL
    end

    return MCrafts.GUARANTEED_ATTEMPTS_NORMAL
end

MCrafts.REAL_BASE_CHANCE = 4
MCrafts.REAL_SUBSCRIPTION_BONUS = 2
MCrafts.REAL_FUEL_BONUS = 0
MCrafts.REAL_DONATE_BONUS = 2
MCrafts.REAL_MAX_CHANCE = 10

MCrafts.SHOWN_BASE_CHANCE = 20
MCrafts.SHOWN_SUBSCRIPTION_BONUS = 40
MCrafts.SHOWN_FUEL_BONUS = 2
MCrafts.SHOWN_DONATE_BONUS = 10
MCrafts.SHOWN_MAX_CHANCE = 100

function MCrafts.GetCraftChance( ply, item, fuel, donateChances )
    local chance = MCrafts.SHOWN_BASE_CHANCE + (fuel or 0) * MCrafts.SHOWN_FUEL_BONUS + (donateChances or 0) * MCrafts.SHOWN_DONATE_BONUS

    if ply:GetNetVar( "GmodRPPlus" ) or ply:GetNetVar( "InfinityPlus" ) then
        chance = chance + MCrafts.SHOWN_SUBSCRIPTION_BONUS
    end

    return math.min( chance, MCrafts.SHOWN_MAX_CHANCE )
end

MCrafts.RARITIES = {
    ["limited"] = {
        name = "Эксклюзивное",
        order = 1,
        clr = Color( 234, 193, 89 )
    },
    ["recipe"] = {
        name = "Особое",
        order = 2,
        clr = Color( 235, 75, 75 )
    },
    ["rare"] = {
        name = "Обычное",
        order = 3,
        clr = Color( 255, 255, 255 )
    }
}

function MCrafts.GetRarity( item )
    if !item then
        return "rare"
    end
    if item.limit then
        return "limited"
    end
    if item.recipe then
        return "recipe"
    end

    return "rare"
end

function MCrafts.SortByRarity( list )
    table.sort( list, function( a, b )
        local left = MCrafts.RARITIES[MCrafts.GetRarity( a )].order
        local right = MCrafts.RARITIES[MCrafts.GetRarity( b )].order
        if left != right then
            return left < right
        end

        return (a.name or "") < (b.name or "")
    end )

    return list
end

function MCrafts.GetList( itemType, isupgrade, subtype )
    local result = {}

    for k, v in pairs( MCrafts.lists ) do
        if v.type != itemType then
            continue
        end
        if v.blocked or v.craftDisabled then
            continue
        end
        if !v.uid or (v.name or ""):Trim( ) == "" then
            continue
        end

        if isupgrade then
            for i, l in pairs( v.upgrades || {} ) do
                if l.type == subtype then
                    result[i] = l
                end
            end
        end

        if isupgrade ~= true then
            result[#result + 1] = v
        end
    end

    if !isupgrade then
        MCrafts.SortByRarity( result )
    end

    return result
end

local plymeta = FindMetaTable( "Player" )

function plymeta:GetLuckyFuel( )
    local fuel = self:GetNetVar( "PlayerLuckyFuel" )
    if SERVER and (!fuel or !isnumber( fuel )) then
        fuel = tonumber( self:GetPData( "PlayerLuckyFuel" ) )
    end
    return fuel or 0
end

function plymeta:GetMCraftsEquiped( str )
    str = str or ""
    local accs = self:GetNetVar( "PlayerAccessory" ) || {}

    if accs[str] then
        return true
    end

    return false
end

function plymeta:GetMCraftsInventoryByValue( key, ... )
    local values = { ... }
    local inv = self:GetNetVar( "PlayerCraftsInventory" )
    if !inv then
        return {}
    end

    local result = {}
    for _, item in ipairs( inv ) do
        local propertyValue = item[key]
        if propertyValue == nil then
            continue
        end

        for _, value in ipairs( values ) do
            if propertyValue == value then
                table.insert( result, item )
            end
        end
    end
    return result
end

function plymeta:GetMCraftsInventory( )
    return self:GetNetVar( "PlayerCraftsInventory" )
end

function plymeta:GetMCraftsInvItems( key )
    local items = (self:GetNetVar( "PlayerCraftsInventory" ) or {})[key]
    if !items then
        return
    end
    if items.__type == "MCraftsItem" and items.uid then
        return { items }
    end
    return items
end

function plymeta:GetMCraftsItemByRef( ref )
    local item = (self:GetNetVar( "PlayerCraftsInventory" ) or {})[ref]
    if !item or item.__type != "MCraftsItem" or !item.uid then
        return
    end
    return item
end

function plymeta:HasMCraftsItem( uid )
    return self:GetMCraftsInvItems( uid ) != nil
end

function plymeta:HasMCraftsUpgrade( uid, upid )
    // Loop throught every item in the inventory by that uuid ( because user can have multiple items with different upgrades )
    local items = self:GetMCraftsInvItems( uid )
    if !items then
        return false
    end

    for _, item in ipairs( items ) do
        local upgradeStatus = (item.playerUpgrades or {})[upid]
        if !upgradeStatus or (!upgradeStatus.active and upgradeStatus.progress < 100) then
            continue
        end

        return true
    end

    return false
end

function plymeta:GetMCraftsChance( )
    return tonumber( self:GetNetVar( "PlayerChance" ) ) or 10
end

function plymeta:GetMCraftsUpgradeProcess( itemRef, upid )
    local item = self:GetMCraftsItemByRef( itemRef )
    if item and item.playerUpgrades[upid] then
        return item.playerUpgrades[upid].progress
    end
    return 0
end

---@return boolean
function plymeta:CanCraftWithoutRecipe( )
    return true
end

function plymeta:HasMCraftsRecipe( uid )
    return (self:GetNetVar( "PlayerRecipes" ) or {})[uid] != nil
end

function plymeta:GetMCraftsCraftAttempts( uid )
    return (self:GetNetVar( "PlayerCraftAttempts" ) or {})[uid] or 0
end
-- timer.Create('mcrafts',1,0,function()
//     if debug.getinfo(nw.Register).short_src == "addons/util_libs/lua/autorun/nw.lua" then
-- print('da')
nw.Register "PlayerRecipes":Write( net.WriteTable ):Read( net.ReadTable ):SetPlayer( )

nw.Register "PlayerCraftAttempts":Write( net.WriteTable ):Read( net.ReadTable ):SetLocalPlayer( )

// todo: delete
nw.Register "PlayerChance":Write( net.WriteUInt, 8 ):Read( net.ReadUInt, 8 ):SetPlayer( )

nw.Register "PlayerLuckyFuel":Write( net.WriteUInt, 8 ):Read( net.ReadUInt, 8 ):SetPlayer( )

nw.Register "PlayerOnCraft":Write( net.WriteBool ):Read( net.ReadBool ):SetPlayer( )

nw.Register "PlayerOnUpgrade":Write( net.WriteBool ):Read( net.ReadBool ):SetPlayer( )

nw.Register( "PlayerAccessory" ):Write( net.WriteTable ):Read( net.ReadTable ):SetHook( "OnPlayerAccessoriesLoaded" ):SetPlayer( )

nw.Register( "PlayerModels" ):Write( net.WriteTable ):Read( net.ReadTable ):SetLocalPlayer( )

// inventory-item metatable
MCrafts.ITEM = MCrafts.ITEM or {}
local ITEM = MCrafts.ITEM
ITEM.__type = "MCraftsItem"

function ITEM:NetRead( ref )
    self.item_ref = ref or net.ReadString( )
    self.uid = net.ReadString( )
    self.durability = net.ReadUInt( 7 )
    self.active = net.ReadBool( )
    self.playerUpgrades = self.playerUpgrades or {}

    local countUpgrades = net.ReadUInt( 4 )

    for i = 1, countUpgrades do
        local id = net.ReadUInt( 4 )
        local progress = net.ReadUInt( 7 )
        if !self.playerUpgrades[id] then
            self.playerUpgrades[id] = {}
        end
        self.playerUpgrades[id].progress = progress
        self.playerUpgrades[id].active = progress >= 100
    end
end

function ITEM:GetUpgradeProgress( id )
    if !self.playerUpgrades[id] then
        return 0
    end

    return self.playerUpgrades[id].progress or 0
end

function ITEM:GetDurability( )
    return self.durability or 100
end

function ITEM:IsUpgradeActive( id )
    if !self.playerUpgrades[id] then
        return false
    end

    return self.playerUpgrades[id].active or self.playerUpgrades[id].progress >= 100
end

ITEM.__index = function( self, key )
    local itemConfig = MCrafts.listsById[rawget( self, "uid" )]
    if itemConfig and itemConfig[key] != nil then
        return itemConfig[key]
    end

    return ITEM[key] or rawget( self, key )
end

function MCrafts.CreateNewItemInstance( ref, uid )
    return MCrafts.CreateItemInstance( {
        uid = uid,
        item_ref = ref,
        durability = 100,
        active = true,
        playerUpgrades = {}
    } )
end

function MCrafts.CreateItemInstance( item )
    if !MCrafts.listsById[item.uid] then
        return
    end

    local self = setmetatable( {
        uid = item.uid,
        item_ref = item.item_ref,
        durability = math.Clamp( tonumber( item.durability ) or 100, 0, 100 ),
        active = tobool( item.active ),
        playerUpgrades = item.playerUpgrades or {}
    }, MCrafts.ITEM )
    return self
end

function MCrafts.CreateInventoryProxy( inventory )
    local INVENTORY = {}
    local cache = {}

    function INVENTORY:GetUIDs( )
        return cache.itemsByUid
    end

    function INVENTORY:GetUIDIterator( )
        return pairs( self:GetUIDs( ) )
    end

    function INVENTORY:InvalidateCache( )
        local itemsByUid = {}
        local itemsByRef = {}
        cache.itemsByUid = itemsByUid
        cache.itemsByRef = itemsByRef

        for _, item in ipairs( self ) do
            if !itemsByUid[item.uid] then
                itemsByUid[item.uid] = {}
            end

            table.insert( itemsByUid[item.uid], item )
            itemsByRef[item.item_ref] = item
        end
    end

    local inventoryProxy = setmetatable( inventory, {
        __index = function( self, key )
            if INVENTORY[key] then
                return INVENTORY[key]
            end

            local itemsByUid = cache.itemsByUid
            local itemsByRef = cache.itemsByRef
            if MCrafts.listsById[key] and itemsByUid[key] then
                return itemsByUid[key]
            end

            if itemsByRef[key] then
                return itemsByRef[key]
            end

            return rawget( self, key )
        end,
        __newindex = function( self, key, value )
            if value == nil and self[key] then
                local item = self[key]

                for index, item in ipairs( self ) do
                    if item.item_ref == key then
                        table.remove( self, index )
                        break
                    end
                end
            end

            rawset( self, key, value )
            self:InvalidateCache( )
        end
    } )

    inventoryProxy:InvalidateCache( )

    return inventoryProxy
end

nw.Register "PlayerCraftsInventory":Write( function( data )
    local inventory = {}

    local count = table.Count( data )
    net.WriteUInt( count, 8 )
    for _, item in pairs( data ) do
        item:NetWrite( )
    end
end ):Read( function( )
    local inventory = {}

    local count = net.ReadUInt( 8 )
    for i = 1, count do
        local itemInstance = setmetatable( {}, ITEM )
        itemInstance:NetRead( )

        table.insert( inventory, itemInstance )
    end

    return MCrafts.CreateInventoryProxy( inventory )
end ):SetLocalPlayer( )

// end

//    end)

local fixedPrices = {
    bfg_9000 = 489,
    tesla_gun = 489,
    archer_crossbow = 389,
    laser_pistol = 399,
    molotov_cocktail = 399,
    plasma_grenade = 289,
    throwable_axe = 189,
    dumbbell = 19,
    supergirl = 1399,
    killer_killa = 199,
    viper = 289,
    bulldozer = 64,
    jason = 29,
    cyber_mafia = 349,
    legion = 349,
    mei = 499,
    shadow_set = 29,
    dark_lord = 459,
    fire = 449,
    purple_fire = 449,
    frost_trail = 489,
    fire_trail = 489,
    rainbow_trail = 489,
    grav_curve = 599,
    storm = 599,
    radiator = 599,
    toxic_puddle = 599,
    golden_energy = 899,
    green_aura = 899,
    heal_buff = 899,
    fire_aura = 899,
    cursed_aura = 899,
    electro_aura_p = 899,
    kaine_pet = 249,
    bomb_pet = 190,
    gungnir_pet = 279,
    rubic_pet = 189,
    rocket_pet = 190,
    scanner_pet = 210,
    hover_pet = 250,
    jojo = 599,
    killua = 749,
    power = 490,
    tatsumaki = 749,
    anya_fordzher = 699,
    waifu = 799,
    mushroomgirl = 549,
    demon_violinist = 499,
    devil = 599,
    megumin = 489,
    mister_x = 490,
    roshan = 799,
    sirenogolovyy = 799,
    sonic = 599,
    thanos = 499,
    furry = 699,
    chainsaw_man = 580,
    zomboid = 399,
    pudge = 370,
    spinoraptor = 450,
    steve = 305,
    tuntun_tun_sahur = 420,
    headcrab = 999,
    eren_yeager = 399,
    big_baby_tape = 159,
    dante = 190,
    esdeath = 210,
    ghoul_noro = 311,
    kaneki_ken = 389,
    kirisame_marisa = 260,
    kitagawa = 230,
    kitana = 257,
    kratos = 290,
    meliodas = 480,
    neptunia_irisheart = 259,
    nico_robin = 310,
    nier_2b = 340,
    nostras = 270,
    rezero_emilia = 320,
    reisen_udongein = 329,
    satoru_gojo = 499,
    snoop_dogg = 190,
    spacesuit = 189,
    suzuya_juzo = 428,
    todoroki = 450,
    travis_scott = 240,
    undertale_sans = 799,
    widowmaker = 560,
    yagami_light = 390,
    yuno_gasai = 350,
    zero_two = 340,
    zhongli = 390,
    adam = 140,
    alucard = 499,
    bunny_girl = 299,
    dipper = 799,
    kirito = 389,
    levi = 360,
    luffy = 430,
    lucy = 320,
    anim_set = 39,
    naruto = 440,
    rio = 290,
    ryuko_matoi = 390,
    saitama = 450,
    saske = 500,
    blonde_girl = 370,
    tengen_uzui = 519,
    walter_white = 120,
    feitan = 390,
    houmlender = 370,
    ciri = 290,
    spiderman_miles_morales = 370,
}

-- наценка
for id, data in ipairs( MCrafts.lists ) do
    if data.costs.rub then
        MCrafts.lists[id].costs.rub = fixedPrices[data.uid] or math.Round( data.costs.rub + (data.costs.rub / 100 * 30) )
    end
end


