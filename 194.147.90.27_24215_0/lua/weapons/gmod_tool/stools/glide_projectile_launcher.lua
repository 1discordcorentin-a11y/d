-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_projectile_launcher.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_projectile_launcher.name"

TOOL.Information={
{name="left"},
{name="right"}
}

TOOL.ClientConVar={
speed=10000,
gravity=700,
lifetime=5,
delay=2,
radius=350,
damage=100,
r=60,
g=60,
b=60,

projectile_model="models/props_phx/misc/flakshell_big.mdl",
projectile_model_scale=1
}

local function IsGlideProjectileLauncher(ent)
return IsValid(ent)&&ent:GetClass()=="glide_projectile_launcher"
end

































function TOOL:LeftClick(trace)
local ent=trace.Entity

 if IsGlideProjectileLauncher(ent)then




 return true
 end

 local ply=self:GetOwner()
if!ply:CheckLimit("glide_projectile_launchers")then return false end





















 return true
end

function TOOL:RightClick(trace)
local ent=trace.Entity
 if!IsGlideProjectileLauncher(ent)then return false end


























 return true
end

local cvarMaxLifetime=GetConVar("glide_projectile_launcher_max_lifetime")
local cvarMinDelay=GetConVar("glide_projectile_launcher_min_delay")
local cvarMaxRadius=GetConVar("glide_projectile_launcher_max_radius")
local cvarMaxDamage=GetConVar("glide_projectile_launcher_max_damage")

local conVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_projectile_launcher.desc")
panel:ToolPresets("glide_projectile_launcher",conVarsDefault)

panel:AddControl("slider",{
Label="#tool.glide_projectile_launcher.speed",
command="glide_projectile_launcher_speed",
type="float",
min=1,
max=20000
})

panel:AddControl("slider",{
Label="#tool.glide_projectile_launcher.gravity",
command="glide_projectile_launcher_gravity",
type="float",
min=1,
max=2000
})

panel:AddControl("slider",{
Label="#tool.glide_projectile_launcher.lifetime",
command="glide_projectile_launcher_lifetime",
type="float",
min=1,
max=cvarMaxLifetime&&cvarMaxLifetime:GetFloat()||10
})

panel:AddControl("slider",{
Label="#tool.glide_projectile_launcher.delay",
command="glide_projectile_launcher_delay",
type="float",
min=cvarMinDelay&&cvarMinDelay:GetFloat()||0.5,
max=50
})

panel:AddControl("slider",{
Label="#tool.glide_projectile_launcher.radius",
command="glide_projectile_launcher_radius",
min=50,
max=cvarMaxRadius&&cvarMaxRadius:GetFloat()||500
})

panel:AddControl("slider",{
Label="#tool.glide_projectile_launcher.damage",
command="glide_projectile_launcher_damage",
min=1,
max=cvarMaxDamage&&cvarMaxDamage:GetFloat()||200
})

panel:AddControl("color",{
Label="#tool.glide_projectile_launcher.smoke_color",
red="glide_projectile_launcher_r",
green="glide_projectile_launcher_g",
blue="glide_projectile_launcher_b",
alpha=nil
}).Mixer:SetAlphaBar(false)

local models={}

for path,_ in pairs(list.Get("GlideProjectileModels"))do
 models[path]={convar=path}
end

 panel:PropSelect("#tool.glide_projectile_launcher.projectile_model","glide_projectile_launcher_projectile_model",models,4)
panel:NumSlider("#tool.glide_projectile_launcher.projectile_model_scale","glide_projectile_launcher_projectile_model_scale",0.5,3,1)
end
