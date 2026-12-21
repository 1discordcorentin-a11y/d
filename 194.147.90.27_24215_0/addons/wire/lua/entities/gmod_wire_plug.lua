-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_plug.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Plug"
ENT.Author="Divran"
ENT.Purpose="Links with a socket"
ENT.Instructions="Move a plug close to a socket to link them, and data will be transferred through the link."
ENT.WireDebugName="Plug"

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"PlayerHolding")
self:NetworkVar("Bool",1,"Linked")
end

function ENT:GetSocketClass()
return "gmod_wire_socket"
end

function ENT:GetClosestSocket()
local sockets=ents.FindInSphere(self:GetPos(),100)

local ClosestDist
 local Closest

 for k,v in pairs(sockets)do
 if v:GetClass()==self:GetSocketClass()&&!v:GetLinked()then
 local pos,_=v:GetLinkPos()
local Dist=self:GetPos():Distance(pos)
if ClosestDist==nil||ClosestDist>Dist then
 ClosestDist=Dist
 Closest=v
 end
 end
 end

 return Closest
end

 do
 function ENT:DrawEntityOutline()
if GetConVar("wire_plug_drawoutline"):GetBool()then
 BaseClass.DrawEntityOutline(self)
end
 end
 return
end
