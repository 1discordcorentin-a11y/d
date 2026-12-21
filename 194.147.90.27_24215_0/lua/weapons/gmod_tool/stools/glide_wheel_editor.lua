-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_wheel_editor.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_wheel_editor.name"

TOOL.Information={
{name="left"},
{name="left_use",icon2="gui/e.png"},
{name="right"},
}

TOOL.ClientConVar={
radius=15,
model="models/props_vehicles/apc_tire001.mdl",

scale_x=1,
scale_y=1,
scale_z=1,

offset_x=0,
offset_y=0,
offset_z=0
}

local IsValid=IsValid

local function IsGlideVehicle(ent)
return IsValid(ent)&&ent.IsGlideVehicle
end

local function GetGlideVehicle(trace)
local ent=trace.Entity

 if IsGlideVehicle(ent)then
 return ent
 end

 return false
end

local function GetAimingAtWheel(vehicle,pos)
local wheels=vehicle.wheels
 if#wheels<1 then return end

 local closestDist=99999
 local dist,closestWheel

 for _,w in Glide.EntityPairs(wheels)do
 dist=pos:DistToSqr(w:GetPos())

if dist<closestDist then
 closestDist=dist
 closestWheel=w
 end
 end

 return closestWheel
end

local ApplyVehicleWheelParameters































































































function TOOL:LeftClick(trace)
local vehicle=GetGlideVehicle(trace)
if!vehicle then return false end

 local wheel=GetAimingAtWheel(vehicle,trace.HitPos)
if!IsValid(wheel)then return false end















































 return true
end

function TOOL:RightClick(trace)
local vehicle=GetGlideVehicle(trace)
if!vehicle then return false end

 local wheel=GetAimingAtWheel(vehicle,trace.HitPos)
if!IsValid(wheel)then return false end








 return true
end

function TOOL:Reload()
return false
end



local matWireframe=Material("models/wireframe")

function TOOL:DrawHUD()
local trace=self:GetOwner():GetEyeTrace()
local vehicle=GetGlideVehicle(trace)
if!vehicle then return end

 local wheel=GetAimingAtWheel(vehicle,trace.HitPos)
if!IsValid(wheel)then return end

 local pulse=0.6+math.sin(RealTime()*8)*0.4

 cam.Start3D()
render.SetColorMaterialIgnoreZ()
render.SetColorModulation(0,pulse*0.4,pulse)
render.SuppressEngineLighting(true)
render.ModelMaterialOverride(matWireframe)

wheel:SetupBones()
wheel:DrawModel()

render.ModelMaterialOverride(nil)
render.SuppressEngineLighting(false)
render.SetColorModulation(1,1,1)
cam.End3D()
end

function TOOL.BuildCPanel(panel)
local models={}

for path,_ in pairs(list.Get("GlideWheelModels"))do
 models[path]={convar=path}
end

 panel:AddControl("slider",{
Label="#tool.glide_wheel_editor.radius",
command="glide_wheel_editor_radius",
min=10,
max=50
})

panel:Help("#tool.glide_wheel_editor.scale")
panel:NumSlider("X","glide_wheel_editor_scale_x",0.1,5,2)
panel:NumSlider("Y","glide_wheel_editor_scale_y",0.1,5,2)
panel:NumSlider("Z","glide_wheel_editor_scale_z",0.1,5,2)

panel:Help("#tool.glide_wheel_editor.offset")
panel:NumSlider("X","glide_wheel_editor_offset_x",-10,10,1)
panel:NumSlider("Y","glide_wheel_editor_offset_y",-10,10,1)
panel:NumSlider("Z","glide_wheel_editor_offset_z",-10,10,1)

panel:PropSelect("#tool.glide_wheel_editor.model","glide_wheel_editor_model",models,5)
end
