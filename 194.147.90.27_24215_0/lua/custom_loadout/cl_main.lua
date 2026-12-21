-- oink.industries
-- lua source: lua/custom_loadout/cl_main.lua
function CLoadout:InitRegistry()
local registry={}
local categories={}

for _,v in pairs(list.Get("Weapon"))do
 if!v.ClassName||!v.Spawnable then continue end

 local cat=v.Category||"-"

if!isstring(cat)then
 cat=tostring(cat)
end

 categories[cat]=true

 if cat=="Other"then
 cat="#spawnmenu.category.other"
end


 registry[v.ClassName]={
adminOnly=v.AdminOnly,
name=(v.PrintName&&v.PrintName~="")&&v.PrintName||v.ClassName,
category=cat
}

if v.Primary&&!v.Primary.ClipSize then
 registry[v.ClassName].noPrimary=true
 end

 if v.Secondary&&!v.Secondary.ClipSize then
 registry[v.ClassName].noSecondary=true
 end
 end

 self.categories=table.GetKeys(categories)
self.weaponRegistry=registry

 table.sort(self.categories)
end

function CLoadout:GetAmmoLimits()
local cvarPrimaryLimit=GetConVar("custom_loadout_primary_limit")
local cvarSecondaryLimit=GetConVar("custom_loadout_secondary_limit")

return
 cvarPrimaryLimit&&cvarPrimaryLimit:GetInt()||5000,
cvarSecondaryLimit&&cvarSecondaryLimit:GetInt()||50
end

function CLoadout:FindLoadoutByName(name)
for k,v in ipairs(self.loadouts)do
 if v.name==name then return k end
 end
end

function CLoadout:CreateLoadout(name,items,preferred)
local loadout={
name="My Loadout",
items={}
}

if name&&isstring(name)then
 loadout.name=name
 end

 if preferred&&isstring(preferred)then
 loadout.preferred=preferred
 end

 if istable(items)&&table.IsSequential(items)then
 for _,item in ipairs(items)do
 loadout.items[#loadout.items+1]={
item[1],
tonumber(item[2])||0,
tonumber(item[3])||0
}
end
 end

 return table.insert(self.loadouts,loadout)
end

function CLoadout:DeleteLoadout(index)
table.remove(self.loadouts,index)

if#self.loadouts==0 then
 self:CreateLoadout()
end

 self.loadoutIndex=#self.loadouts
 self:UpdateLists()
end

function CLoadout:Apply()
local data={enabled=false}

if self.enabled then
 local loadout=self.loadouts[self.loadoutIndex]

data.enabled=true
 data.items=loadout.items
 data.preferred=loadout.preferred
 end

 data=util.Compress(util.TableToJSON(data))

if!data then
 CLoadout.PrintF("Failed to compress the loadout data!")

return
 end

 net.Start("cloadout.apply",false)
net.WriteData(data,#data)
net.SendToServer()
end

function CLoadout:Save()
file.Write(
"custom_loadout.txt",
util.TableToJSON({
enabled=self.enabled,
loadouts=self.loadouts,
loadout_index=self.loadoutIndex
})
)
end

function CLoadout:AddWeapon(class)
local items=self.loadouts[self.loadoutIndex].items

 if#items<self:GetWeaponLimit()then
 table.insert(items,{class,200,1})
else
 Derma_Message("#cloadout.weapon_limit","#cloadout.title","#cloadout.ok")
end
end

function CLoadout:AddInventoryWeapons()
local items=self.loadouts[self.loadoutIndex].items


 local alreadyInLoadout={}

for _,v in ipairs(items)do
 alreadyInLoadout[v[1]]=true
 end


 local weaponsList=LocalPlayer():GetWeapons()

for _,v in ipairs(weaponsList)do
 local class=(v.GetClass&&v:GetClass())||v.ClassName

 if!alreadyInLoadout[class]then
 table.insert(
self.loadouts[self.loadoutIndex].items,
{class,200,1}
)
end
 end

 self:UpdateLists()
end

function CLoadout:RemoveWeapon(index)
table.remove(self.loadouts[self.loadoutIndex].items,index)
end

function CLoadout:PreferWeapon(class)
self.loadouts[self.loadoutIndex].preferred=class
 self:UpdateLoadoutList()
self:Save()
end

function CLoadout:Init()

self.filter=""


self.enabled=false
 self.loadoutIndex=1
 self.loadouts={}


if IsValid(self.frame)then
 self.frame:Close()
self.frame=nil
 end

 self:Load()

if#self.loadouts==0 then
 self:CreateLoadout()
end

 self:Apply()
end

function CLoadout:Load()
if!file.Exists("custom_loadout.txt","DATA")then return end

 local data=file.Read("custom_loadout.txt","DATA")

if!data||data==""then
 CLoadout.PrintF("No Custom Loadout data on disk.")
return
 end

 data=util.JSONToTable(data)

if!data then
 CLoadout.PrintF("Failed to parse the loadout data!")
return
 end

 if data.enabled then
 self.enabled=true
 end

 if data.loadout_index then
 self.loadoutIndex=tonumber(data.loadout_index)||1
 end

 if istable(data.loadouts)&&table.IsSequential(data.loadouts)then
 for _,v in ipairs(data.loadouts)do
 self:CreateLoadout(v.name,v.items,v.preferred)
end
 end
end


hook.Add("InitPostEntity","CLoadout_Initialize",function()
hook.Remove("InitPostEntity","CLoadout_Initialize")



timer.Simple(1,function()CLoadout:Init()end)
end)

hook.Add("OnPlayerChat","CLoadout_ChatCommand",function(ply,text)
if ply~=LocalPlayer()then return end
 if text[1]~="!"then return end

 if string.lower(string.Trim(text))=="!loadout"then
 CLoadout:ShowPanel()
end
end)

concommand.Add(
"custom_loadout_open",
function()CLoadout:ShowPanel()end,
nil,
"Opens the loadout customization window."
)

if engine.ActiveGamemode()=="sandbox"then
 list.Set(
"DesktopWindows",
"CLoadoutDesktopIcon",
{
title=language.GetPhrase("cloadout.title"),
icon="entities/weapon_smg1.png",
init=function()CLoadout:ShowPanel()end
}
)
end
