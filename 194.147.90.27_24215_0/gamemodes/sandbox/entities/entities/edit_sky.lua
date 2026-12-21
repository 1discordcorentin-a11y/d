-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/edit_sky.lua

AddCSLuaFile()
DEFINE_BASECLASS("base_edit")

ENT.Spawnable=true
ENT.AdminOnly=true

ENT.PrintName="#edit_sky"
ENT.Category="#spawnmenu.category.editors"
ENT.Information="Right click on this entity via the context menu (hold C by default) and select 'Edit Properties' to edit the sky."

function ENT:Initialize()

BaseClass.Initialize(self)
self:SetMaterial("gmod/edit_sky")




do

 g_SkyPaint=self

 end

end

function ENT:Think()





























end




function ENT:SetupDataTables()

local SetupDataTables=scripted_ents.GetMember("env_skypaint","SetupDataTables")
SetupDataTables(self)

end




function ENT:UpdateTransmitState()

return TRANSMIT_ALWAYS

end



hook.Add("PlayerSpawnedSENT","CopyOverEditSkySettings",function(ply,ent)

if ent:GetClass()!="edit_sky"then return end

 local skyPaint=ents.FindByClass("env_skypaint")[ 1]
if!IsValid(skyPaint)then return end

 ent:SetTopColor(skyPaint:GetTopColor())
ent:SetBottomColor(skyPaint:GetBottomColor())
ent:SetFadeBias(skyPaint:GetFadeBias())
ent:SetHDRScale(skyPaint:GetHDRScale())

ent:SetStarLayers(skyPaint:GetStarLayers())
ent:SetDrawStars(skyPaint:GetDrawStars())
ent:SetStarTexture(skyPaint:GetStarTexture())
ent:SetStarSpeed(skyPaint:GetStarSpeed())
ent:SetStarFade(skyPaint:GetStarFade())
ent:SetStarScale(skyPaint:GetStarScale())

ent:SetDuskIntensity(skyPaint:GetDuskIntensity())
ent:SetDuskScale(skyPaint:GetDuskScale())
ent:SetDuskColor(skyPaint:GetDuskColor())

ent:SetSunSize(skyPaint:GetSunSize())
ent:SetSunColor(skyPaint:GetSunColor())

end)
