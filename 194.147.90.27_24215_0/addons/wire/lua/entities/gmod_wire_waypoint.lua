-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_waypoint.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Waypoint Beacon"
ENT.WireDebugName="Waypoint"

function ENT:GetNextWaypoint()
return self:GetNWEntity("NextWaypoint")
end

 do
 local physBeamMat=Material("cable/physbeam")
function ENT:Draw()
BaseClass.Draw(self)

local nextWP=self:GetNextWaypoint()
if IsValid(nextWP)&&(LocalPlayer():GetEyeTrace().Entity==self)&&(EyePos():Distance(self:GetPos())<4096)then
 local start=self:GetPos()
local endpos=nextWP:GetPos()
local scroll=-3*CurTime()

render.SetMaterial(physBeamMat)
render.DrawBeam(start,endpos,8,scroll,(endpos-start):Length()/10+scroll,Color(255,255,255,192))
end
 end

 return
end
