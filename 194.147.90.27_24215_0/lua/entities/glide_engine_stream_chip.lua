-- oink.industries
-- lua source: lua/entities/glide_engine_stream_chip.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="#glide.engine_stream_chip"
ENT.Category="Glide"
ENT.IconOverride="styledstrike/icons/speaker.png"

ENT.Spawnable=true
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true

function ENT:SetupDataTables()
self:NetworkVar("Bool","IsActive")
self:NetworkVar("Bool","IsRedlining")
self:NetworkVar("Float","Throttle")
self:NetworkVar("Float","RPMFraction")
end

 do
 function ENT:Initialize()

self.rangedFeature=Glide.CreateRangedFeature(self,5000)
self.rangedFeature:SetDeactivateCallback("DeactivateSounds")
self.rangedFeature:SetUpdateCallback("UpdateSounds")

self.streamJSONOverride=nil
 self.doWobble=false
 end

 function ENT:OnRemove(fullUpdate)
if fullUpdate then return end

 if self.rangedFeature then
 self.rangedFeature:Destroy()
self.rangedFeature=nil
 end
 end

 function ENT:Think()
self:SetNextClientThink(CurTime())

if self.rangedFeature then
 self.rangedFeature:Think()
end

 return true
 end

 function ENT:DeactivateSounds()
if self.stream then
 self.stream:Destroy()
self.stream=nil
 end
 end

 local Pow=math.pow

 function ENT:UpdateSounds()
local stream=self.stream

 if!self:GetIsActive()then
 if stream then
 self:DeactivateSounds()
end

 return
 end

 if!stream then
 self.stream=Glide.CreateEngineStream(self)

if self.streamJSONOverride then
 self.stream:LoadJSON(self.streamJSONOverride)
else
 self:OnCreateEngineStream(self.stream)
end

 self.stream:Play()
self.stream.firstPerson=false

 return
 end

 local throttle=self:GetThrottle()
local inputs=stream.inputs

 if throttle>inputs.throttle&&self.doWobble then
 stream.wobbleTime=1
 end

 inputs.throttle=Pow(throttle,0.6)
inputs.rpmFraction=self:GetRPMFraction()
stream.isRedlining=self:GetIsRedlining()&&inputs.throttle>0.95
 end

 function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("wolfsbane")
end
end

 do return end
