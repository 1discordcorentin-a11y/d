-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/edit_sun.lua

AddCSLuaFile()
DEFINE_BASECLASS("base_edit")

ENT.Spawnable=true
ENT.AdminOnly=true

ENT.PrintName="#edit_sun"
ENT.Category="#spawnmenu.category.editors"
ENT.Information="Right click on this entity via the context menu (hold C by default) and select 'Edit Properties' to edit the sun. Rotate the entity to move the sun."

function ENT:Initialize()

BaseClass.Initialize(self)
self:EnableForwardArrow()

self:SetMaterial("gmod/edit_sun")


















end

function ENT:SetupDataTables()

self:NetworkVar("Float",0,"SunSize",{KeyName="sunsize",Edit={type="Float",min=0,max=100,order=1}})
self:NetworkVar("Float",1,"OverlaySize",{KeyName="overlaysize",Edit={type="Float",min=0,max=200,order=2}})
self:NetworkVar("Vector",0,"SunColor",{KeyName="suncolor",Edit={type="VectorColor",order=3}})
self:NetworkVar("Vector",1,"OverlayColor",{KeyName="overlaycolor",Edit={type="VectorColor",order=4}})

















end




function ENT:OnAngleChange(newang)

if IsValid(self.EnvSun)then
 self.EnvSun:SetKeyValue("sun_dir",tostring(newang:Forward()))
end

end




function ENT:PostEntityPaste(ply,ent)

self:OnAngleChange(ent:GetAngles())
self:OnVariableChanged()

end




function ENT:OnVariableChanged(name,old,new)

if!IsValid(self.EnvSun)then return end

 self.EnvSun:SetKeyValue("size",self:GetSunSize())
self.EnvSun:SetKeyValue("overlaysize",self:GetOverlaySize())

local overlay=self:GetOverlayColor()
self.EnvSun:SetKeyValue("overlaycolor",Format("%i %i %i",overlay.x*255,overlay.y*255,overlay.z*255))

local sun=self:GetSunColor()
self.EnvSun:SetKeyValue("suncolor",Format("%i %i %i",sun.x*255,sun.y*255,sun.z*255))

end




function ENT:UpdateTransmitState()

return TRANSMIT_ALWAYS

end



hook.Add("PlayerSpawnedSENT","CopyOverEditSunSettings",function(ply,ent)

if ent:GetClass()!="edit_sun"then return end

 local envSun=ents.FindByClass("env_sun")[ 1]
if!IsValid(envSun)then return end



 local sunSize=envSun:GetInternalVariable("size")
local overlaySize=envSun:GetInternalVariable("overlaysize")
local sunColor=Vector(envSun:GetInternalVariable("rendercolor"))/ 255
 local overlayColor=Vector(envSun:GetInternalVariable("overlaycolor"))/ 255

 ent:SetSunSize(sunSize)
ent:SetSunColor(sunColor)
ent:SetOverlaySize(overlaySize)
ent:SetOverlayColor(overlayColor)

end)
