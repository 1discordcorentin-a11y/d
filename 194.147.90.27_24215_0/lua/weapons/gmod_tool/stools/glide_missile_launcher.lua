-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_missile_launcher.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_missile_launcher.name"

TOOL.Information={
{name="left"},
{name="right"}
}

TOOL.ClientConVar={
delay=1,
lifetime=5,
radius=350,
damage=100,

missile_model="models/glide/weapons/homing_rocket.mdl",
missile_model_scale=1
}

local function IsGlideMissileLauncher(ent)
return IsValid(ent)&&ent:GetClass()=="glide_missile_launcher"
end
























function TOOL:LeftClick(trace)
local ent=trace.Entity

 if IsGlideMissileLauncher(ent)then




 return true
 end

 local ply=self:GetOwner()
if!ply:CheckLimit("glide_missile_launchers")then return false end





















 return true
end

function TOOL:RightClick(trace)
local ent=trace.Entity
 if!IsGlideMissileLauncher(ent)then return false end














 return true
end

local cvarMinDelay=GetConVar("glide_missile_launcher_min_delay")
local cvarMaxLifetime=GetConVar("glide_missile_launcher_max_lifetime")
local cvarMaxRadius=GetConVar("glide_missile_launcher_max_radius")
local cvarMaxDamage=GetConVar("glide_missile_launcher_max_damage")

local conVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_missile_launcher.desc")
panel:ToolPresets("glide_missile_launcher",conVarsDefault)

panel:AddControl("slider",{
Label="#tool.glide_missile_launcher.delay",
command="glide_missile_launcher_delay",
type="float",
min=cvarMinDelay&&cvarMinDelay:GetFloat()||0.5,
max=50
})

panel:AddControl("slider",{
Label="#tool.glide_missile_launcher.lifetime",
command="glide_missile_launcher_lifetime",
type="float",
min=1,
max=cvarMaxLifetime&&cvarMaxLifetime:GetFloat()||10
})

panel:AddControl("slider",{
Label="#tool.glide_missile_launcher.radius",
command="glide_missile_launcher_radius",
min=50,
max=cvarMaxRadius&&cvarMaxRadius:GetFloat()||500
})

panel:AddControl("slider",{
Label="#tool.glide_missile_launcher.damage",
command="glide_missile_launcher_damage",
min=1,
max=cvarMaxDamage&&cvarMaxDamage:GetFloat()||200
})

local models={}

for path,_ in pairs(list.Get("GlideProjectileModels"))do
 models[path]={convar=path}
end

 panel:PropSelect("#tool.glide_missile_launcher.missile_model","glide_missile_launcher_missile_model",models,4)
panel:NumSlider("#tool.glide_missile_launcher.missile_model_scale","glide_missile_launcher_missile_model_scale",0.5,3,1)
end
