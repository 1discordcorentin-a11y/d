-- oink.industries
-- lua source: addons/igs/lua/igs/interface/activities/main.lua
local null=function()end
local etoGlavnayaVkladkaBlya=true

hook.Add("IGS.CatchActivities","main",function(activity,sidebar)

local bg=sidebar:AddPage("Последние покупки")


local tagspan=uigs.Create("Panel",bg)
tagspan:SetWide(activity:GetWide())
tagspan.Paint=function(s,w,h)
IGS.S.Panel(s,w,h,nil,nil,nil,true)
end


 bg.tags=uigs.Create("DIconLayout",function(tags)
tags:SetWide(activity:GetWide()- 5 - 5)
tags:SetPos(5,5)
tags:SetSpaceX(10)
tags:SetSpaceY(10)
tags.Paint=null

 function tags:AddTag(sName,doClick)
local tag=uigs.Create("igs_button")
tag:SetTall(18)
tag:SetText(" ".. sName .. " ")
tag:SizeToContents()
tag.DoClick=doClick

 self:Add(tag)

tags:InvalidateLayout(true)
tagspan:SetTall(tags:GetTall()+5+5)

local y=tagspan:GetTall()





bg.categs:SetTall(activity:GetTall()- y - activity.tabBar:GetTall())
bg.categs:SetPos(0,y)
return tag
 end
 end,tagspan)

bg.categs=uigs.Create("igs_panels_layout_list",bg)
bg.categs:DisableAlignment(true)
bg.categs:SetWide(activity:GetWide())







local cats={}

local function addItems(fItemsFilter,fGroupFilter)
local rows={}

for _,GROUP in pairs(IGS.GetGroups())do
 if!fGroupFilter||fGroupFilter(GROUP)~=false then
 local pnl=uigs.Create("igs_group"):SetGroup(GROUP)
pnl.category=GROUP:Items()[1].item:Category()

table.insert(rows,pnl)
end
 end

 local check_skip=function(ITEM)
return ITEM.isnull
||(!ITEM:CanSee(LocalPlayer()))
||ITEM:Group()
||(fItemsFilter&&fItemsFilter(ITEM)==false)
end




 for _,ITEM in pairs(IGS.GetItems())do
 if!check_skip(ITEM)then
 local pnl=uigs.Create("igs_item"):SetItem(ITEM)
pnl.category=ITEM:Category()

table.insert(rows,pnl)
end
 end

 for _,pnl in ipairs(rows)do
 bg.categs:Add(pnl,pnl.category||"Разное").title:SetTextColor(IGS.col.TEXT_HARD)
cats[pnl.category||"Разное"]=true
 end
 end
 addItems()






bg.tags:AddTag("Сброс фильтров",function()bg.categs:Clear()addItems()end)
:SetActive(true)

for categ in pairs(cats)do
 bg.tags:AddTag(categ,function(self)
bg.categs:Clear()


addItems(function(ITEM)
return self.categ=="Разное"&&!ITEM:Category()||(ITEM:Category()==self.categ)
end,function(GROUP)
return self.categ=="Разное"&&!GROUP:Items()[1].item:Category()||(GROUP:Items()[1].item:Category()==self.categ)
end)
end).categ=categ
 end






 IGS.GetLatestPurchases(function(latest_purchases)
if!IsValid(activity)then return end

 local function addPurchasePanel(v)
local b=uigs.Create("Panel")
b:SetTall(IGS.SERVERS.TOTAL>1&&100||100 - 20)
b:DockPadding(5,5,5,5)

local pnl=uigs.Create("Panel",b)
pnl:Dock(FILL)
pnl:DockPadding(5,5,5,5)
pnl.Paint=IGS.S.RoundedPanel
 function pnl:AddRow(sName,value)
local row=uigs.Create("Panel",pnl)
row:Dock(TOP)
row:SetTall(20)




uigs.Create("DLabel",function(name)
name:Dock(LEFT)
name:SetWide(55)
name:SetText(sName)
name:SetFont("igs.18")
name:SetTextColor(IGS.col.TEXT_HARD)
name:SetContentAlignment(6)
end,row)

uigs.Create("DLabel",function(name)
name:Dock(FILL)
name:SetText(value)
name:SetFont("igs.18")
name:SetTextColor(IGS.col.TEXT_SOFT)
name:SetContentAlignment(4)
end,row)
end


 uigs.Create("DButton",function(name)
name:Dock(TOP)
name:SetTall(20)
name:SetText(IGS.GetItemByUID(v.item):Name())
name:SetFont("igs.18")
name:SetTextColor(IGS.col.HIGHLIGHTING)
name:SetContentAlignment(4)
name.Paint=null
 name.DoClick=function()
IGS.WIN.Item(v.item)
end
 end,b)

pnl:AddRow("Купил: ",v.nick||"NoName")
if IGS.SERVERS.TOTAL>1 then
 pnl:AddRow("На: ",IGS.ServerName(v.server))


end
 pnl:AddRow("До: ",IGS.TimestampToDate(v.expire)||"навсегда")

bg.side:AddItem(b)
end

 for _,purchase in ipairs(latest_purchases)do
 local ITEM=IGS.GetItemByUID(purchase.item)
if!ITEM.isnull then
 addPurchasePanel(purchase)
end
 end
 end)

activity:AddTab("Услуги",bg,"materials/icons/fa32/rub.png",etoGlavnayaVkladkaBlya)
end)
