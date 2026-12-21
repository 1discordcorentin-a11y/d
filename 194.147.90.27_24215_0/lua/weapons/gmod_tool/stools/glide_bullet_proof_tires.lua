-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_bullet_proof_tires.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_bullet_proof_tires.name"

TOOL.Information={
{name="left"},
{name="reload"}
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

local ApplyVehicleBulletproof





























function TOOL:LeftClick(trace)
local veh=GetGlideVehicle(trace)
if!veh then return false end






















 return true
end

function TOOL:RightClick(_trace)
return false
end

function TOOL:Reload(trace)
local veh=GetGlideVehicle(trace)
if!veh then return false end


















 return true
end

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_bullet_proof_tires.desc")
end
