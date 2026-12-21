-- oink.industries
-- lua source: lua/entities/base_glide_aircraft/shared.lua
ENT.Type="anim"
ENT.Base="base_glide"

ENT.PrintName="Glide Aircraft"
ENT.Author="StyledStrike"
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true
ENT.VJ_ID_Aircraft=true

DEFINE_BASECLASS("base_glide")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Float","Power")
self:SetPower(0)
end


function ENT:GetPlayerSitSequence(_seatIndex)
return "sit"
end

 do
 ENT.MaxFeaturesDistance=10000


 ENT.ExhaustPositions={}









ENT.StrobeLights={}

ENT.StrobeLightRadius=80
 ENT.StrobeLightSpriteSize=30

 ENT.StrobeLightColors={
Color(255,255,255),
Color(255,0,0),
Color(0,255,0)
}








ENT.RotorBeatInterval=nil


 function ENT:GetCameraType(_seatIndex)
return 2
 end
end
