-- oink.industries
-- lua source: addons/igs/lua/igs/settings/sh_additems.lua
IGS.VIPGroups={}

local function CreateVIP(printname,classname,time,price,discountfrom)
local vip=IGS(printname,classname)
vip:SetTerm(time)
vip:SetPrice(price)
vip:SetDiscountedFrom(discountfrom)
vip:SetIcon("icons/fa32/user-plus.png")
vip:SetCategory("Группы")
vip:SetDescription([[
	Дает эксклюзивные возможности на сервере:

	Скидка 50% на все временные предметы в магазине
	Увеличенные вдвое лимиты на спавны (в 10 раз для NPC)
	Возможность постоянно спавнить всех запрещенных NPC
	Возможность постоянно спавнить мэнхэк-пушку и флешетт-пушку
	Возможность установить пользовательский анимированный фон своему профилю в ТАБ-е
	Возможность установить пользовательский титул в чате
	Двойной голос при голосовании за смену карты
	Доступ к обычному дубликатору и спавну дюпов из мастерской
	Доступ к зарезервированному слоту на сервере
	Доступ к Starfall и PAC3 до 1 часа

	Список будет пополнятся]]
)

if time==-1 then
 vip:SetPerma()
else
 vip:SetTerm(time)
end

 vip:SetOnActivate(function(ply)
ply:SetCBBool("CB_VIP",true)
end)

vip:SetCanActivate(function(ply)
if IGS.PlayerHasOneOf(ply,IGS.VIPGroups)then
 return "У вас уже действует эта услуга"
end
 end)

table.insert(IGS.VIPGroups,vip)
end

CreateVIP("VIP на 7 дней","vip_7",7,125)
CreateVIP("VIP на 30 дней","vip_30",30,250)
CreateVIP("VIP на 60 дней","vip_60",60,450,500)
CreateVIP("VIP навсегда","vip",-1,650,750)






































local function CreatePoints(printname,classname,count,price,discountfrom)
local points=IGS(printname,classname)
points:SetPrice(price)
points:SetStackable()
points:SetDiscountedFrom(discountfrom)
points:SetIcon("icons/fa32/usd.png")
points:SetCategory("Поинты")
points:SetDescription("Выдает вам ".. count .. " поинтов")

points:SetOnActivate(function(ply)
ply:AddPoints(count)
end)
end

CreatePoints("250 поинтов","points_250",250,125)
CreatePoints("500 поинтов","points_500",500,225,250)
CreatePoints("1000 поинтов","points_750",1000,400,500)
