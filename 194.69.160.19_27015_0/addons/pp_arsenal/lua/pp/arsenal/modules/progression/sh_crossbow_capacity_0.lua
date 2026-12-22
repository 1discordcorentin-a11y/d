-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_crossbow_capacity.lua
local P=PP_ARC9
P.SingleBoltClasses={arc9_cod2019_mm_crossbow=true,weapon_crossbow=true}
function P.IsSingleBolt(wep)
 return IsValid(wep) and (P.SingleBoltClasses[wep:GetClass()]
  or weapons.IsBasedOn(wep:GetClass(),"arc9_cod2019_mm_crossbow")) or false
end
local function patch(def)
 if not def then return end
 def.ClipSize=1 def.ChamberSize=0 def.ForceDefaultClip=1
 def.ForceDefaultAmmo=0

 def.Primary=table.Copy(def.Primary or {})
 def.Primary.ClipSize=1 def.Primary.DefaultClip=0

 def.InitialDefaultClip=function() end

 for _,name in ipairs({"GetValue","GetProcessedValue"}) do
  if isfunction(def[name]) then
   local key="PPSingleBolt_"..name local old=rawget(def,key)
   if not old or def[name]~=old.wrapper then
    local original=def[name]
    local wrapper=function(self,stat,...)
     if stat=="ClipSize" then return 1 end
     if stat=="ChamberSize" then return 0 end
     return original(self,stat,...)
    end
    def[name]=wrapper def[key]={wrapper=wrapper}
   end
  end
 end
end
function P.NormalizeSingleBolt(ent)
 if not P.IsSingleBolt(ent) then return end
 if ent.ARC9 then
  local data=ent:GetTable()

  if not data.PPSingleBolt_GetValue then data.GetValue=ent.GetValue end
  if not data.PPSingleBolt_GetProcessedValue then data.GetProcessedValue=ent.GetProcessedValue end
  patch(data)
 end
 if SERVER and ent:Clip1()>1 then ent:SetClip1(1) end

end
function P.InstallSingleBolt()
 local base=weapons.GetStored("arc9_cod2019_mm_crossbow")
 if not base then return false end
 patch(base)
 for _,row in ipairs(weapons.GetList()) do
  if row.ClassName and weapons.IsBasedOn(row.ClassName,"arc9_cod2019_mm_crossbow") then patch(weapons.GetStored(row.ClassName)) end
 end
 for _,ent in ipairs(ents.GetAll()) do if ent:IsWeapon() then P.NormalizeSingleBolt(ent) end end
 return true
end
hook.Add("OnEntityCreated","PP.ARC9.SingleBolt",function(ent)
 if IsValid(ent) and ent:IsWeapon() then timer.Simple(0,function() P.NormalizeSingleBolt(ent) end) end
end)
hook.Add("WeaponEquip","PP.ARC9.SingleBolt",function(ent) P.NormalizeSingleBolt(ent) end)
if SERVER then

 local meta=FindMetaTable("Player")
 P.SingleBoltOriginalGive=P.SingleBoltOriginalGive or meta.Give
 local original=P.SingleBoltOriginalGive
 meta.Give=function(ply,class,noAmmo,...)
  local single=P.SingleBoltClasses[class] or weapons.IsBasedOn(class,"arc9_cod2019_mm_crossbow")
  if not single then return original(ply,class,noAmmo,...) end
  if class~="weapon_crossbow" then patch(weapons.GetStored(class)) end
  local existing=ply:HasWeapon(class)
  local ammoBefore=ply:GetAmmo()
  local wep=original(ply,class,true,...)
  if IsValid(wep) then
   P.NormalizeSingleBolt(wep)
   if not existing then
    local ammo=wep:GetPrimaryAmmoType()

    if ammo and ammo>=0 then
     local previous=ammoBefore[ammo] or 0
     if ply:GetAmmoCount(ammo)>previous then ply:SetAmmo(previous,ammo) end
    end
   end
  end
  return wep
 end
end
hook.Add("InitPostEntity","PP.ARC9.SingleBolt",function() P.InstallSingleBolt() end)
hook.Add("OnReloaded","PP.ARC9.SingleBolt",function() timer.Simple(0,function() P.InstallSingleBolt() end) end)
timer.Create("PP.ARC9.SingleBolt.Ready",1,30,function()
 if P.InstallSingleBolt() then timer.Remove("PP.ARC9.SingleBolt.Ready") end
end)

