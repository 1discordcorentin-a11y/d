-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_ammo_base.lua
ENT.Base="base_anim"
ENT.PhysicsSounds=true


































































































do
 function ENT:Draw()
self:DrawModel()

if self.Text then
 local pos=self:GetPos()
local pos_offset=self.PosOffset
 pos:Add(self:GetUp()*pos_offset.x)
pos:Add(self:GetRight()*pos_offset.y)
pos:Add(self:GetForward()*pos_offset.z)

local angles=self:GetAngles()
local ang_offset=self.AngOffset
 angles:RotateAroundAxis(angles:Right(),ang_offset.x)
angles:RotateAroundAxis(angles:Up(),ang_offset.y)
angles:RotateAroundAxis(angles:Forward(),ang_offset.z)

cam.Start3D2D(pos,angles,0.07)
draw.SimpleText(self.Text,self.TextFont,31,-22,Color(230,45,45),1,1)
cam.End3D2D()
end
 end
end
