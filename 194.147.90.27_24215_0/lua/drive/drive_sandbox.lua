-- oink.industries
-- lua source: lua/drive/drive_sandbox.lua

AddCSLuaFile()







DEFINE_BASECLASS("drive_base")


drive.Register("drive_sandbox",
{



Init=function(self)

self.CameraDist=4
 self.CameraDistVel=0.1

 end,




CalcView=function(self,view)




local idealdist=math.max(10,self.Entity:BoundingRadius())*self.CameraDist

 self:CalcView_ThirdPerson(view,idealdist,2,{self.Entity})

view.angles.roll=0

 end,

SetupControls=function(self,cmd)




if cmd:KeyDown(IN_RELOAD)then

 self.CameraForceViewAngles=self.CameraForceViewAngles||cmd:GetViewAngles()

cmd:SetViewAngles(self.CameraForceViewAngles)

else

 self.CameraForceViewAngles=nil

 end




 self.CameraDistVel=self.CameraDistVel+cmd:GetMouseWheel()*-0.5

 self.CameraDist=self.CameraDist+self.CameraDistVel*FrameTime()
self.CameraDist=math.Clamp(self.CameraDist,2,20)
self.CameraDistVel=math.Approach(self.CameraDistVel,0,self.CameraDistVel*FrameTime()*2)

end,




StartMove=function(self,mv,cmd)




self.Player:SetObserverMode(OBS_MODE_CHASE)




if mv:KeyReleased(IN_USE)then
 self:Stop()
end




 mv:SetOrigin(self.Entity:GetNetworkOrigin())
mv:SetVelocity(self.Entity:GetAbsVelocity())
mv:SetMoveAngles(mv:GetAngles())

local entity_angle=mv:GetAngles()
entity_angle.roll=self.Entity:GetAngles().roll




 if mv:KeyDown(IN_ATTACK2)||mv:KeyReleased(IN_ATTACK2)then
 entity_angle=self.Entity:GetAngles()
end




 if mv:KeyDown(IN_RELOAD)then

 entity_angle.roll=entity_angle.roll+cmd:GetMouseX()*0.01

 end




 if mv:KeyReleased(IN_ATTACK2)then
 self.Player:SetEyeAngles(self.Entity:GetAngles())
end

 mv:SetAngles(entity_angle)

end,






Move=function(self,mv)




local speed=0.0005*FrameTime()
if mv:KeyDown(IN_SPEED)then speed=0.005*FrameTime()end
 if mv:KeyDown(IN_DUCK)then speed=0.00005*FrameTime()end


 if mv:KeyDown(IN_JUMP)then mv:SetUpSpeed(10000)end




 local ang=mv:GetMoveAngles()
local pos=mv:GetOrigin()
local vel=mv:GetVelocity()


ang.roll=0








 vel=vel+ang:Forward()*mv:GetForwardSpeed()*speed
 vel=vel+ang:Right()*mv:GetSideSpeed()*speed
 vel=vel+ang:Up()*mv:GetUpSpeed()*speed






 if math.abs(mv:GetForwardSpeed())+math.abs(mv:GetSideSpeed())+math.abs(mv:GetUpSpeed())<0.1 then
 vel=vel*0.90
 else
 vel=vel*0.99
 end




 pos=pos+vel





 mv:SetVelocity(vel)
mv:SetOrigin(pos)

end,





FinishMove=function(self,mv)




self.Entity:SetNetworkOrigin(mv:GetOrigin())
self.Entity:SetAbsVelocity(mv:GetVelocity())
self.Entity:SetAngles(mv:GetAngles())













end

},"drive_base")
