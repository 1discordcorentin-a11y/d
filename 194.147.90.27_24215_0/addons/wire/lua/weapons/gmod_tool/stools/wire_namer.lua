-- oink.industries
-- lua source: addons/wire/lua/weapons/gmod_tool/stools/wire_namer.lua
TOOL.Name="Namer"
TOOL.Category="Tools"
TOOL.Tab="Wire"

do
 language.Add("tool.wire_namer.name","Namer")
language.Add("tool.wire_namer.desc","Names wire components.")
language.Add("tool.wire_namer.left","Set name")
language.Add("tool.wire_namer.right","Copy name")
language.Add("tool.wire_namer.reload","Reset name")
TOOL.Information={{name="left"},{name="right"},{name="reload"}}

WireToolSetup.setToolMenuIcon("icon16/tag_blue.png")
end

TOOL.ClientConVar["name"]=""

local function SetName(ply,ent,data)
if data&&data.name then
 ent:SetNW2String("WireName",data.name)
duplicator.StoreEntityModifier(ent,"WireName",data)
else
 local name=ent:GetNW2String("WireName",false)

if name then
 ent:SetNW2String("WireName",nil)
end

 duplicator.ClearEntityModifier(ent,"WireName")
end
end

duplicator.RegisterEntityModifier("WireName",SetName)

function TOOL:LeftClick(trace)
local ent=trace.Entity
 if!ent:IsValid()||!ent.IsWire then return end
 do return true end





end

function TOOL:RightClick(trace)
local ent=trace.Entity
 if!ent:IsValid()||!ent.IsWire then return end
 do return true end




end

function TOOL:Reload(trace)
local ent=trace.Entity
 if!ent:IsValid()||!ent.IsWire then return end
 do return true end




end

function TOOL.BuildCPanel(panel)
panel:TextEntry("Name","wire_namer_name")
end
