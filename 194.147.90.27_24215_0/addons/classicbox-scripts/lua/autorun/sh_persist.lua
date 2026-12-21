-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/sh_persist.lua
hook.Add("PreGamemodeLoaded","ClassicBox_Persist",function()
hook.Remove("InitPostEntity","PersistenceInit")
hook.Remove("PersistenceSave","PersistenceSave")
hook.Remove("PersistenceLoad","PersistenceLoad")
hook.Remove("ShutDown","SavePersistenceOnShutdown")
hook.Remove("LoadGModSave","LoadGModSave")
cvars.RemoveChangeCallback("sbox_persist")

properties.Add("persist",{
MenuLabel="#makepersistent",
Order=1499,
MenuIcon="icon16/link.png",
Filter=function(self,ent,ply)
if ent:IsPlayer()then return false end
 if!gamemode.Call("CanProperty",ply,"persist",ent)then return false end

 return!ent:GetNW2Bool("CBPersistent")
end,
Action=function(self,ent)
self:MsgStart()
net.WriteEntity(ent)
self:MsgEnd()
end,
Receive=function(self,length,ply)
local ent=net.ReadEntity()
if!IsValid(ent)then return end
 if!properties.CanBeTargeted(ent,ply)then return end
 if!self:Filter(ent,ply)then return end

 ent:SetNW2Bool("CBPersistent",true)
end
})

properties.Add("persist_end",{
MenuLabel="#stoppersisting",
Order=1499,
MenuIcon="icon16/link_break.png",
Filter=function(self,ent,ply)
if ent:IsPlayer()then return false end
 if!gamemode.Call("CanProperty",ply,"persist",ent)then return false end

 return ent:GetNW2Bool("CBPersistent")
end,
Action=function(self,ent)
self:MsgStart()
net.WriteEntity(ent)
self:MsgEnd()
end,
Receive=function(self,length,ply)
local ent=net.ReadEntity()
if!IsValid(ent)then return end
 if!properties.CanBeTargeted(ent,ply)then return end
 if!self:Filter(ent,ply)then return end

 ent:SetNW2Bool("CBPersistent",nil)
end
})

hook.Add("PhysgunPickup","ClassicBox_Persistent",function(ply,ent)
if ent:GetNW2Bool("CBPersistent")&&ent:CPPIGetOwner()==ply then
 return false
 end
 end)














end)
