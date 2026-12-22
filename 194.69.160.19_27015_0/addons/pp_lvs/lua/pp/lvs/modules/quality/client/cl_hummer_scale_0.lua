-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/quality/client/cl_hummer_scale.lua
local originals=setmetatable({}, {__mode="k"})
local changed=setmetatable({}, {__mode="k"})
local wrapped=setmetatable({}, {__mode="k"})
local turretViews = setmetatable({}, {__mode = "k"})
local M1151_GUNNER_POD = 3
local OPPOSITE_VIEW_DOT = -0.95
local TURRET_CAMERA_HEIGHT = 34
local TURRET_CAMERA_BACK = 16

local function isHummerVariant(class)
	return class:StartWith("lvs_wheeldrive_hummer_")
end

local function isTurretSeat(base, pod, class)
	if class == "sw_m1151" then
		return isfunction(pod.lvsGetVehicle) and pod:lvsGetVehicle() == base
			and isfunction(pod.lvsGetPodIndex) and pod:lvsGetPodIndex() == M1151_GUNNER_POD
	end

	return isHummerVariant(class) and isfunction(base.GetGunnerSeat) and base:GetGunnerSeat() == pod
end

local function patchTurretView(weapon)
	if not istable(weapon) or not isfunction(weapon.CalcView) or turretViews[weapon.CalcView] then return end
	local original = weapon.CalcView
	local wrapper = function(handler, ply, pos, angles, fov, pod, ...)
		local view = original(handler, ply, pos, angles, fov, pod, ...)
		if not istable(view) or not IsValid(pod) or pod:GetThirdPersonMode()
			or not IsValid(ply) or (ply.lvsKeyDown and ply:lvsKeyDown("ZOOM")) then return view end
		local base = IsValid(handler) and isfunction(handler.GetVehicle) and handler:GetVehicle()
		if not IsValid(base) then return view end
		local class = base:GetClass()
		if not isTurretSeat(base, pod, class) then return view end
		local m1151 = class == "sw_m1151"
		local viewAngles = view.angles
		if m1151 and not isangle(viewAngles) then viewAngles = angles end
		if not isangle(viewAngles) then return view end
		local aim = isfunction(handler.GetAimVector) and handler:GetAimVector()
		if not isvector(aim) or aim:LengthSqr() <= 0 then return view end

		if m1151 then
			if viewAngles:Forward():Dot(aim:GetNormalized()) < OPPOSITE_VIEW_DOT then
				view.angles = aim:Angle()
			end
			return view
		end

		view.angles = aim:Angle()
		local id = base:LookupAttachment("yaw")
		local mount = id and id > 0 and base:GetAttachment(id)
		if mount and mount.Pos then
			view.origin = mount.Pos + base:GetUp() * TURRET_CAMERA_HEIGHT - view.angles:Forward() * TURRET_CAMERA_BACK
		end
		return view
	end
	turretViews[wrapper] = true
	weapon.CalcView = wrapper
end
local function patch(def)
 if not istable(def) or not isfunction(def.DrawDriverTurret) then return end
 if originals[def] and def.DrawDriverTurret==originals[def].wrapper then return end
 local original=def.DrawDriverTurret
 if wrapped[original] then return end
 local wrapper=function(self,...)
  local pod=self.GetGunnerSeat and self:GetGunnerSeat()
  local ply=IsValid(pod) and pod:GetDriver()
  if not IsValid(ply) then return original(self,...) end
  local scale=ply:GetNWFloat("PPChar_ModelScale",ply:GetModelScale())
  local sequence,cycle,angles=ply:GetSequence(),ply:GetCycle(),ply:GetRenderAngles() or ply:GetAngles()
  local ok,result=pcall(original,self,...)
  ply:SetModelScale(scale,0) ply:SetSequence(sequence) ply:SetCycle(cycle) ply:SetRenderAngles(angles)
  changed[ply]=true
  if not ok then ErrorNoHalt("[PP Humvee] "..tostring(result).."\n") end
  return ok and result or nil
 end
 wrapped[wrapper]=true
 originals[def]={wrapper=wrapper,original=original} def.DrawDriverTurret=wrapper
end
local function install()
 for class,row in pairs(scripted_ents.GetList()) do
  if class:StartWith("lvs_wheeldrive_hummer_") then patch(row.t) end
 end
 for _,ent in ipairs(ents.FindByClass("lvs_wheeldrive_hummer_*")) do patch(ent:GetTable()) end
end
timer.Create("PPChar.HumveeVisualScale",2,0,install)
hook.Add("InitPostEntity","PPChar.HumveeVisualScale",install)
hook.Add("Think","PPChar.HumveeScaleExit",function()
 local lp=LocalPlayer()
 if IsValid(lp) and lp.lvsGetVehicle and lp.lvsGetWeaponHandler then
		local vehicle, pod = lp:lvsGetVehicle(), lp:GetVehicle()
		if IsValid(vehicle) and IsValid(pod) and isTurretSeat(vehicle, pod, vehicle:GetClass()) then
			local handler = lp:lvsGetWeaponHandler()
			if IsValid(handler) and isfunction(handler.GetActiveWeapon) then patchTurretView(handler:GetActiveWeapon()) end
		end
 end
 for ply in pairs(changed) do
  if not IsValid(ply) then changed[ply]=nil
  elseif not ply:InVehicle() then
   ply:SetModelScale(ply:GetNWFloat("PPChar_ModelScale",1),0)

   ply:SetRenderAngles(Angle(0,ply:EyeAngles().y,0)) ply:InvalidateBoneCache() changed[ply]=nil
  end
 end
end)

return true

