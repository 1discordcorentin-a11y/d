-- oink.industries
-- lua source: addons/rp_aweed_system/lua/autorun/sh_weed_items.lua

WEED_ITEMS = {}

WEED_ITEMS.__index = __index
WEED_ITEMS.Items = {}

if SERVER then
  util.AddNetworkString("PurchaseItem")
end

function WEED_ITEMS:Add(item,data)
  if(self.Items[data.category or "Pots"] == nil) then
    self.Items[data.category or "Pots"] = {}
  end
  self.Items[data.category or "Pots"][item] = data
end

function WEED_ITEMS:Purchase(who,item)

  local f = false
  _weedDebug("Purchase started")
  if(item == "Beeper") then
    if(who:GetMoney() >= WEED_CONFIG.BeeperPrice) then
      who:SetNWBool("HasBeeper",true)
      who:AddMoney(-WEED_CONFIG.BeeperPrice)
    end
    return
  end
  for k,v in pairs(self.Items) do
    for a,j in pairs(v) do
      if(a==item) then
        if(who:GetMoney() >= j.price) then
          if(WEED_CONFIG.UseGroupData && (j.max or 0) > 0) then
              for k,v in pairs(WEED_CONFIG.GroupData) do
                  if(k==who:GetUserGroup()) then
                      if(who.Pots == nil) then
                          who.Pots = {}
                      end
                      if(who.Pots[a] == nil) then
                          who.Pots[a] = 1
                      else
                          if(who.Pots[a] < v) then
                              who.Pots[a] = who.Pots[a] + 1
                          else
                            who:ChatPrint("Вы достигли лимит.")
                            return
                        end
                      end
                  end
              end
          end
          if(j.ent != nil) then

            local trace = {}
            trace.start = who:EyePos()
            trace.endpos = trace.start + who:GetAimVector() * 85
            trace.filter = who

            local tr = util.TraceLine(trace)

            _weedDebug("Enitty "..j.ent.." has been created")
            local ent = ents.Create(j.ent)
            ent:SetPos(tr.HitPos)
            ent:SetAngles(Angle(0,who:EyeAngles().y,0))
            ent:Spawn()
            ent.SID = who.SID
			ent:CPPISetOwner(who)
			ent.ItemOwner = who
			ent.ItemOwnerUid = who:UniqueID()
			ent:SetNWEntity("PP_Owner",who)
			ent:SetNWString("PP_Owner_Uid",who:UniqueID())
            if(ent.Setowning_ent) then
			print("ввв")
                ent:Setowning_ent(who)
            end
            ent.Owner = who
            ent.cls = a
            if(isfunction(j.purchase)) then
              j:purchase(ent)
            end
          end
          if(j.wep != nil) then
            if(!who:HasWeapon(j.wep)) then
              who:Give(j.wep)
            else
              return
            end
          end
          who:AddMoney(-j.price)
          
          who:ChatPrint("Вы купили "..j.name.." за "..j.price)
          _weedDebug("Money deduced")
        end
        f = true
        break
      end
      if(f) then
        break
      end
    end
  end
end

if SERVER then
hook.Add("EntityRemoved","RemovePotPetition",function(ent)
    
	if(ent.Owner != nil) and IsValid(ent.Owner) then
        if(ent.Owner.Pots != nil && ent.Owner.Pots[ent.cls or ""] != nil) then
            ent.Owner.Pots[ent.cls or ""] = ent.Owner.Pots[ent.cls or ""] - 1
        end
    end
end)


end

net.Receive("PurchaseItem",function(l,ply)
  WEED_ITEMS:Purchase(ply,net.ReadString())
end)


WEED_ITEMS:Add("base_seed",{name="Amnesia Haze",
category="Семена",
description="Семена Amnesia Haze из Семян Гонзо, у тебя будет возможность выращивать удивительную травку с отличным вкусом",
price=350,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(1) end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(150,200,150))
end,
model="models/props_junk/watermelon01.mdl",
max=5})

WEED_ITEMS:Add("base_seed3",{name="Amnesia Haze (Пакет)",
category="Семена",
description="Пакет семян Amnesia Haze",
price=450,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(1)
    for k=1,2 do
        local a = ents.Create("sent_seed")
        a:SetPos(ent:GetPos() + ent:GetUp()*24*k)
        a:Spawn()
        a:CPPISetOwner(ent.Owner)
        a:SetSeed(1)
    end
end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(150,200,150))
end,
model="models/props_junk/watermelon01.mdl",
max=5})

WEED_ITEMS:Add("water_seed",{name="Bubble Kush",
category="Семена",
description="Классные семена! Но тебе нужно много воды чтобы вырастить их. Однако, ты получишь потрясную травку!",
price=670,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(2) end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(255,175,100))
end,
model="models/props_junk/watermelon01.mdl",
max=5})

WEED_ITEMS:Add("water_seed3",{name="Bubble Kush (Пакет)",
category="Семена",
description="Пакет семян Bubble Kush ",
price=780,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(2)
    for k=1,2 do
        local a = ents.Create("sent_seed")
        a:SetPos(ent:GetPos() + ent:GetUp()*24*k)
        a:Spawn()
        a:CPPISetOwner(ent.Owner)
        a:SetSeed(2)
    end
end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(255,175,75))
end,
model="models/props_junk/watermelon01.mdl",
max=5})

WEED_ITEMS:Add("elder_seed",{name="O.G. Kush",
category="Семена",
description="Эти семена требуют большего времени для выращивания, но ЧЁРТ ВОЗЬМИ! Ты получишь лучшую травку в мире, бро!",
price=1000,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(3) end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(25,75,25)) end,
model="models/props_junk/watermelon01.mdl",
max=5})

WEED_ITEMS:Add("elder_seed3",{name="O.G. Kush (Пакет)",
category="Семена",
description="Пакет семян O.G. Kush",
price=1300,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(3)
    for k=1,2 do
        local a = ents.Create("sent_seed")
        a:SetPos(ent:GetPos() + ent:GetUp()*24*k)
        a:Spawn()
        a:CPPISetOwner(ent.Owner)
        a:SetSeed(3)
    end
end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(25,75,25))
end,
model="models/props_junk/watermelon01.mdl",
max=5})
//76561198015340322
WEED_ITEMS:Add("quick_seed",{name="Haze Berry",
category="Семена",
description="Вы слишком ленивы? Продай их и получи лёгкие деньги!",
price=500,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(4) end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(255,75,255)) end,
model="models/props_junk/watermelon01.mdl",
max=5})

WEED_ITEMS:Add("quick_seed3",{name="Haze Berry (Пакет)",
category="Семена",
description="Пакетик быстрорастущих семян",
price=70*3,
ent="sent_seed",
purchase=function(_,ent) ent:SetSeed(4)
    for k=1,2 do
        local a = ents.Create("sent_seed")
        a:SetPos(ent:GetPos() + ent:GetUp()*24*k)
        a:Spawn()
        a:CPPISetOwner(ent.Owner)
        a:SetSeed(4)
    end
end,
draw=function(_,ent,b)
  ent:SetMaterial("models/gonzo/weed/weed")
  b:SetColor(Color(255,75,255))
end,
model="models/props_junk/watermelon01.mdl",
max=5})

--------------------------------------------------------------------------------

WEED_ITEMS:Add("plastic_pot",{name="Ведро",
category="Горшки",
description="Выглядит как обычное ведро с краской, но травка может спокойно расти тут!",
price=300,
ispot = true,
ent="sent_pot",
purchase=function(_,ent) ent:SetPot(2) end,
model="models/gonzo/weedb/pot2.mdl",
max=7})

WEED_ITEMS:Add("stone_pot",{name="Разбитый горшок",
category="Горшки",
description="Очень крепкий и может вмещать гораздо больше воды!",
price=500,
ispot = true,
ent="sent_pot",
purchase=function(_,ent) ent:SetPot(1) end,
model="models/gonzo/weedb/pot1.mdl",
max=7})

WEED_ITEMS:Add("cool_pot",{name="Цветочный горшок",
category="Горшки",
description="Это отличная ёмкость для выращивания травки!",
price=1000,
ispot = true,
ent="sent_pot",
purchase=function(_,ent) ent:SetPot(3) end,
model="models/gonzo/weedb/pot3.mdl",
max=7})

WEED_ITEMS:Add("extra_pot",{name="Большой горшок",
category="Горшки",
description="Хочешь вырастить сразу 3 семени за раз? Без проблем, вот моё предложение.",
price=2500,
ispot = true,
ent="sent_pot",
purchase=function(_,ent) ent:SetPot(4) end,
model="models/gonzo/weedb/pot4.mdl",
max=4})

-----------------------------------------------------------------------

WEED_ITEMS:Add("battery_simple",{name="Батарейка",
category="Энергия",
description="Тебе нужен быстрый и одноразовый источник энергии? Попробуй эту одноразовую батарейку!",
price=250,
ent="sent_battery",
purchase=function(_,ent) ent:SetBattery(1) end,
model="models/gonzo/weedb/battery.mdl",
max=6})

WEED_ITEMS:Add("battery_rechargeable",{name="Аккумулятор",
category="Энергия",
description="Тебе нужно продолжать своё производство? Бери многоразовый литиевый аккумулятор.",
price=2000,
ent="sent_battery",
purchase=function(_,ent) ent:SetBattery(2) end,
model="models/gonzo/weedb/battery.mdl",
max=3})

WEED_ITEMS:Add("charger",{name="Зарядная станция",
category="Энергия",
description="Подзаряжай свои аккумуляторы здесь! *ПРЕДУПРЕЖДЕНИЕ! Ты можешь подзарядить до 20 аккумуляторов до того как этот девайс сломается*",
price=4000,
ent="sent_charger",
model="models/gonzo/weedb/charger.mdl",
max=6})

-----------------------------------------------------------------------

WEED_ITEMS:Add("lamp_base",{name="Лампа",
category="Лампы",
description="Тебе нужна лампа, чтобы поддерживать травку в тепле? Без проблем! Эта лампа излучает тепло в области перед собой.",
price=2500,
ent="sent_light",
purchase=function(_,ent) ent:SetLight(1) end,
model="models/gonzo/weedb/lamp.mdl",
max=6})

WEED_ITEMS:Add("lamp_radial",{name="Радиальная лампа",
category="Лампы",
description="Тебе нужна лампа, чтобы поддерживать травку в тепле? Без проблем! Эта лампа излучает тепло в сетке вокруг себя.",
price=4000,
ent="sent_light",
purchase=function(_,ent) ent:SetLight(2) end,
model="models/gonzo/weedb/lamp2.mdl",
max=6})

-----------------------------------------------------------------------

WEED_ITEMS:Add("water_pot",{name="Лейка",
category="Вода",
description="Держите свою травку увлажненной с помощью этой обычной лейкой!",
price=400,
ent="sent_water_pot",
purchase=function(_,ent) ent:SetWater(1) end,
model="models/gonzo/weedb/water_pot.mdl",
max=8})

WEED_ITEMS:Add("water_shower",{name="Душ",
category="Вода",
description="Поливайте сразу несколько плантаций без каких-либо усилий!",
price=2000,
ent="sent_water_pot",
purchase=function(_,ent) ent:SetWater(2) end,
model="models/gonzo/weedb/shower.mdl",
max=5})

WEED_ITEMS:Add("water_tank",{name="Бак с водой",
category="Вода",
description="Извлекай влагу из пола! Ты можешь извлечь до "..WEED_CONFIG.WaterSourceBuckets.." леек!",
price=4000,
ent="sent_water_tank",
model="models/gonzo/weedb/water_source.mdl",
max=4})

WEED_ITEMS:Add("water_supply",{name="Водоснабжение",
category="Вода",
description="Восполни воду в душе, 3 заряда",
price=5000,
ent="sent_water_loader",
model="models/props_c17/canister01a.mdl",
max=3})

-----------------------------------------------------------------------

WEED_ITEMS:Add("base_soil",{name="Грунт",
category="Почва",
description="Делает ваши семена сильными и здоровыми!",
price=500,
purchase=function(_,ent) ent:SetSoil(1) end,
ent="sent_soil",
model="models/gonzo/weedb/Soil_bag.mdl",
max=5})

WEED_ITEMS:Add("acid_soil",{name="Кислотный грунт",
category="Почва",
description="Твоя травка будет расти быстрее, но она будет потреблять больше воды.",
price=1500,
purchase=function(_,ent) ent:SetSoil(2) end,
draw=function(_,ent) ent:SetSkin(1) end,
ent="sent_soil",
model="models/gonzo/weedb/Soil_bag.mdl",
max=5})

WEED_ITEMS:Add("soft_soil",{name="Мягкий грунт",
category="Почва",
description="Травка будет расти медленнее, но забудьте о поливе растения, которое растёт в этом грунте!",
price=3000,
purchase=function(_,ent) ent:SetSoil(3) end,
draw=function(_,ent) ent:SetSkin(2) end,
ent="sent_soil",
model="models/gonzo/weedb/Soil_bag.mdl",
max=5})

-----------------------------------------------------------------------


WEED_ITEMS:Add("messure",{name="Измерительный инструмент",
category="Инструменты",
description="Следите за здоровьем и уровнем воды своих растений, полезно с точностью проверять свою любовь",
price=350,
wep="sent_messure",
model="models/weapons/w_messure.mdl"})

--[[WEED_ITEMS:Add("magazine",{name="How to: Grow Weed! 101",
category="Tools",
description="Learn how to grow a plant! 101 before start to do weed",
price=60,
ent="sent_magazine",
model="models/props_lab/bindergreenlabel.mdl",
max=5})]]---

