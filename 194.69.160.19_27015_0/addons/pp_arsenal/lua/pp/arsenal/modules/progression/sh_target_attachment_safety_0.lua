-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_target_attachment_safety.lua
local P=PP_ARC9
local function hiddenTarget(ent,depth)
 if not IsValid(ent) then return depth==0 end
 if ent:IsPlayer() and ((ent:GetMoveType()==MOVETYPE_NOCLIP and not ent:InVehicle())
  or ent.PP_CoreStaffNoClipActive==true or ent:GetNWBool("PP_CoreStaffNoClipActive",false)
  or ent:GetNWBool("sam_cloaked",false)) then return true end
 if PPSensors and PPSensors.Hidden(ent) then return true end
    if P.CountermeasureProtected and P.CountermeasureProtected(ent) then return true end

 if depth>=6 then return false end
 local owner=ent:GetOwner()
 if owner~=ent and IsValid(owner) and hiddenTarget(owner,depth+1) then return true end
 local parent=ent:GetParent()
 if parent~=ent and parent~=owner and IsValid(parent) and hiddenTarget(parent,depth+1) then return true end
 return false
end
function P.HiddenLockTarget(ent) return hiddenTarget(ent,0) end
local function clearLock(weapon)
 weapon.TargetEntity=nil
 weapon.StartTrackTime=0
 if weapon.SetLockOnTarget then weapon:SetLockOnTarget(NULL) end
 if weapon.SetLockedOn then weapon:SetLockedOn(false) end
 if weapon.SetLockOnStartTime then weapon:SetLockOnStartTime(0) end
end
local wrapped=setmetatable({},{__mode="k"})

P.MWLockModes={arc9_cod2019_la_jokr="TopAttack",arc9_cod2019_la_pila="TopAttack",arc9_cod2019_la_m32="LockAttack"}
local lockCone = math.cos(math.rad(5))
function P.MWLockThink(self)
 if PPGM.EMP.Active(self:GetOwner()) then
  if self.TargetEntity then clearLock(self) self.NextBeepTime=0 end
  return
 end
 local now=CurTime()
 local mode=self:GetCurrentFiremodeTable() or {}
 if self:GetSightAmount()<.75 or self:Clip1()<=0 or not mode[P.MWLockModes[self:GetClass()] or "TopAttack"] then
  self.TargetEntity=nil self.StartTrackTime=0 return
 end
 if self.TargetEntity and P.HiddenLockTarget(self.TargetEntity) then clearLock(self) self.NextBeepTime=0 end
 if (self.NextBeepTime or 0)>now then return end
 local owner,start,dir=self:GetOwner(),self:GetShootPos(),self:GetShootDir():Forward()
 local best,score=nil,0
 for _,ent in ipairs(ents.FindInCone(start+dir*32,dir,30000,lockCone)) do
  if not IsValid(ent) or ent==owner or ent:IsWorld() or ent.IsProjectile or ent.UnTrackable
   or ent:GetClass():find("prop_",1,true) then continue end
  local aa,bb=ent:GetRotatedAABB(ent:OBBMins(),ent:OBBMaxs())
  if math.abs(bb.x-aa.x)*math.abs(bb.y-aa.y)*math.abs(bb.z-aa.z)<=20000 then continue end
  local value=1+(ent:IsPlayer() and 5 or 0)+((ent:IsNPC() or ent:IsNextBot()) and 2 or 0)
   +((ent:IsVehicle() or ent.LVS) and 10 or 0)+(ent:Health()>0 and 5 or 0)
   +(ent:GetPos()-start):GetNormalized():Dot(dir)*5+(tonumber(ent.ARC9TrackingScore) or 0)
  if value>score and not P.HiddenLockTarget(ent) then
   local tr=util.TraceLine({start=start,endpos=ent:WorldSpaceCenter(),filter=owner,mask=MASK_SHOT})
   if tr.Entity==ent then best=ent score=value end
  end
 end
 if best~=self.TargetEntity then self.StartTrackTime=now end
 self.TargetEntity=best
 local locked=IsValid(best) and now-(self.StartTrackTime or now)>=math.max(.1,tonumber(self.LockTime) or 1)
 self.NextBeepTime=now+(locked and .15 or (IsValid(best) and .3 or .4))
 if CLIENT and IsValid(best) then
  self:EmitSound("weapons/cod2019/jokr/JOKR_ui_reticle_"..(locked and "locked" or "tracking")..".ogg",75,locked and 100 or 90)
 end
end
local function patch(tab)
 if not istable(tab) then return end
 local class=tab.ClassName or tab.Class
 if P.MWLockModes[class] and tab.Hook_Think2~=P.MWLockThink then
  tab.Hook_Think2=P.MWLockThink
  if tab.HookCache then tab.HookCache.Hook_Think2=nil end
 end

 local run=tab.RunHook
 if isfunction(run) and not wrapped[run] then
  local fn=function(self,name,data,...)
   local signalLost = name=="Hook_GetShootEntData" and PPGM.EMP.Active(self:GetOwner())
   if name=="Hook_GetShootEntData" and self.TargetEntity and (signalLost or P.HiddenLockTarget(self.TargetEntity)) then clearLock(self) end
   local result,any=run(self,name,data,...)
   if name=="Hook_GetShootEntData" and istable(result) and result.Target and (signalLost or P.HiddenLockTarget(result.Target)) then result.Target=nil end
   return result,any
  end
  wrapped[fn]=true tab.RunHook=fn
 end
 for _,name in ipairs({"CanLockOn","GetLockOnScore"}) do
  local original=tab[name]
  if isfunction(original) and not wrapped[original] then
   local score=name=="GetLockOnScore"
   local fn=function(self,ent,...)
    if PPGM.EMP.Active(self:GetOwner()) or P.HiddenLockTarget(ent) then
     if self.GetLockOnTarget and self:GetLockOnTarget()==ent then
      clearLock(self)
     end
     if score then return 0 end
     return false
    end
    return original(self,ent,...)
   end
   wrapped[fn]=true tab[name]=fn
  end
 end
end
local function patchWeapon(ent)
 if not IsValid(ent) or not ent:IsWeapon() or not ent.ARC9 then return end
 local tab=ent:GetTable()
 tab.ClassName=ent:GetClass()
 tab.RunHook=ent.RunHook
 tab.CanLockOn=ent.CanLockOn tab.GetLockOnScore=ent.GetLockOnScore patch(tab)

 local original=ent.GetLockOnTarget
 if isfunction(original) and not wrapped[original] then
  local fn=function(self,...)
   local target=original(self,...)
   if IsValid(target) and (PPGM.EMP.Active(self:GetOwner()) or P.HiddenLockTarget(target)) then clearLock(self) return NULL end
   return target
  end
  wrapped[fn]=true tab.GetLockOnTarget=fn
 end
end
P.ProtectLockWeapon=patchWeapon
P.Risers={cod2019_optic_riser=true,cod2019_optic_riser2=true}
local function protectRiser(att,id)
 if not P.Risers[id] or not att then return end
 att.Max=1
 for _,slot in ipairs(att.Attachments or {}) do
  slot.RejectAttachments=slot.RejectAttachments or {}
  for reject in pairs(P.Risers) do slot.RejectAttachments[reject]=true end
 end
end
hook.Add("ARC9_LoadAttachment","PP_ARC9.NoRiserStack",protectRiser)
function P.BlockRecursiveRiser(weapon,data)
 if not P.Risers[data.att] or not weapon.GetSubSlotList then return end
 for _,slot in ipairs(weapon:GetSubSlotList()) do
  if slot~=data.slottbl and P.Risers[slot.Installed] then return false end
 end
end
hook.Add("ARC9_Hook_BlockAttachment","PP_ARC9.NoRiserStack",function(weapon,data)
 if IsValid(weapon) and istable(data) then return P.BlockRecursiveRiser(weapon,data) end
end)
function P.InstallTargetAttachmentSafety()
 if not weapons.GetStored("arc9_base") then return false end
 patch(weapons.GetStored("arc9_base"))
 for _,def in ipairs(weapons.GetList()) do
  if def.ARC9 or (def.ClassName and weapons.IsBasedOn(def.ClassName,"arc9_base")) then
   patch(def) patch(weapons.GetStored(def.ClassName))
  end
 end
 for _,ent in ents.Iterator() do
  patchWeapon(ent)
 end
 if not ARC9 or not ARC9.GetAttTable then return false end
 for id in pairs(P.Risers) do
  protectRiser(ARC9.GetAttTable(id),id)
 end
 return true
end
timer.Create("PP_ARC9.TargetAttachmentSafety",1,30,function()
 if P.InstallTargetAttachmentSafety() then timer.Remove("PP_ARC9.TargetAttachmentSafety") end
end)
hook.Add("InitPostEntity","PP_ARC9.TargetAttachmentSafety",function() P.InstallTargetAttachmentSafety() end)
hook.Add("OnReloaded","PP_ARC9.TargetAttachmentSafety",function() timer.Simple(0,P.InstallTargetAttachmentSafety) end)
hook.Add("OnEntityCreated","PP_ARC9.TargetAttachmentSafety",function(ent)
 if not IsValid(ent) or not ent:IsWeapon() then return end
 timer.Simple(0,function() patchWeapon(ent) end)
end)
hook.Add("WeaponEquip","PP_ARC9.TargetAttachmentSafety",patchWeapon)
hook.Add("PlayerSwitchWeapon","PP_ARC9.TargetAttachmentSafety",function(_,_,weapon) patchWeapon(weapon) end)

