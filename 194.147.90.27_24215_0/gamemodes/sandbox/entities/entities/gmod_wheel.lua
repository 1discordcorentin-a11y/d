-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/gmod_wheel.lua

AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.PrintName="Wheel"


function ENT:SetupDataTables()

self:NetworkVar("Bool",0,"Toggle")
self:NetworkVar("Float",0,"Direction")

end

function ENT:Initialize()














end


function ENT:SetBaseTorque(base)

self.BaseTorque=base
 if self.BaseTorque==0 then self.BaseTorque=1 end
 self:UpdateOverlayText()

end


function ENT:UpdateOverlayText()

self:SetOverlayText("Torque: ".. math.floor(self.BaseTorque))

end


function ENT:SetAxis(vec)

self.Axis=self:GetPos()+vec*512
 self.Axis=self:NearestPoint(self.Axis)
self.Axis=self:WorldToLocal(self.Axis)

end

function ENT:OnTakeDamage(dmginfo)

self:TakePhysicsDamage(dmginfo)

end


function ENT:SetMotor(Motor)

self.Motor=Motor

end


function ENT:GetMotor()


if!IsValid(self.Motor)then

 self.Motor=constraint.FindConstraintEntity(self,"Motor")

end

 return self.Motor

end


function ENT:Forward(onoff,mul)





if!IsValid(self)then return false end

 local Motor=self:GetMotor()
if!IsValid(Motor)then return false end

 local toggle=self:GetToggle()





if toggle&&!onoff then return true end

 mul=mul||1
 local Speed=Motor.direction*mul*self.TorqueScale

 if!onoff then Speed=0 end

 if toggle&&onoff then

 self.ToggleState=!self.ToggleState

 if!self.ToggleState then
 Speed=0
 end

 end

 Motor:Fire("Scale",Speed)
Motor.forcescale=Speed
 Motor:Fire("Activate")

return true

end


function ENT:Reverse(onoff)
return self:Forward(onoff,-1)
end























function ENT:SetTorque(torque)

if self.BaseTorque==0 then self.BaseTorque=1 end

 self.TorqueScale=torque/ self.BaseTorque

 local Motor=self:GetMotor()
if!IsValid(Motor)then return end
 Motor:Fire("Scale",Motor.direction*Motor.forcescale*self.TorqueScale)

self:SetOverlayText("Torque: ".. math.floor(torque))

end


function ENT:DoDirectionEffect()

local Motor=self:GetMotor()

if!IsValid(Motor)then return end

 local effectdata=EffectData()
effectdata:SetOrigin(self.Axis*100)
effectdata:SetEntity(self)
effectdata:SetScale(Motor.direction)
util.Effect("wheel_indicator",effectdata,true,true)

end


function ENT:Use(activator,caller,type,value)

local Motor=self:GetMotor()
local Owner=self:GetPlayer()

if IsValid(Motor)&&(Owner==nil||Owner==activator)then

 if Motor.direction==1 then
 Motor.direction=-1
 else
 Motor.direction=1
 end

 Motor:Fire("Scale",Motor.direction*Motor.forcescale*self.TorqueScale)
self:SetDirection(Motor.direction)

self:DoDirectionEffect()

end

end
