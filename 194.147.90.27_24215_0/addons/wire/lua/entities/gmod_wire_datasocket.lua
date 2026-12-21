-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_datasocket.lua
AddCSLuaFile()
DEFINE_BASECLASS("gmod_wire_socket")
ENT.PrintName="Wire Data Socket"
ENT.WireDebugName="Socket"

function ENT:GetPlugClass()
return "gmod_wire_dataplug"
end

 do
 local sockets=ents.FindByClass("gmod_wire_datasocket")||{}
local function DrawLinkHelperLinefunction()
for k,self in ipairs(sockets)do
 local Pos,_=self:GetLinkPos()

local Closest=self:GetClosestPlug()

if IsValid(Closest)&&self:CanLink(Closest)&&Closest:GetNWBool("PlayerHolding",false)&&Closest:GetClosestSocket()==self then
 local plugpos=Closest:GetPos():ToScreen()
local socketpos=Pos:ToScreen()
surface.SetDrawColor(255,255,100,255)
surface.DrawLine(plugpos.x,plugpos.y,socketpos.x,socketpos.y)
end
 end
 end

 function ENT:DrawEntityOutline()end

 function ENT:Initialize()
self:CacheData()
table.insert(sockets,self)
if#sockets==1 then
 hook.Add("HUDPaint","Wire_DataSocket_DrawLinkHelperLine",DrawLinkHelperLinefunction)
end
 end

 function ENT:OnRemove()
table.RemoveByValue(sockets,self)
if#sockets==0 then
 hook.Remove("HUDPaint","Wire_DataSocket_DrawLinkHelperLine")
end

 BaseClass.OnRemove(self)
end

 return
end
