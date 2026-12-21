-- oink.industries
-- lua source: addons/wire/lua/wire/stools/dataplug.lua
WireToolSetup.setCategory("Advanced")
WireToolSetup.open("dataplug","Data - Plug/Socket","gmod_wire_datasocket",nil,"Plugs and Sockets")

do
 language.Add("Tool.wire_dataplug.name","Data Plug Tool (Wire)")
language.Add("Tool.wire_dataplug.desc","Spawns plugs and sockets for use with the hi-speed wire system.")
language.Add("sboxlimit_wire_dataplugs","You've hit plugs limit!")
language.Add("sboxlimit_wire_datasockets","You've hit sockets limit!")
language.Add("undone_wiredataplug","Undone Wire Data Plug")
language.Add("undone_wiredatasocket","Undone Wire Data Socket")
language.Add("Tool_wire_dataplug_weldforce","Plug weld force:")
language.Add("Tool_wire_dataplug_attachrange","Plug attachment detection range:")
language.Add("max_wire_dataplugs","Max Wire Dataplugs:")
TOOL.Information={
{name="left",text="Create/Update ".. TOOL.Name},
{name="right",text="Create/Update Plug"},
}
end

WireToolSetup.BaseLang()






TOOL.ClientConVar["model"]="models/hammy/pci_slot.mdl"
TOOL.ClientConVar["weldforce"]=5000
TOOL.ClientConVar["attachrange"]=5

function TOOL:GetConVars()
return self:GetClientNumber("weldforce"),math.Clamp(self:GetClientNumber("attachrange"),1,100)
end

local SocketData=list.Get("Wire_Socket_Models")

function TOOL:GetModel()
local model=self:GetClientInfo("model")
if!util.IsValidModel(model)||!util.IsValidProp(model)||!SocketData[ model]then return "models/props_lab/tpplugholder_single.mdl","models/props_lab/tpplug.mdl"end
 return model,SocketData[ model].plug
end





function TOOL:RightClick(trace)
if!trace then return false end
 if trace.Entity then
 if trace.Entity:IsPlayer()then return false end
 if trace.Entity:GetClass()=="gmod_wire_dataplug"then
 do return true end


 end
 end
 do return true end


















end

function TOOL:GetGhostAngle(trace)
local socketmodel=self:GetModel()
return trace.HitNormal:Angle()+(SocketData[socketmodel].ang||Angle(0,0,0))- Angle(90,0,0)
end

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_dataplug")
ModelPlug_AddToCPanel(panel,"Socket","wire_dataplug")
panel:NumSlider("#Tool_wire_dataplug_weldforce","wire_dataplug_weldforce",0,100000)
panel:NumSlider("#Tool_wire_dataplug_attachrange","wire_dataplug_attachrange",1,100)
end
