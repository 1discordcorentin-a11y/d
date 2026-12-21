-- oink.industries
-- lua source: lua/entities/ent_nyan_bomb.lua
AddCSLuaFile()

ENT.Base="base_anim"

local nyan_cat=Material("nyan/cat.png")
local nyan_cat_rev=Material("nyan/cat_reversed.png")

function ENT:Draw()
local vel=self:GetVelocity()
if vel:Length()<0.5 then vel=self:GetAngles():Forward()end

 vel:Normalize()

local pos=self:GetPos()
local vz=vel:Angle().p
 vel:Rotate(Angle(0,90,0))
vel.z=0

 render.SetMaterial(nyan_cat)
render.DrawQuadEasy(pos,vel,64,64,color_white,-90+vz)

render.SetMaterial(nyan_cat_rev)
render.DrawQuadEasy(pos,-vel,64,64,color_white,-90 - vz)
end
