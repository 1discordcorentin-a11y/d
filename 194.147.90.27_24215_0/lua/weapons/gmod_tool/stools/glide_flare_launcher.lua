-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_flare_launcher.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_flare_launcher.name"

TOOL.Information={
{name="left"},
{name="right"}
}

TOOL.ClientConVar={
delay=1.0,
force=1000
}

local function IsGlideFlareLauncher(ent)
return IsValid(ent)&&ent:GetClass()=="glide_flare_launcher"
end















function TOOL:LeftClick(trace)
local ent=trace.Entity

 if IsGlideFlareLauncher(ent)then




 return true
 end

 local ply=self:GetOwner()
if!ply:CheckLimit("glide_flare_launchers")then return false end





















 return true
end

function TOOL:RightClick(trace)
local ent=trace.Entity
 if!IsGlideFlareLauncher(ent)then return false end










 return true
end

local cvarMinDelay=GetConVar("glide_flare_launcher_min_delay")
local cvarMaxForce=GetConVar("glide_flare_launcher_max_force")

local conVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_flare_launcher.desc")
panel:ToolPresets("glide_flare_launcher",conVarsDefault)

panel:AddControl("slider",{
Label="#tool.glide_flare_launcher.delay",
command="glide_flare_launcher_delay",
type="float",
min=cvarMinDelay&&cvarMinDelay:GetFloat()||5.0,
max=30
})

panel:AddControl("slider",{
Label="#tool.glide_flare_launcher.force",
command="glide_flare_launcher_force",
type="float",
min=100,
max=cvarMaxForce&&cvarMaxForce:GetFloat()||3000
})
end
