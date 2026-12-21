-- oink.industries
-- lua source: addons/fading-door/lua/weapons/gmod_tool/stools/fading_door.lua
TOOL.Category="Construction"
TOOL.Name="#Fading Doors"
TOOL.Information={
{name="left"},
{name="right"},
{name="reload"},
}

TOOL.ClientConVar["key"]="41"
TOOL.ClientConVar["swap"]="0"
TOOL.ClientConVar["reversed"]="0"
TOOL.ClientConVar["mat"]="sprites/heatwave"
TOOL.ClientConVar["opensound"]="0"
TOOL.ClientConVar["loopsound"]="0"
TOOL.ClientConVar["closesound"]="0"





local Sounds={
"doors/doorstop1.wav",
"npc/turret_floor/retract.wav",
"npc/roller/mine/combine_mine_deactivate1.wav",
"npc/roller/mine/combine_mine_deploy1.wav",
"npc/roller/mine/rmine_taunt1.wav",
"npc/scanner/scanner_nearmiss2.wav",
"npc/scanner/scanner_siren1.wav",
"npc/barnacle/barnacle_gulp1.wav",
"npc/barnacle/barnacle_gulp2.wav",
"npc/combine_gunship/attack_start2.wav",
"npc/combine_gunship/attack_stop2.wav",
"npc/dog/dog_pneumatic1.wav",
"npc/dog/dog_pneumatic2.wav",
}

local LoopSounds={
"ambient/machines/machine6.wav",
"ambient/energy/force_field_loop1.wav",
"physics/metal/canister_scrape_smooth_loop1.wav",
"ambient/levels/citadel/citadel_drone_loop5.wav",
"ambient/levels/citadel/citadel_drone_loop6.wav",
"ambient/atmosphere/city_rumble_loop1.wav",
"ambient/machines/city_ventpump_loop1.wav",
"ambient/machines/combine_shield_loop3.wav",
"npc/manhack/mh_engine_loop1.wav",
"npc/manhack/mh_engine_loop2.wav",
}

do
 language.Add("tool.fading_door.name","Fading Doors")
language.Add("tool.fading_door.desc","Makes anything into a fadable door")
language.Add("tool.fading_door.left","Convert to fading door")
language.Add("tool.fading_door.right","Copy data")
language.Add("tool.fading_door.reload","Remove fading door")

function TOOL:BuildCPanel()
self:AddControl("Header",{Text="#tool.fading_door.name",Description="#tool.fading_door.desc"})
self:AddControl("CheckBox",{Label="Reversed",Command="fading_door_reversed"})
self:AddControl("CheckBox",{Label="Toggle Active",Command="fading_door_swap"})

local DoorOpenSound=vgui.Create("CtrlListBox",self)
DoorOpenSound:AddOption("None",{fading_door_opensound="0"})

local left=vgui.Create("DLabel",self)
left:SetText("Open Sound")
left:SetDark(true)
DoorOpenSound:SetHeight(25)
DoorOpenSound:Dock(TOP)

self:AddItem(left,DoorOpenSound)

local DoorActiveSound=vgui.Create("CtrlListBox",self)
DoorActiveSound:AddOption("None",{fading_door_loopsound="0"})

for i,soundName in ipairs(LoopSounds)do
 if file.Exists("sound/".. soundName,"GAME")then
 DoorActiveSound:AddOption(tostring(i),{fading_door_loopsound=tostring(i)})
end
 end

 local left=vgui.Create("DLabel",self)
left:SetText("Active Sound")
left:SetDark(true)
DoorActiveSound:SetHeight(25)
DoorActiveSound:Dock(TOP)

self:AddItem(left,DoorActiveSound)

local DoorCloseSound=vgui.Create("CtrlListBox",self)
DoorCloseSound:AddOption("None",{fading_door_closesound="0"})

for i,soundName in ipairs(Sounds)do
 if file.Exists("sound/".. soundName,"GAME")then
 DoorOpenSound:AddOption(tostring(i),{fading_door_opensound=tostring(i)})
DoorCloseSound:AddOption(tostring(i),{fading_door_closesound=tostring(i)})
end
 end

 local left=vgui.Create("DLabel",self)
left:SetText("Close Sound")
left:SetDark(true)
DoorCloseSound:SetHeight(25)
DoorCloseSound:Dock(TOP)

self:AddItem(left,DoorCloseSound)
self:AddControl("Numpad",{Label="Button",ButtonSize="22",Command="fading_door_key"})
self:MatSelect("fading_door_mat",list.Get("OverrideMaterials"),true,0.33,0.33)
end

 local EFFECT={}

net.Receive("DrawFadeDoor",function()
local String=net.ReadString()
if String=="0"then
 EFFECT.Type=nil
 EFFECT.Ent=nil
 if EFFECT.Remove==false then EFFECT.Remove=true end
 else
 EFFECT.Type=nil
 EFFECT.Ent=nil
 if EFFECT.Remove==nil then util.Effect("render_fade_door",EffectData())end
 EFFECT.Remove=false

 local Table=string.Explode("_",String)
local Ent=ents.GetByIndex(tonumber(Table[1]))
if IsValid(Ent)then
 EFFECT.Type=tonumber(Table[2])
EFFECT.Ent=Ent
 end
 end
 end)

function EFFECT:Init()end

 function EFFECT:Think()

local pl=LocalPlayer()
local Pos=pl:EyePos()
local Trace={}
Trace.start=Pos
 Trace.endpos=Pos+(pl:GetAimVector()*10)
Trace.filter={pl}
local TR=util.TraceLine(Trace)
self:SetPos(TR.HitPos)


if!IsValid(EFFECT.Ent)then
 EFFECT.Type=nil
 EFFECT.Ent=nil
 EFFECT.Remove=true
 end

 if EFFECT.Remove||EFFECT.Remove==nil then
 EFFECT.Remove=nil
 return false
 end
 return true
 end

 function EFFECT:Render()
if IsValid(EFFECT.Ent)then
 if EFFECT.Type==1 then
 halo.Add({EFFECT.Ent},Color(255,255,255,255),10,10,1,true,false)
elseif EFFECT.Type==2 then
 halo.Add({EFFECT.Ent},Color(100,255,100,255),10,10,1,true,false)
else
 halo.Add({EFFECT.Ent},Color(255,150,50,255),10,10,1,true,false)
end
 end
 end

 effects.Register(EFFECT,"render_fade_door",true)

function TOOL:LeftClick(tr)
if!tr.Entity||!tr.Entity:IsValid()then return false end
 if tr.Entity:IsPlayer()||tr.HitWorld then return false end
 return true
 end

 function TOOL:RightClick(tr)
if!tr.Entity||!tr.Entity:IsValid()then return false end
 if tr.Entity:IsPlayer()||tr.HitWorld then return false end
 return true
 end

 function TOOL:Reload(tr)
if!tr.Entity||!tr.Entity:IsValid()then return false end
 if tr.Entity:IsPlayer()||tr.HitWorld then return false end
 return true
 end

 return
end
