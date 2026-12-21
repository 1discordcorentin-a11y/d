-- oink.industries
-- lua source: lua/entities/personal_spawnpad.lua
AddCSLuaFile()

ENT.Base="base_anim"
ENT.DisableDuplicator=true
ENT.PhysgunDisabled=true

































do
 local beam=Material("models/props_combine/portalball001_sheet")

function ENT:Draw()
self:DrawModel()

local pos=self:GetPos()
local endpos=self:GetUp()
endpos:Mul(30)
endpos:Add(pos)

render.SetMaterial(beam)
render.DrawBeam(pos,endpos,9,0,0.9,color_white)
end
end

function ENT:CanTool(ply,trace,toolname,tool,button)
if toolname=="remover"then
 return true
 else
 return false
 end
end

function ENT:CanProperty(ply,property)
if property=="remover"then
 return true
 else
 return false
 end
end
