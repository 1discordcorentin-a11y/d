-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/wrecks/sh_lvs_wrecks.lua
local project=include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("runtime_config")
assert(PPGM and PPGM.BodyClassification and isfunction(PPGM.BodyClassification.IsPlayerBody),"body_classification_contract_missing")
PPLVSWrecks=PPLVSWrecks or {}
local R=PPLVSWrecks
R.IsPlayerBody=PPGM.BodyClassification.IsPlayerBody
local function syncLegacy()
    local legacy=PPNPCRuntime
    if not istable(legacy) then return end
    legacy.Wrecks=R.Wrecks
    legacy.IdleVehicles=R.IdleVehicles
    legacy.WreckVisuals=R.WreckVisuals
    legacy.IsIdleVehicle=R.IsIdleVehicle
    legacy.TrackIdleVehicle=R.TrackIdleVehicle
    legacy.TrackWreck=R.TrackWreck
end
function R.BindLegacy(legacy)
    if not istable(legacy) or legacy~=PPNPCRuntime then return false end
    syncLegacy()
    return true
end
local lifetime,fade=300,3
local idleLifetime=1800
local startKey="PP.LVS.WreckFade"
if SERVER then
 util.AddNetworkString("PP.LVS.WreckFade")
 R.Wrecks=R.Wrecks or {}
 R.IdleVehicles=R.IdleVehicles or {}
 local cancelFade
 local function protected(ent)
  return ent:IsPlayer() or (ent:GetClass()=="prop_ragdoll" and R.IsPlayerBody(ent))
 end
 local function occupied(ent,visited)
  if not IsValid(ent) then return false end
  visited=visited or {}
  if visited[ent] then return false end
  visited[ent]=true
  if ent.GetDriver and IsValid(ent:GetDriver()) then return true end
  if ent.GetDriverSeat and occupied(ent:GetDriverSeat(),visited) then return true end
  if ent.GetPassengerSeats then
   for _,pod in pairs(ent:GetPassengerSeats() or {}) do if occupied(pod,visited) then return true end end
  end
  for _,child in ipairs(ent:GetChildren()) do if occupied(child,visited) then return true end end
  return false
 end
 function R.IsIdleVehicle(ent)
  if not IsValid(ent) or protected(ent) then return false end
  if ent.LVS then return ent.GetDriverSeat~=nil and ent.GetHP~=nil end
  return ent:IsVehicle() and ent:GetClass()~="prop_vehicle_prisoner_pod" and not IsValid(ent:GetParent())
 end
 function R.TrackIdleVehicle(ent)
  if not R.IsIdleVehicle(ent) or R.Wrecks[ent] then return end
  if ent.IsDestroyed and ent:IsDestroyed() then return end
  if not R.IdleVehicles[ent] then R.IdleVehicles[ent]={emptySince=CurTime()} end
 end
 function R.TrackWreck(ent,expires)
  if not IsValid(ent) or protected(ent) then return end
  local idle=R.IdleVehicles[ent]
  if idle and idle.started and cancelFade then cancelFade(ent) end
  R.IdleVehicles[ent]=nil
  if not R.Wrecks[ent] then R.Wrecks[ent]={expires=expires or CurTime()+lifetime} end
 end
 hook.Add("LVS.OnVehicleDestroyed","PP.LVS.Wrecks",function(ent) R.TrackWreck(ent) end)
 local function inspect(ent)
  if not IsValid(ent) then return end
  local class=ent:GetClass()
  if class=="lvs_wheeldrive_destruction" then
   R.TrackWreck(ent)
   for _,gib in pairs(ent.Gibs or {}) do R.TrackWreck(gib,R.Wrecks[ent].expires) end
  elseif ent.LVS and ent.IsDestroyed and ent:IsDestroyed() then R.TrackWreck(ent)
  else R.TrackIdleVehicle(ent) end
 end
 hook.Add("OnEntityCreated","PP.LVS.Wrecks",function(ent)
  timer.Simple(0,function() inspect(ent) end)
 end)
 timer.Simple(0,function() for _,ent in ipairs(ents.GetAll()) do inspect(ent) end end)
 local function beginFade(ent,started,visited)
  if not IsValid(ent) or visited[ent] or protected(ent) then return end
  visited[ent]=true
  ent.PPLVSWreckRenderMode=ent:GetRenderMode()
  ent:SetNWFloat(startKey,started) ent:SetRenderMode(RENDERMODE_TRANSALPHA)
  net.Start("PP.LVS.WreckFade") net.WriteEntity(ent) net.WriteFloat(started) net.Broadcast()
  ent:DrawShadow(false)
  for _,child in ipairs(ent:GetChildren()) do beginFade(child,started,visited) end
 end
 cancelFade=function(ent)
  if not IsValid(ent) or protected(ent) then return end
  ent:SetNWFloat(startKey,0)
  if ent.PPLVSWreckRenderMode then ent:SetRenderMode(ent.PPLVSWreckRenderMode) ent.PPLVSWreckRenderMode=nil end
  ent:DrawShadow(true)
  net.Start("PP.LVS.WreckFade") net.WriteEntity(ent) net.WriteFloat(0) net.Broadcast()
  for _,child in ipairs(ent:GetChildren()) do cancelFade(child) end
 end
	local equipment = {}
	local function fadeParts(ent, at)
		local visited = {}
		local function apply(part)
			if not IsValid(part) then return end
			if at then beginFade(part, at, visited) else cancelFade(part) end
		end
		apply(ent)
		apply(ent.PPZipPeer)
		for panel in pairs(ent.PPFinalsPanels or {}) do apply(panel) end
	end

	local function touchMaterial(ent)
		local row = equipment[ent]
		if not row then return end
		row.last = CurTime()
		if row.started then
			fadeParts(ent)
			row.started = nil
		end
	end

	hook.Add("PP.Tablet.MaterialDelivered", "pp/lvs/equipment", function(ent)
		local class = ent:GetClass()
		if class:find("_companion$", 1) or class == "pp_tablet_aps" or class == "pp_tablet_guardian"
			or class == "pp_tablet_heal_emitter" or R.IsIdleVehicle(ent) then return end
		equipment[ent] = {last = CurTime()}
		ent.PPTabletUsed = touchMaterial
		for panel in pairs(ent.PPFinalsPanels or {}) do panel.PPTabletRoot = ent end
	end)
	hook.Add("PP_Core.AmmoCrateRefilledPlayer", "pp/lvs/used-crate", function(_, crate) touchMaterial(crate) end)
	hook.Add("PlayerUse", "pp/lvs/used-equipment", function(_, ent)
		if equipment[ent] then touchMaterial(ent) end
	end)
	hook.Add("EntityTakeDamage", "pp/lvs/barrier-use", function(ent, info)
		if ent.PPTabletRoot and info:GetDamage() > 0 then touchMaterial(ent.PPTabletRoot) end
	end)
	local function expireEquipment(now)
		for ent, row in pairs(equipment) do
			if not IsValid(ent) then
				equipment[ent] = nil
			elseif ent:GetClass() == "drivable_wheelchair" and occupied(ent) then
				touchMaterial(ent)
			elseif row.started and now >= row.started + fade then
				equipment[ent] = nil
				ent:Remove()
			elseif not row.started and now >= row.last + idleLifetime then
				row.started = now
				fadeParts(ent, now)
			end
		end
	end

 timer.Create("PP.LVS.IdleExpiry",1,0,function()
	expireEquipment(CurTime())
  local now=CurTime()
  for ent,row in pairs(R.IdleVehicles) do
   if not R.IsIdleVehicle(ent) then R.IdleVehicles[ent]=nil
   elseif ent.IsDestroyed and ent:IsDestroyed() then R.TrackWreck(ent)
   elseif occupied(ent) then
    row.emptySince=now
    if row.started then cancelFade(ent) row.started=nil end
   elseif row.started and now>=row.started+fade then
    ent:Remove() R.IdleVehicles[ent]=nil
   elseif now>=row.emptySince+idleLifetime and not row.started then
    row.started=now beginFade(ent,now,{})
   end
  end
 end)
 hook.Add("PlayerEnteredVehicle","PP.LVS.IdleExpiry",function(ply,pod)
  local ent=IsValid(pod) and pod.lvsGetVehicle and pod:lvsGetVehicle() or pod
  local row=R.IdleVehicles[ent]
  if row then
   row.emptySince=CurTime()
   if row.started then cancelFade(ent) row.started=nil end
  end
 end)
 hook.Add("PlayerLeaveVehicle","PP.LVS.IdleExpiry",function(ply,pod)
  local ent=IsValid(pod) and pod.lvsGetVehicle and pod:lvsGetVehicle() or pod
  local row=R.IdleVehicles[ent]
  if row then row.emptySince=CurTime() end
 end)
 timer.Create("PP.LVS.WreckExpiry",.25,0,function()
  local now=CurTime()
  for ent,row in pairs(R.Wrecks) do
   if not IsValid(ent) then R.Wrecks[ent]=nil
   elseif ent.LVS and ent.IsDestroyed and not ent:IsDestroyed() then
    R.Wrecks[ent]=nil
    cancelFade(ent)
    R.TrackIdleVehicle(ent)
   elseif now>=row.expires+fade then ent:Remove() R.Wrecks[ent]=nil
   elseif now>=row.expires and not row.started then
    row.started=true beginFade(ent,row.expires,{})
   end
  end
 end)
 hook.Add("EntityRemoved","PP.LVS.Wrecks",function(ent) R.Wrecks[ent]=nil R.IdleVehicles[ent]=nil end)
 hook.Add("PostCleanupMap","PP.LVS.Wrecks",function()
  R.Wrecks={} R.IdleVehicles={} syncLegacy()
  timer.Simple(0,function() for _,ent in ipairs(ents.GetAll()) do inspect(ent) end end)
 end)
else
 for ent,row in pairs(R.WreckVisuals or {}) do
  if IsValid(ent) and ent.RenderOverride==row.wrapper then ent.RenderOverride=row.original end
 end
 local active={} R.WreckVisuals=active syncLegacy()
 local function watch(ent, started)
  if not IsValid(ent) then return end
  started = started or ent:GetNWFloat(startKey,0)
  if started<=0 then
   local row=active[ent]
   if row and ent.RenderOverride==row.wrapper then ent.RenderOverride=row.original end
   active[ent]=nil return
  end
  if active[ent] and active[ent].started==started then return end
  if active[ent] then
   local row=active[ent]
   if ent.RenderOverride==row.wrapper then ent.RenderOverride=row.original end
  end
  local original=ent.RenderOverride
  local wrapper=function(self)
   local start=started
   local alpha=start>0 and math.Clamp(1-(CurTime()-start)/fade,0,1) or 1
   local blend=render.GetBlend() render.SetBlend(blend*alpha)
   local ok,err=pcall(original or self.Draw or self.DrawModel,self)
   render.SetBlend(blend)
   if not ok then ErrorNoHalt("[PP LVS] Fondu : "..tostring(err).."\n") end
  end
  active[ent]={original=original,wrapper=wrapper,started=started} ent.RenderOverride=wrapper
 end
 local polling = {}
 local listeners = R.WreckFadeListeners or setmetatable({}, {__mode = "k"})
 R.WreckFadeListeners = listeners
 R.ApplyWreckFade = watch
 R.WreckFadeProxy = R.WreckFadeProxy or function(ent, _, _, started)
  if isnumber(started) then R.ApplyWreckFade(ent, started) end
 end
 local proxy = R.WreckFadeProxy
 local function observe(ent, started)
  if not IsValid(ent) then return end
  if not listeners[ent] then
   local existing = ent.GetNWVarProxy and ent:GetNWVarProxy(startKey)
   if existing == proxy then
    listeners[ent] = true
   elseif not existing and ent.SetNWVarProxy then
    ent:SetNWVarProxy(startKey, proxy)
    listeners[ent] = true
   end
  end
  polling[ent] = not listeners[ent] or nil
  watch(ent, started)
 end
 local queued = {}
 local function observeNextFrame(ent)
  if queued[ent] then return end
  queued[ent] = true
  timer.Simple(0, function()
   queued[ent] = nil
   observe(ent)
  end)
 end
 local function observeExisting()
  for _, ent in ipairs(ents.GetAll()) do observe(ent) end
 end
 net.Receive("PP.LVS.WreckFade", function() observe(net.ReadEntity(), net.ReadFloat()) end)
 timer.Create("PP.LVS.WreckFadeDiscover", 0.5, 0, function()
  for ent in pairs(active) do watch(ent) end
  for ent in pairs(polling) do
   if not active[ent] then watch(ent) end
  end
 end)
 hook.Add("EntityNetworkedVarChanged", "PP.LVS.Wrecks", function(ent, key)
  if key == startKey then observeNextFrame(ent) end
 end)
 hook.Add("NetworkEntityCreated", "PP.LVS.Wrecks", observeNextFrame)
 hook.Add("NotifyShouldTransmit", "PP.LVS.Wrecks", function(ent, transmitting)
  if transmitting then observeNextFrame(ent) end
 end)
 timer.Simple(0, observeExisting)
 hook.Add("EntityRemoved", "PP.LVS.Wrecks", function(ent)
  active[ent] = nil
  polling[ent] = nil
  listeners[ent] = nil
 end)
 hook.Add("OnReloaded","PP.LVS.Wrecks",function()
  for ent,row in pairs(active) do if IsValid(ent) and ent.RenderOverride==row.wrapper then ent.RenderOverride=row.original end end
  active={} R.WreckVisuals=active syncLegacy()
  observeExisting()
 end)
end

syncLegacy()
return true

