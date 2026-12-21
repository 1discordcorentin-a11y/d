-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/glide_turret.lua
TOOL.Category="Glide"
TOOL.Name="#tool.glide_turret.name"

TOOL.Information={
{name="left"},
{name="right"}
}

TOOL.ClientConVar={
delay=0.05,
damage=5,
spread=0.5,
sound_preset="minigun",
is_explosive=0,

tracer_r=255,
tracer_g=160,
tracer_b=35
}

local SOUND_PRESETS={
["silent"]={"",""},
["minigun"]={")glide/weapons/mg_shoot_loop.wav",")glide/weapons/mg_shoot_stop.wav"},
["valkyrie_turret"]={"glide/weapons/turret_mg_loop.wav","glide/weapons/turret_mg_end.wav"},
["hunter_turret"]={"glide/weapons/turret_hunt_loop.wav","glide/weapons/turret_hunt_end.wav"},
["strikeforce_cannon"]={")glide/weapons/b11_turret_loop.wav",")glide/weapons/b11_turret_loop_end.wav"}
}

local function IsGlideTurret(ent)
return IsValid(ent)&&ent:GetClass()=="glide_standalone_turret"
end
































function TOOL:LeftClick(trace)
local ent=trace.Entity

 if IsGlideTurret(ent)then




 return true
 end

 local ply=self:GetOwner()
if!ply:CheckLimit("glide_standalone_turrets")then return false end





















 return true
end

function TOOL:RightClick(trace)
local ent=trace.Entity
 if!IsGlideTurret(ent)then return false end

































 return true
end

local cvarMaxDamage=GetConVar("glide_turret_max_damage")
local cvarMinDelay=GetConVar("glide_turret_min_delay")

local conVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:Help("#tool.glide_turret.desc")
panel:ToolPresets("glide_turret",conVarsDefault)

local options={}

for k,_ in pairs(SOUND_PRESETS)do
 options[k]={glide_turret_sound_preset=k}
end

 panel:AddControl("combobox",{
Label="#tool.glide_turret.sound_preset",
Options=options
})

panel:AddControl("slider",{
Label="#tool.glide_turret.delay",
command="glide_turret_delay",
type="float",
min=cvarMinDelay&&cvarMinDelay:GetFloat()||0.02,
max=5
})

panel:AddControl("slider",{
Label="#tool.glide_turret.damage",
command="glide_turret_damage",
min=1,
max=cvarMaxDamage&&cvarMaxDamage:GetFloat()||50
})

panel:AddControl("slider",{
Label="#tool.glide_turret.spread",
command="glide_turret_spread",
type="float",
min=0,
max=5
})

panel:AddControl("checkbox",{
Label="#tool.glide_turret.explosive",
command="glide_turret_is_explosive"
})

panel:AddControl("color",{
Label="#tool.glide_turret.tracer_color",
red="glide_turret_tracer_r",
green="glide_turret_tracer_g",
blue="glide_turret_tracer_b",
alpha=nil
}).Mixer:SetAlphaBar(false)
end
