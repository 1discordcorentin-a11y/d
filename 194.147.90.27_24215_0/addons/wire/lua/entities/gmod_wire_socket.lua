-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_socket.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Socket"
ENT.Purpose="Links with a plug"
ENT.Instructions="Move a plug close to a plug to link them, and data will be transferred through the link."
ENT.WireDebugName="Socket"

local SocketData=list.Get("Wire_Socket_Models")

hook.Add("ModelPlugLuaRefresh","gmod_wire_socket_updatemodels",function()
SocketData=list.Get("Wire_Socket_Models")
end)

function ENT:GetLinkPos()
return self:LocalToWorld(self.SockData.pos||Vector(0,0,0)),self:GetAngles()
end

function ENT:CanLink(Target)
if Target.Socket&&Target.Socket:IsValid()then return false end
 if self.SockData.plug~=Target:GetModel()then return false end






 return true
end

function ENT:GetClosestPlug()
local Pos,_=self:GetLinkPos()

local plugs=ents.FindInSphere(Pos,CLIENT&&self:GetNWInt("AttachRange",5)||self.AttachRange)

local ClosestDist
 local Closest

 for k,v in ipairs(plugs)do
 if v:GetClass()==self:GetPlugClass()&&!v:GetLinked()then
 local Dist=v:GetPos():Distance(Pos)
if ClosestDist==nil||ClosestDist>Dist then
 ClosestDist=Dist
 Closest=v
 end
 end
 end
 return Closest
end

function ENT:GetPlugClass()
return "gmod_wire_plug"
end

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"Linked")
end

function ENT:CacheData()
self.SockData=SocketData[ self:GetModel()]||{}
end

 do
 local sockets=ents.FindByClass("gmod_wire_socket")||{}
function ENT:DrawEntityOutline()
if GetConVar("wire_plug_drawoutline"):GetBool()then
 BaseClass.DrawEntityOutline(self)
end
 end

 local function DrawLinkHelperLinefunction()
for k,self in ipairs(sockets)do
 local Pos,_=self:GetLinkPos()

local Closest=self:GetClosestPlug()

if IsValid(Closest)&&self:CanLink(Closest)&&Closest:GetPlayerHolding()&&Closest:GetClosestSocket()==self then
 local plugpos=Closest:GetPos():ToScreen()
local socketpos=Pos:ToScreen()
surface.SetDrawColor(255,255,100,255)
surface.DrawLine(plugpos.x,plugpos.y,socketpos.x,socketpos.y)
end
 end
 end

 function ENT:Initialize()
self:CacheData()
table.insert(sockets,self)
if#sockets==1 then
 hook.Add("HUDPaint","Wire_Socket_DrawLinkHelperLine",DrawLinkHelperLinefunction)
end
 end

 function ENT:OnRemove()
table.RemoveByValue(sockets,self)
if#sockets==0 then
 hook.Remove("HUDPaint","Wire_Socket_DrawLinkHelperLine")
end
 BaseClass.OnRemove(self)
end

 return
end
