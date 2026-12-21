-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/entities/farm_weedpot/cl_init.lua
include("shared.lua")

local plants={"models/props/de_inferno/potted_plant2_p1.mdl","models/props/de_inferno/potted_plant1_p1.mdl","models/props/de_inferno/potted_plant3_p1.mdl"}
local color_red=Color(255,0,0)
local color_green=Color(0,255,0)
local vector_offset=Vector(-1,0,0)

function ENT:Draw(flags)
self:DrawModel(flags)

if self:GetPlantType()~=0 then
 local plant=self.Plant

 local model=plants[self:GetPlantType()]
if!model then return end

 if!plant then
 plant=ClientsideModel(model)

function plant:RenderOverride(flags)
if self.Rotten then
 render.SetColorModulation(0.5,0.2,0)
self:DrawModel(flags)
render.SetColorModulation(1,1,1)
else
 self:DrawModel(flags)
end
 end

 self.Plant=plant
 end

 plant:SetParent(self)
plant:SetModel(model)
plant:SetModelScale(math.min((CurTime()- self:GetGrowStartTime())/(self:GetGrowTime()- self:GetGrowStartTime()),1))
plant:SetLocalPos(vector_offset)
plant:SetLocalAngles(angle_zero)
plant.Rotten=CurTime()>self:GetRotTime()
else
 self:OnRemove()
end
end

function ENT:Think()
if LocalPlayer():GetEyeTrace().Entity==self then
 halo.Add({self},self:GetPlantType()~=0&&CurTime()>self:GetGrowTime()&&CurTime()<self:GetRotTime()&&color_green||color_red)
end
end

function ENT:OnRemove()
if IsValid(self.Plant)then
 self.Plant:Remove()
self.Plant=nil
 end
end
