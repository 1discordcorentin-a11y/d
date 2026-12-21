-- oink.industries
-- lua source: addons/makespherical/lua/autorun/makesphericalcore.lua

















AddCSLuaFile("makesphericalcore.lua")

MakeSpherical=MakeSpherical||{}
local MakeSpherical=MakeSpherical

function MakeSpherical.CanTool(ent)

if
!ent:IsValid()
||string.find(ent:GetClass(),"npc_")||(ent:GetClass()=="player")
||string.find(ent:GetClass(),"prop_vehicle_")
||(ent:GetClass()=="prop_ragdoll")
||(ent:GetMoveType()~=MOVETYPE_VPHYSICS)
||(SERVER&&!ent:GetPhysicsObject():IsValid())

then return false

 end

 return true

end


















































































































































































































































 do

 local temp={}

usermessage.Hook("MakeSphericalAddRenderOffset",function(um)

local id=um:ReadShort()
local offset=um:ReadVector()
local ent=Entity(id)

if!ent:IsValid()then

 temp[ id]=offset
 return

 end

 ent.RenderOverride=function(self,flags)

self:SetRenderOrigin(self:LocalToWorld(offset))
self:SetupBones()
if self.Draw then self:Draw(flags)else self:DrawModel(flags)end
 self:SetRenderOrigin(nil)

end

 end)

usermessage.Hook("MakeSphericalRemoveRenderOffset",function(um)

local ent=Entity(um:ReadShort())
ent.RenderOverride=nil

 end)

hook.Add("OnEntityCreated","MakeSphericalEntityAddedDelay",function(ent)

local id=ent:EntIndex()
if!temp[ id]then return end

 ent.RenderOverride=function(self,flags)

self:SetRenderOrigin(offset)
self:SetupBones()
if self.Draw then self:Draw(flags)else self:DrawModel(flags)end
 self:SetRenderOrigin(nil)

end

 temp[ id]=nil

 end)

end
