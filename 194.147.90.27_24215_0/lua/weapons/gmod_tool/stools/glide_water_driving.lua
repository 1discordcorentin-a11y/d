-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_water_driving.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_water_driving.name"

TOOL.Information={
{name="left"},
{name="right"}
}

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

function TOOL:LeftClick(trace)
local veh=GetGlideVehicle(trace)
if!veh then return false end


















 return true
end

function TOOL:RightClick(trace)
local veh=GetGlideVehicle(trace)
if!veh then return false end







 return true
end

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_water_driving.desc")
end
