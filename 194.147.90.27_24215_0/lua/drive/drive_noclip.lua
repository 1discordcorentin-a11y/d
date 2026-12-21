-- oink.industries
-- lua source: lua/drive/drive_noclip.lua

AddCSLuaFile()





DEFINE_BASECLASS("drive_base")


drive.Register("drive_noclip",
{




StartMove=function(self,mv,cmd)




if mv:KeyReleased(IN_USE)then
 self:Stop()
end




 mv:SetOrigin(self.Entity:GetNetworkOrigin())
mv:SetVelocity(self.Entity:GetAbsVelocity())

end,






Move=function(self,mv)




local speed=1
 if mv:KeyDown(IN_SPEED)then speed=3 end
 if mv:KeyDown(IN_DUCK)then speed=0.1 end


 if mv:KeyDown(IN_JUMP)then mv:SetUpSpeed(10000)end











 local ang=mv:GetMoveAngles()
local pos=mv:GetOrigin()
local vel=mv:GetVelocity()




local accel=speed*FrameTime()*0.3
 vel=vel+ang:Forward()*mv:GetForwardSpeed()*accel
 vel=vel+ang:Right()*mv:GetSideSpeed()*accel
 vel=vel+ang:Up()*mv:GetUpSpeed()*accel

 local maxSpeed=400*speed
 if vel:Length()>maxSpeed then
 vel=vel:GetNormalized()*maxSpeed
 end




 if math.abs(mv:GetForwardSpeed())+math.abs(mv:GetSideSpeed())+math.abs(mv:GetUpSpeed())<0.1 then
 vel=vel*0.86
 end




 pos=pos+vel*FrameTime()





mv:SetVelocity(vel)
mv:SetOrigin(pos)

end,





FinishMove=function(self,mv)




self.Entity:SetNetworkOrigin(mv:GetOrigin())
self.Entity:SetAbsVelocity(mv:GetVelocity())
self.Entity:SetAngles(mv:GetMoveAngles())













end

},"drive_base")
