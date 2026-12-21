-- oink.industries
-- lua source: lua/entities/glide_standalone_turret.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Turret"
ENT.Category="Glide"

ENT.Spawnable=false
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true

function ENT:SetupDataTables()
self:NetworkVar("Bool","IsFiring")
self:NetworkVar("String","ShootLoopSound")
self:NetworkVar("String","ShootStopSound")
end

local CurTime=CurTime

function ENT:Think()
local t=CurTime()






do
 self:SetNextClientThink(t)
self:UpdateSounds()
end

 return true
end

 do
 function ENT:OnRemove()
if self.shootSound then
 self.shootSound:Stop()
self.shootSound=nil
 end
 end

 function ENT:UpdateSounds()
local loopPath=self:GetShootLoopSound()

if self:GetIsFiring()&&loopPath~=""then
 if!self.shootSound then
 self.shootSound=CreateSound(self,loopPath)
self.shootSound:SetSoundLevel(80)
self.shootSound:PlayEx(1.0,100)
end

 elseif self.shootSound then
 self.shootSound:Stop()
self.shootSound=nil

 local stopPath=self:GetShootStopSound()

if stopPath~=""then
 self:EmitSound(stopPath,80,100,1.0)
end
 end
 end
end

 do return end
