-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_textentry.lua


AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Text Entry (Wire)"
ENT.WireDebugName="Text Entry"


function ENT:SetupDataTables()
self:NetworkVar("Float",0,"Hold")
self:NetworkVar("Bool",0,"DisableUse")
end

 do
 local panel




 net.Receive("wire_textentry_show",function()
local self=net.ReadEntity()
if!IsValid(self)then return end
 panel=Derma_StringRequestNoBlur(
"Wire Text Entry",
"Enter text below",
"",
function(text)
net.Start("wire_textentry_action")
net.WriteEntity(self)
net.WriteBool(true)
net.WriteString(text)
net.SendToServer()
end,
function()
net.Start("wire_textentry_action")
net.WriteEntity(self)
net.WriteBool(false)
net.WriteString("")
net.SendToServer()
end,
"Enter","Cancel"
)
end)

net.Receive("wire_textentry_kick",function()
if IsValid(panel)then
 panel:Remove()
end
 end)
return
end
