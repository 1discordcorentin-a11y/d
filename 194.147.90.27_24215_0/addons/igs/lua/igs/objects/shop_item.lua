-- oink.industries
-- lua source: addons/igs/lua/igs/objects/shop_item.lua
setmetatable(IGS,{
__call=function(self,...)
return self.AddItem(...)
end
})






local STORE_ITEM=MT_IGSItem||{}
STORE_ITEM.__index=STORE_ITEM
MT_IGSItem=STORE_ITEM

local function set(self,var,val)
self[var]=val
 return self
end





function STORE_ITEM:Name()
return self.name
end

function STORE_ITEM:UID()
return self.uid
end

function STORE_ITEM:ID()
return self.id
end


function STORE_ITEM:Group()
return self.group
end





function STORE_ITEM:SetPrice(iPrice)
return set(self,"price",iPrice)
end



function STORE_ITEM:Price()
return self.price
end




function STORE_ITEM:SetGetPrice(fGetPrice)
return set(self,"getprice",fGetPrice)
end

function STORE_ITEM:GetPrice(pl)
local price_override=hook.Run("IGS.ItemPriceOverride",self,pl)
if price_override then return price_override end

 local getprice=self.getprice&&self.getprice(pl,self)
return getprice||self.price
end


function STORE_ITEM:SetDescription(sDesc,bAppend)
return set(self,"description",bAppend&&(self:Description().. sDesc)||sDesc)
end

function STORE_ITEM:Description()
return self.description
end



function STORE_ITEM:SetIcon(sIcon,sMode)
return CLIENT&&set(self,"icon",{
icon=sIcon,
mode=sMode,
})||self
end

function STORE_ITEM:ICON()
if self.icon then
 return self.icon["icon"],self.icon["mode"]
end
end


function STORE_ITEM:SetHighlightColor(color)
return CLIENT&&set(self,"highlight",color)||self
end

function STORE_ITEM:GetHighlightColor()
return self.highlight
end


function STORE_ITEM:SetCategory(sCat)
return set(self,"category",sCat)
end

function STORE_ITEM:Category()
return self.category
end


function STORE_ITEM:SetTerm(iDays)
return set(self,"termin",iDays)
end

function STORE_ITEM:SetPerma()
return self:SetTerm(nil)
end

function STORE_ITEM:Term()
return self.termin
end


function STORE_ITEM:SetStackable(b)
return set(self,"stackable",b~=false)
end

function STORE_ITEM:IsStackable()
return self.stackable
end


function STORE_ITEM:SetNetworked(b)
return set(self,"networked",b~=false)
end


function STORE_ITEM:SetImage(sUrl)
return set(self,"image_url",sUrl)
end

function STORE_ITEM:IMG()
return self.image_url
end

function STORE_ITEM:SetCanSee(func_or_bool)
return set(self,"cansee",func_or_bool)
end

function STORE_ITEM:CanSee(pl)
if self.cansee~=nil then
 if type(self.cansee)=="boolean"then
 return self.cansee
 end
 return self.cansee(pl)~=false
 end
 return true
end




function STORE_ITEM:SetHidden(b)
return self:SetCanSee(function()return b~=false end)
end


function STORE_ITEM:IsHidden()
IGS.prints("ФУНКЦИЯ ","ITEM:IsHidden()"," УСТАРЕЛА. ИСПОЛЬЗУЙТЕ ","ITEM:CanSee(pl)")
return self:CanSee(CLIENT&&LocalPlayer())
end


function STORE_ITEM:SetMeta(key,value)
if!self.meta then self.meta={}end
 self.meta[key]=value
 return self
end

function STORE_ITEM:GetMeta(key)
return self.meta&&self.meta[key]
end

function STORE_ITEM:SetDiscountedFrom(i)
return set(self,"discounted_from",i)
end












function STORE_ITEM:SetCanBuy(fCallback)
return SERVER&&set(self,"canbuy",fCallback)||self
end


function STORE_ITEM:SetOnBuy(fCallback)
return SERVER&&set(self,"onbuy",fCallback)||self
end



function STORE_ITEM:SetInstaller(fCallback)
return SERVER&&set(self,"installer",fCallback)||self
end


function STORE_ITEM:SetCanActivate(fCallback)
return SERVER&&set(self,"canactivate",fCallback)||self
end




function STORE_ITEM:SetOnActivate(fCallback)
return SERVER&&set(self,"onactivate",fCallback)||self
end


function STORE_ITEM:SetValidator(fChecker)
return SERVER&&set(self,"validator",fChecker)||self
end












































































function STORE_ITEM:Insert(to,key)
to[key]=to[key]||{}
if!table.HasValue(to[key],self)then
 table.insert(to[key],self)
end
 return key
end





function STORE_ITEM:AddHook(sHook,fCallback)
local uid=self:UID()
hook.Add(sHook,"item.".. uid,function(pl,...)
if pl:HasPurchase(uid)then
 return fCallback(pl,...)
end
 end)
return self
end

function STORE_ITEM:AddServerHook(sHook,fCallback)
return SERVER&&self:AddHook(sHook,fCallback)||self
end

function STORE_ITEM:AddClientHook(sHook,fCallback)
return CLIENT&&self:AddHook(sHook,fCallback)||self
end




function IGS.Item(sName,sUID)
return setmetatable({
name=sName,
uid=sUID,

description="",
termin=0
},STORE_ITEM)
end



IGS.ITEMS=IGS.ITEMS||{
STORED={},
MAP={},
}

function IGS.AddItem(sName,sUID,iPrice)
sUID=sUID:lower()



if#sUID>28 then
 IGS.prints(Color(250,20,20),"",
"UID ",sUID," имеет длину свыше 28 символов, что не допускается\n"..
 "Причиной также могут стать кириллические (русские) или иные (emoji) символы.\n"..
 "UniqueID предмета должен состоять из маленьких английских (латинских) букв без пробелов и быть короче 28 символов"
)


local old=sUID
 sUID=old:sub(1,28)
IGS.prints("UID ",old," сокращен до ",sUID)
end



 local ITEM=IGS.ITEMS.MAP[sUID]
if ITEM then
 ITEM:SetPrice(iPrice||ITEM.price)
ITEM.name=sName

 return ITEM
 end

 local t=IGS.Item(sName,sUID)
t.id=#IGS.ITEMS.STORED+1

 if iPrice then
 t:SetPrice(iPrice)
end

 IGS.ITEMS.MAP[t.uid]=t
 IGS.ITEMS.STORED[t.id]=t

 return t
end


local null=IGS.Item("null","null"):SetPrice(0)
:SetDescription("Этот предмет, скорее всего, когда-то существовал или существует на другом сервере, но не здесь")
:SetIcon("icons/fa32/question-circle.png")
:SetCanBuy(function()return "Этого предмета на сервере нет. Как вы нашли его?"end)
:SetCanActivate(function()return "Этого предмета на сервере нет. Можете уничтожить его"end)
:SetCanSee(false)

null.isnull=true
null.id=0



function IGS.GetItem(id_or_uid)
return IGS.ITEMS.STORED[id_or_uid]||IGS.ITEMS.MAP[id_or_uid]
end

function IGS.GetItemByUID(sUID)
return IGS.ITEMS.MAP[sUID:lower()]||null
end

function IGS.GetItems()
return IGS.ITEMS.STORED
end
