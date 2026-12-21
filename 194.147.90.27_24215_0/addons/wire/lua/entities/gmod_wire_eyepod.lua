-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_eyepod.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Eye Pod"
ENT.Purpose="To control the player's view in a pod and output their mouse movements"
ENT.WireDebugName="Eye Pod"

do
 local enabled=false
 local rotate90=false
 local freezePitch=true
 local freezeYaw=true

 local previousEnabled=false

 usermessage.Hook("UpdateEyePodState",function(um)
if!um then return end

 local eyeAng=um:ReadAngle()
enabled=um:ReadBool()
rotate90=um:ReadBool()
freezePitch=um:ReadBool()&&eyeAng.p
 freezeYaw=um:ReadBool()&&eyeAng.y
 end)

hook.Add("CreateMove","WireEyePodEyeControl",function(ucmd)
if enabled then
 local currentAng=ucmd:GetViewAngles()

if freezePitch then
 currentAng.p=freezePitch
 end

 if freezeYaw then
 currentAng.y=freezeYaw
 end

 currentAng.r=0

 ucmd:SetViewAngles(currentAng)
previousEnabled=true
 elseif previousEnabled then
 if rotate90 then
 ucmd:SetViewAngles(Angle(0,90,0))
else
 ucmd:SetViewAngles(Angle(0,0,0))
end
 previousEnabled=false
 end
 end)

return
end
