-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_make_amphibious.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_make_amphibious.name"

TOOL.Information={
{name="left"},
{name="reload"}
}

TOOL.ClientConVar={
max_speed=1000,
buoyancy_offset_z=-10,
max_buoyancy_depth=15,

water_linear_drag_x=0.2,
water_linear_drag_y=1.5,
water_linear_drag_z=0.02,

water_roll_drag=5,
water_pitch_drag=20,
water_yaw_drag=15,

engine_force=500,
engine_lift_force=200,
turbulance_force=80,
turn_force=1200,
roll_force=150
}

local function IsGlideCar(ent)
return IsValid(ent)&&ent.IsGlideVehicle&&ent.VehicleType==Glide.VEHICLE_TYPE.CAR
end

local function GetGlideCar(trace)
local ent=trace.Entity

 if IsGlideCar(ent)then
 return ent
 end

 return false
end





































































 do
 Glide.RegisterSyncedModifierReceiver(
"glide_make_amphibious",
function(ent,_data)
ent.IsAmphibious=true
 end,
function(ent)
ent.IsAmphibious=false
 end
)
end

function TOOL:LeftClick(trace)
local vehicle=GetGlideCar(trace)
if!vehicle then return false end


























 return true
end

function TOOL:RightClick(_trace)
return false
end

function TOOL:Reload(trace)
local vehicle=GetGlideCar(trace)
if!vehicle then return false end








 return true
end

local conVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_make_amphibious.desc")
panel:ToolPresets("glide_make_amphibious",conVarsDefault)

local AddSlider=function(field,min,max)
panel:AddControl("slider",{
Label=field,
command="glide_make_amphibious_".. field,
type="float",
min=min,
max=max
})
end

 AddSlider("max_speed",200,2000)
AddSlider("buoyancy_offset_z",-30,30)
AddSlider("max_buoyancy_depth",5,30)

AddSlider("water_linear_drag_x",0.01,2.0)
AddSlider("water_linear_drag_y",0.01,2.0)
AddSlider("water_linear_drag_z",0.01,2.0)

AddSlider("water_pitch_drag",0.1,30)
AddSlider("water_yaw_drag",0.1,30)
AddSlider("water_roll_drag",0.1,30)

AddSlider("engine_force",100,5000)
AddSlider("engine_lift_force",10,500)
AddSlider("turbulance_force",10,200)
AddSlider("turn_force",100,4000)
AddSlider("roll_force",10,1000)
end
