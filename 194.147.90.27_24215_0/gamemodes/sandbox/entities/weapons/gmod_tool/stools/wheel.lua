-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/wheel.lua

TOOL.Category="Construction"
TOOL.Name="#tool.wheel.name"

TOOL.ClientConVar[ "torque"]="3000"
TOOL.ClientConVar[ "friction"]="1"
TOOL.ClientConVar[ "nocollide"]="1"
TOOL.ClientConVar[ "forcelimit"]="0"
TOOL.ClientConVar[ "fwd"]="45"
TOOL.ClientConVar[ "bck"]="42"
TOOL.ClientConVar[ "toggle"]="0"
TOOL.ClientConVar[ "model"]="models/props_vehicles/carparts_wheel01a.mdl"
TOOL.ClientConVar[ "rx"]="90"
TOOL.ClientConVar[ "ry"]="0"
TOOL.ClientConVar[ "rz"]="90"

TOOL.Information={
{name="left"},
{name="right"},
{name="use"}
}

cleanup.Register("wheels")

local function IsValidWheelModel(model)
for mdl,_ in pairs(list.Get("WheelModels"))do
 if mdl:lower()==model:lower()then return true end
 end
 return false
end


function TOOL:LeftClick(trace)

if trace.Entity&&trace.Entity:IsPlayer()then return false end




 do return true end































































end


function TOOL:RightClick(trace)

if trace.Entity&&trace.Entity:GetClass()!="gmod_wheel"then return false end
 do return true end








































end

























































function TOOL:UpdateGhostWheel(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:IsPlayer())then

 ent:SetNoDraw(true)
return

 end

 local Ang=trace.HitNormal:Angle()+self.wheelAngle
 ent:SetAngles(Ang)

local CurPos=ent:GetPos()
local NearestPoint=ent:NearestPoint(CurPos -(trace.HitNormal*512))
local WheelOffset=CurPos - NearestPoint
 ent:SetPos(trace.HitPos+WheelOffset)

ent:SetNoDraw(false)

end


function TOOL:Think()

local mdl=self:GetClientInfo("model")
if!IsValidWheelModel(mdl)then self:ReleaseGhostEntity()return end

 if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=mdl:lower()then
 self.wheelAngle=Angle(math.NormalizeAngle(self:GetClientNumber("rx")),math.NormalizeAngle(self:GetClientNumber("ry")),math.NormalizeAngle(self:GetClientNumber("rz")))
self:MakeGhostEntity(mdl,vector_origin,angle_zero)
end

 self:UpdateGhostWheel(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.wheel.desc")
CPanel:ToolPresets("wheel",ConVarsDefault)

CPanel:KeyBinder("#tool.wheel.forward","wheel_fwd","#tool.wheel.reverse","wheel_bck")

CPanel:NumSlider("#tool.wheel.torque","wheel_torque",10,10000)
CPanel:NumSlider("#tool.wheel.forcelimit","wheel_forcelimit",0,50000)
CPanel:NumSlider("#tool.wheel.friction","wheel_friction",0,100)

CPanel:CheckBox("#tool.wheel.nocollide","wheel_nocollide")
CPanel:CheckBox("#tool.wheel.toggle","wheel_toggle")

CPanel:PropSelect("#tool.wheel.model","wheel_model",list.Get("WheelModels"),0)

end


local zero={wheel_rx=0,wheel_ry=0,wheel_rz=0}
local one={wheel_rx=90,wheel_ry=0,wheel_rz=0}
local two={wheel_rx=90,wheel_ry=0,wheel_rz=90}

list.Set("WheelModels","models/props_junk/sawblade001a.mdl",one)
list.Set("WheelModels","models/props_vehicles/carparts_wheel01a.mdl",two)
list.Set("WheelModels","models/props_vehicles/apc_tire001.mdl",zero)
list.Set("WheelModels","models/props_vehicles/tire001a_tractor.mdl",zero)
list.Set("WheelModels","models/props_vehicles/tire001b_truck.mdl",zero)
list.Set("WheelModels","models/props_vehicles/tire001c_car.mdl",zero)
list.Set("WheelModels","models/props_wasteland/controlroom_filecabinet002a.mdl",one)
list.Set("WheelModels","models/props_borealis/bluebarrel001.mdl",one)
list.Set("WheelModels","models/props_c17/oildrum001.mdl",one)
list.Set("WheelModels","models/props_c17/playground_carousel01.mdl",one)
list.Set("WheelModels","models/props_c17/chair_office01a.mdl",one)
list.Set("WheelModels","models/props_c17/TrapPropeller_Blade.mdl",one)
list.Set("WheelModels","models/props_wasteland/wheel01.mdl",two)
list.Set("WheelModels","models/props_trainstation/trainstation_clock001.mdl",zero)
list.Set("WheelModels","models/props_junk/metal_paintcan001a.mdl",one)
list.Set("WheelModels","models/props_c17/pulleywheels_large01.mdl",zero)

list.Set("WheelModels","models/props_phx/oildrum001_explosive.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/breakable_tire.mdl",one)
list.Set("WheelModels","models/props_phx/gibs/tire1_gib.mdl",one)
list.Set("WheelModels","models/props_phx/normal_tire.mdl",one)
list.Set("WheelModels","models/props_phx/mechanics/medgear.mdl",one)
list.Set("WheelModels","models/props_phx/mechanics/biggear.mdl",one)
list.Set("WheelModels","models/props_phx/gears/bevel9.mdl",one)
list.Set("WheelModels","models/props_phx/gears/bevel90_24.mdl",one)
list.Set("WheelModels","models/props_phx/gears/bevel12.mdl",one)
list.Set("WheelModels","models/props_phx/gears/bevel24.mdl",one)
list.Set("WheelModels","models/props_phx/gears/bevel36.mdl",one)
list.Set("WheelModels","models/props_phx/gears/spur9.mdl",one)
list.Set("WheelModels","models/props_phx/gears/spur12.mdl",one)
list.Set("WheelModels","models/props_phx/gears/spur24.mdl",one)
list.Set("WheelModels","models/props_phx/gears/spur36.mdl",one)
list.Set("WheelModels","models/props_phx/smallwheel.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/747wheel.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/trucktire.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/trucktire2.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/metal_wheel1.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/metal_wheel2.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/wooden_wheel1.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/wooden_wheel2.mdl",one)
list.Set("WheelModels","models/props_phx/construct/metal_plate_curve360.mdl",one)
list.Set("WheelModels","models/props_phx/construct/metal_plate_curve360x2.mdl",one)
list.Set("WheelModels","models/props_phx/construct/wood/wood_curve360x1.mdl",one)
list.Set("WheelModels","models/props_phx/construct/wood/wood_curve360x2.mdl",one)
list.Set("WheelModels","models/props_phx/construct/windows/window_curve360x1.mdl",one)
list.Set("WheelModels","models/props_phx/construct/windows/window_curve360x2.mdl",one)
list.Set("WheelModels","models/props_phx/trains/wheel_medium.mdl",one)
list.Set("WheelModels","models/props_phx/trains/medium_wheel_2.mdl",one)
list.Set("WheelModels","models/props_phx/trains/double_wheels.mdl",one)
list.Set("WheelModels","models/props_phx/trains/double_wheels2.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/drugster_back.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/drugster_front.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/monster_truck.mdl",one)
list.Set("WheelModels","models/props_phx/misc/propeller2x_small.mdl",one)
list.Set("WheelModels","models/props_phx/misc/propeller3x_small.mdl",one)
list.Set("WheelModels","models/props_phx/misc/paddle_small.mdl",one)
list.Set("WheelModels","models/props_phx/misc/paddle_small2.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/magnetic_small.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/magnetic_small_base.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/magnetic_medium.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/magnetic_med_base.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/magnetic_large.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/magnetic_large_base.mdl",one)
list.Set("WheelModels","models/props_phx/wheels/moped_tire.mdl",one)


list.Set("WheelModels","models/hunter/misc/cone1x05.mdl",one)
list.Set("WheelModels","models/hunter/tubes/circle2x2.mdl",one)
list.Set("WheelModels","models/hunter/tubes/circle4x4.mdl",one)


list.Set("WheelModels","models/mechanics/wheels/bmw.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/bmwl.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/rim_1.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/tractor.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/wheel_2.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/wheel_2l.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/wheel_extruded_48.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/wheel_race.mdl",one)
list.Set("WheelModels","models/mechanics/wheels/wheel_smooth2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x12.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x12_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x12_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x24.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x24_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x24_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x6.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x6_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear12x6_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x12.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x12_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x12_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x24.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x24_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x24_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x6.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x6_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear16x6_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x12.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x12_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x12_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x24.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x24_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x24_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x6.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x6_large.mdl",one)
list.Set("WheelModels","models/Mechanics/gears/gear24x6_small.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_12t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_18t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_24t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_36t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_48t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_60t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_12t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_18t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_24t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_36t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_48t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_60t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_12t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_18t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_24t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_36t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_48t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/gear_60t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/bevel_12t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/bevel_18t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/bevel_24t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/bevel_36t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/bevel_48t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/bevel_60t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/vert_12t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/vert_18t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/vert_24t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/vert_36t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_20t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_40t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_80t1.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_20t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_40t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_80t2.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_20t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_40t3.mdl",one)
list.Set("WheelModels","models/Mechanics/gears2/pinion_80t3.mdl",one)


list.Set("WheelModels","models/NatesWheel/nateswheel.mdl",zero)
list.Set("WheelModels","models/NatesWheel/nateswheelwide.mdl",zero)
list.Set("WheelModels","models/XQM/JetEnginePropeller.mdl",zero)
list.Set("WheelModels","models/XQM/JetEnginePropellerMedium.mdl",zero)
list.Set("WheelModels","models/XQM/JetEnginePropellerBig.mdl",zero)
list.Set("WheelModels","models/XQM/JetEnginePropellerHuge.mdl",zero)
list.Set("WheelModels","models/XQM/JetEnginePropellerLarge.mdl",zero)
list.Set("WheelModels","models/XQM/HelicopterRotor.mdl",zero)
list.Set("WheelModels","models/XQM/HelicopterRotorMedium.mdl",zero)
list.Set("WheelModels","models/XQM/HelicopterRotorBig.mdl",zero)
list.Set("WheelModels","models/XQM/HelicopterRotorHuge.mdl",zero)
list.Set("WheelModels","models/XQM/HelicopterRotorLarge.mdl",zero)
list.Set("WheelModels","models/XQM/Propeller1.mdl",zero)
list.Set("WheelModels","models/XQM/Propeller1Medium.mdl",zero)
list.Set("WheelModels","models/XQM/Propeller1Big.mdl",zero)
list.Set("WheelModels","models/XQM/Propeller1Huge.mdl",zero)
list.Set("WheelModels","models/XQM/Propeller1Large.mdl",zero)
list.Set("WheelModels","models/XQM/AirPlaneWheel1.mdl",zero)
list.Set("WheelModels","models/XQM/AirPlaneWheel1Medium.mdl",zero)
list.Set("WheelModels","models/XQM/AirPlaneWheel1Big.mdl",zero)
list.Set("WheelModels","models/XQM/AirPlaneWheel1Huge.mdl",zero)
list.Set("WheelModels","models/XQM/AirPlaneWheel1Large.mdl",zero)


list.Set("WheelModels","models/xeon133/offroad/Off-road-20.mdl",zero)
list.Set("WheelModels","models/xeon133/offroad/Off-road-30.mdl",zero)
list.Set("WheelModels","models/xeon133/offroad/Off-road-40.mdl",zero)
list.Set("WheelModels","models/xeon133/offroad/Off-road-50.mdl",zero)
list.Set("WheelModels","models/xeon133/offroad/Off-road-60.mdl",zero)
list.Set("WheelModels","models/xeon133/offroad/Off-road-70.mdl",zero)
list.Set("WheelModels","models/xeon133/offroad/Off-road-80.mdl",zero)
