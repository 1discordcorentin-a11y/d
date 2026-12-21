-- oink.industries
-- lua source: lua/entities/base_glide/sh_vehicle_compat.lua










local IS_CLIENT=CLIENT

function ENT:GetThirdPersonMode()
return IS_CLIENT&&!Glide.Camera.isInFirstPerson||self.hasServerThirdPerson
end

function ENT:GetCameraDistance()
return IS_CLIENT&&math.abs(self.CameraOffset[1])||0
end

function ENT:SetCameraDistance(distance)
if IS_CLIENT then
 self.CameraOffset[1]=-math.abs(distance)
end
end

function ENT:SetThirdPersonMode(enable)
if IS_CLIENT then
 Glide.Camera:SetFirstPerson(!enable)
else
 local players=self:GetAllPlayers()
if#players==0 then return end

 Glide.StartCommand(Glide.CMD_FORCE_THIRDPERSON,false)
net.WriteBool(enable)
net.Send(players)

self.hasServerThirdPerson=enable
 end
end

function ENT:GetPassenger(passenger)
return IS_CLIENT&&self:GetDriver()||self:GetSeatDriver(passenger)
end

function ENT:GetVehicleViewPosition(_role)
return Vector(),Angle(),0
end

function ENT:GetVehicleClass()
return self:GetClass()
end

 do
 function ENT:GetAmmo()
return 0,0,0
 end
end
