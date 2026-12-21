-- oink.industries
-- lua source: addons/wire/lua/wire/stools/cd_ray.lua
WireToolSetup.setCategory("Memory")
WireToolSetup.open("cd_ray","CD Ray","gmod_wire_cd_ray",nil,"CD Rays")

do
 language.Add("Tool.wire_cd_ray.name","CD Ray Tool (Wire)")
language.Add("Tool.wire_cd_ray.desc","Spawns a CD Ray.")
language.Add("WireCDRayTool_cd_ray","CD Ray:")
language.Add("sboxlimit_wire_cd_rays","You've hit CD Rays limit!")
TOOL.Information={
{name="left",text="Create/Update ".. TOOL.Name},
{name="right",text="Create CD lock (to keep CD in same spot)"},
}
end

WireToolSetup.BaseLang()






TOOL.ClientConVar[ "model"]="models/jaanus/wiretool/wiretool_beamcaster.mdl"
TOOL.ClientConVar[ "lockmodel"]="models/venompapa/wirecdlock.mdl"
TOOL.ClientConVar[ "Range"]="64"
TOOL.ClientConVar[ "DefaultZero"]="0"










function TOOL:RightClick(trace)
if!trace.HitPos then return false end
 if trace.Entity:IsPlayer()then return false end
 do return true end



































end

function TOOL.BuildCPanel(panel)
WireDermaExts.ModelSelect(panel,"wire_cd_ray_Model",list.Get("Wire_Laser_Tools_Models"),1)
panel:NumSlider("Range","wire_cd_ray_Range",1,512,2)
end
