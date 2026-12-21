-- oink.industries
-- lua source: addons/igs/lua/igs/extensions/extra.lua
local STORE_ITEM=MT_IGSItem

function STORE_ITEM:SetMaxGlobalPurchases(iMax)
IGS.nw.Register("total_purchases_".. self:UID())
:Write(net.WriteUInt,8)
:Read(net.ReadUInt,8)
:SetGlobal():SetHook("total_purchases_".. self:UID())

do
 hook.Add("total_purchases_".. self:UID(),self:UID(),function(purchased)
if self.user_icon==nil then
 self.user_icon=tobool(self.icon)
end

 if purchased>=iMax then
 self:SetHidden()
end
 end)



end

 return self:SetMeta("global_limit",iMax)
end

hook.Add("IGS.CanPlayerBuyItem","GlobalLimit",function(_,ITEM)








end)

hook.Add("IGS.PlayerPurchasedItem","GlobalLimit",function(_,ITEM)











end)






function STORE_ITEM:SetMaxPlayerPurchases(iLimit)
return self:SetOnBuy(function(pl)
local limit=self:GetMeta("purchasesLimit")
if limit then
 local key=string.format("igs:purchases:%s:%s",pl:UniqueID(),self:UID())
local now_purchased=bib.getNum(key,0)+1
 bib.setNum(key,now_purchased)
IGS.Notify(pl,"Вы купили ".. self:Name().. " ".. now_purchased .. " раз из ".. limit)
end
 end):SetMeta("purchasesLimit",iLimit)
end


hook.Add("IGS.CanPlayerBuyItem","PlayerLimit",function(pl,ITEM)







end)






function STORE_ITEM:SetGlobal(b)
return self:SetMeta("global",b~=false)
end

hook.Add("IGS.PlayerActivatedItem","IGS.GlobalPurchase",function(pl,ITEM)









end)






local function giveRandomItem(pl,tItems)
local WINNED_ITEM=table.Random(tItems)

IGS.PlayerActivateItem(pl,WINNED_ITEM:UID(),function()
IGS.Notify(pl,"Вы получили ".. WINNED_ITEM:Name())
end)
end


function STORE_ITEM:SetRandom(tItems)
return self:SetInstaller(function(pl)
giveRandomItem(pl,self:GetMeta("random_items"))
end):SetMeta("random_items",tItems)
end


local function giveItemsSet(pl,tItems)
local added=0
 for _,ITEM in ipairs(tItems)do
 IGS.AddToInventory(pl,ITEM:UID(),function()
added=added+1
 if added==#tItems then
 IGS.Notify(pl,"В ваш инвентарь добавлено ".. added .. " предметов")
end
 end)
end
end



function STORE_ITEM:SetItems(tItems)
return self:SetInstaller(function(pl)
giveItemsSet(pl,self:GetMeta("items_set"))
end):SetMeta("items_set",tItems)
end
