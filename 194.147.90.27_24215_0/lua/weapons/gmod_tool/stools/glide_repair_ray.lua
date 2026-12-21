-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_repair_ray.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_repair_ray.name"

TOOL.Information={
{name="left"},
{name="right"}
}

TOOL.ClientConVar={
distance=50,
}

local function IsGlideRepairRay(ent)
return IsValid(ent)&&ent:GetClass()=="glide_repair_ray"
end











function TOOL:LeftClick(trace)
local ent=trace.Entity

 if IsGlideRepairRay(ent)then




 return true
 end

 local ply=self:GetOwner()

if!ply:CheckLimit("glide_repair_rays")then
 return false
 end





















 return true
end

function TOOL:RightClick(trace)
local ent=trace.Entity
 if!IsGlideRepairRay(ent)then return false end





 return true
end

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_repair_ray.desc")

panel:AddControl("slider",{
Label="#tool.lamp.distance",
command="glide_repair_ray_distance",
type="float",
min=10,
max=200
})
end
