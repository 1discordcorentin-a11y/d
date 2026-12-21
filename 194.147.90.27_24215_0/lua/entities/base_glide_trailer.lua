-- oink.industries
-- lua source: lua/entities/base_glide_trailer.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide"

ENT.PrintName="Glide Trailer"
ENT.Author="StyledStrike"
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true

DEFINE_BASECLASS("base_glide")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Bool","IsAttached")
self:NetworkVar("Bool","IsVehicleReversing")

self:SetIsAttached(false)
self:SetIsVehicleReversing(false)
end


function ENT:IsReversing()
return self:GetIsVehicleReversing()
end

 do
 ENT.TurnSignalVolume=0
end

 do return end
