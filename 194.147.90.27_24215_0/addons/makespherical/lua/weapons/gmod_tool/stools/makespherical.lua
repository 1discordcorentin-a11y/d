-- oink.industries
-- lua source: addons/makespherical/lua/weapons/gmod_tool/stools/makespherical.lua

















AddCSLuaFile("makespherical.lua")

TOOL.Category="Construction"
TOOL.Name="#tool.makespherical.name"
TOOL.Command=nil
TOOL.ConfigName=nil

TOOL.ClientConVar[ "radius"]="20"
TOOL.ClientConVar[ "offset"]="0"
TOOL.ClientConVar[ "offset_x"]="0"
TOOL.ClientConVar[ "offset_y"]="0"
TOOL.ClientConVar[ "offset_z"]="0"
TOOL.ClientConVar[ "useobbcenter"]="0"

do

 language.Add("tool.makespherical.name","Make Spherical")
language.Add("tool.makespherical.desc","Gives entities a spherical collisions with a defined radius")
language.Add("tool.makespherical.0","Left click to make an entity have spherical collisions based on its size. Right click to set collisions with a custom radius")
language.Add("tool.makespherical.1","Left click to make an entity have spherical collisions based on its size. Right click to set collisions with a custom radius")

function TOOL.BuildCPanel(panel)

panel:AddControl("Header",{Text="#tool.makespherical.name",Description="#tool.makespherical.desc"})

panel:AddControl("Slider",
{
Label="Set radius: ",
Type="Float",
Min="1",
Max="200",
Command="makespherical_radius"
})

panel:AddControl("CheckBox",
{
Label="Offset render origin?",
Command="makespherical_offset"
})

panel:AddControl("Label",
{
Text="Note: This only changes the position the prop's model is drawn at, getting the position or bounding box center in Lua or in "
.. "E2 will give the exact same coordinates.\nThe prop's position will still be the center of the sphere."
})

panel:AddControl("Slider",
{
Label="X Offset",
Type="Float",
Min="-100",
Max="100",
Command="makespherical_offset_x"
})

panel:AddControl("Slider",
{
Label="Y Offset",
Type="Float",
Min="-100",
Max="100",
Command="makespherical_offset_y"
})

panel:AddControl("Slider",
{
Label="Z Offset",
Type="Float",
Min="-100",
Max="100",
Command="makespherical_offset_z"
})

panel:AddControl("CheckBox",
{
Label="Offset position by bounding box center instead",
Command="makespherical_useobbcenter"
})

end

end

function TOOL:LeftClick(trace)

local ent=trace.Entity
 if!MakeSpherical.CanTool(ent)then return false end
 do return true end






























end

function TOOL:RightClick(trace)

local ent=trace.Entity
 if!MakeSpherical.CanTool(ent)then return false end
 do return true end




























end

function TOOL:Reload(trace)

local ent=trace.Entity
 if!MakeSpherical.CanTool(ent)then return false end
 do return true end



























end
