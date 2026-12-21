-- oink.industries
-- lua source: addons/prop2mesh/lua/entities/sent_prop2mesh_legacy.lua
AddCSLuaFile()
DEFINE_BASECLASS("sent_prop2mesh")

ENT.PrintName="sent_prop2mesh_legacy"
ENT.Author="shadowscion"
ENT.AdminOnly=false


ENT.RenderGroup=RENDERGROUP_BOTH

cleanup.Register("sent_prop2mesh_legacy")

do
 local cvar=CreateClientConVar("prop2mesh_legacy_hide",0,true,false)
local draw_disable=cvar:GetBool()

cvars.AddChangeCallback("prop2mesh_legacy_hide",function(cvar,old,new)
draw_disable=tobool(new)
end,"swaplegacyhide")

function ENT:Draw()
if draw_disable then
 return
 end
 self:DrawModel()
end

 return
end
