-- oink.industries
-- lua source: addons/gmod-hl2-tools/lua/weapons/gmod_tool/stools/prop_door.lua



TOOL.Category="Half-Life 2"
TOOL.Name="#tool.prop_door"

TOOL.ClientConVar[ "model"]="models/props_c17/door01_left.mdl"
TOOL.ClientConVar[ "type"]="1"
TOOL.ClientConVar[ "key_open"]="38"
TOOL.ClientConVar[ "key_close"]="39"
TOOL.ClientConVar[ "key_lock"]="40"
TOOL.ClientConVar[ "key_unlock"]="41"

TOOL.ClientConVar[ "auto_close"]="1"
TOOL.ClientConVar[ "auto_close_delay"]="4"

TOOL.ClientConVar[ "skin"]="1"

TOOL.ClientConVar[ "r_double"]="0"
TOOL.ClientConVar[ "r_hardware"]="1"
TOOL.ClientConVar[ "r_distance"]="90"
TOOL.ClientConVar[ "r_speed"]="100"
TOOL.ClientConVar[ "breakable"]="0"

local gDoorUniqueID=0

cleanup.Register("prop_doors")

local minsZ={}
minsZ[ "models/props/portal_door_combined.mdl"]=-18.421800613403
minsZ[ "models/props_mining/elevator01_cagedoor.mdl"]=0
minsZ[ "models/props_mining/techgate01.mdl"]=-3.0040739147807e-05
minsZ[ "models/props_combine/combine_door01.mdl"]=-96.376152038574
minsZ[ "models/combine_gate_vehicle.mdl"]=-30.216606140137
minsZ[ "models/combine_gate_citizen.mdl"]=-30.00006103515
minsZ[ "models/props_lab/elevatordoor.mdl"]=-1


function TOOL:FixDynamicPos(mdl,pos,ang,minz)


if minsZ[ mdl]then minz=minsZ[ mdl]else minz=0 end

 local ent=self:GetOwner()

if mdl=="models/props_mining/elevator01_cagedoor.mdl"then
 ang:RotateAroundAxis(Vector(0,0,1),-90)
else
 pos=pos - Vector(0,0,minz)
end

 if mdl=="models/props_combine/combine_door01.mdl"then
 ang:RotateAroundAxis(Vector(0,0,1),-90)
end
 if mdl=="models/props_mining/techgate01.mdl"||mdl=="models/props_mining/techgate01_outland03.mdl"then
 ang:RotateAroundAxis(Vector(0,0,1),-90)
pos=pos - ent:GetRight()*80
 end

 if mdl=="models/props/portal_door_combined.mdl"then
 pos=pos - ent:GetUp()*21
 ang:RotateAroundAxis(Vector(0,0,1),-180)
end

 return pos,ang
end

function TOOL:FixRotatingPos(ent)
if!IsValid(ent)then return end

 local e=ent

 local min=ent:OBBMins()
local max=ent:OBBMaxs()
local pos=ent:GetPos()
local ang=ent:GetAngles()

local typ=self:GetClientNumber("type")
local doubl=self:GetClientNumber("r_double")+1

 if typ==1||typ==3 then pos=pos+ent:GetRight()*(max.y/ 2.01)*doubl end
 if typ==2 then pos=pos+ent:GetRight()*(max.y/ 3.1)*doubl end


 if typ==4 then pos=pos+ent:GetRight()*(max.y/ 2.34)*doubl end
 if typ==5 then pos=pos+ent:GetRight()*(max.y/ 2.04)*doubl end
 if typ==6 then pos=pos+ent:GetRight()*(max.y/ 2.21)*doubl end
 if typ==7 then pos=pos+ent:GetRight()*(max.y/ 2.057)*doubl end
 if typ==8 then pos=pos+ent:GetRight()*(max.y/ 2.07)*doubl end
 if typ==9 then pos=pos+ent:GetRight()*(max.y/ 2.067)*doubl end
 if typ==10 then pos=pos+ent:GetRight()*(max.y/ 2.081)*doubl end

 e:SetPos(pos - Vector(0,0,min.z))
e:SetAngles(ang)
e:Activate()
end





























































































































































































































function TOOL:LeftClick(trace)

if trace.HitSky||!trace.HitPos then return false end
 if IsValid(trace.Entity)then return false end
 do return true end
























































end

function TOOL:UpdateGhostEntity(ent,ply)

if!IsValid(ent)||!IsValid(ply)then return end

 local trace=ply:GetEyeTrace()

if IsValid(trace.Entity)||!trace.Hit then ent:SetNoDraw(true)return end

 ent:SetPos(trace.HitPos)
ent:SetAngles(Angle(0,ply:GetAngles().y,0))
ent:SetSkin(self:GetClientNumber("skin")- 1)

ent:SetBodygroup(1,self:GetClientNumber("r_hardware"))

if self:GetClientNumber("type")==0 then
 local pos,angD=self:FixDynamicPos(ent:GetModel(),ent:GetPos(),ent:GetAngles(),ent:OBBMins().z)

ent:SetPos(pos)
ent:SetAngles(angD)
else
 self:FixRotatingPos(ent)
end

 ent:SetNoDraw(false)

end

function TOOL:MakeGhostEntity(model,pos,angle)
util.PrecacheModel(model)


if CLIENT&&game.SinglePlayer()then return end

 self:ReleaseGhostEntity()



do self.GhostEntity=ents.CreateClientProp(model)
end

 if!IsValid(self.GhostEntity)then self.GhostEntity=nil return end

 self.GhostEntity:SetModel(model)
self.GhostEntity:SetPos(pos)
self.GhostEntity:SetAngles(angle)
self.GhostEntity:Spawn()

self.GhostEntity:SetSolid(SOLID_VPHYSICS)
self.GhostEntity:SetMoveType(MOVETYPE_NONE)
self.GhostEntity:SetNotSolid(true)
self.GhostEntity:SetRenderMode(RENDERMODE_TRANSALPHA)
self.GhostEntity:SetColor(Color(255,255,255,150))
end

local OldMDL=GetConVarString("prop_door_model")
function TOOL:Think()
if CLIENT&&OldMDL!=GetConVarString("prop_door_model")then
 OldMDL=GetConVarString("prop_door_model")
if LocalPlayer():GetTool()&&LocalPlayer():GetTool("prop_door")then LocalPlayer():GetTool():UpdateControlPanel()end
 end

 if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=self:GetClientInfo("model")then
 self:MakeGhostEntity(self:GetClientInfo("model"),Vector(0,0,0),Angle(0,0,0))
end
 self:UpdateGhostEntity(self.GhostEntity,self:GetOwner())
end









list.Set("DoorModels","models/props_c17/door01_left.mdl",{prop_door_type=1})
list.Set("DoorModels","models/props_c17/door02_double.mdl",{prop_door_type=2})
list.Set("DoorModels","models/props_doors/door03_slotted_left.mdl",{prop_door_type=1})

list.Set("DoorModels","models/props_combine/combine_door01.mdl",{prop_door_type=0})
list.Set("DoorModels","models/combine_gate_vehicle.mdl",{prop_door_type=0})
list.Set("DoorModels","models/combine_gate_citizen.mdl",{prop_door_type=0})

list.Set("DoorModels","models/props_lab/elevatordoor.mdl",{prop_door_type=0})
list.Set("DoorModels","models/props_doors/doorklab01.mdl",{prop_door_type=0})

if IsMounted("episodic")then list.Set("DoorModels","models/props_c17/door03_left.mdl",{prop_door_type=3})end
if IsMounted("zps")then list.Set("DoorModels","models/props_corpsington/doors/swingdoor01.mdl",{prop_door_type=1})end


if IsMounted("portal2")then
 list.Set("DoorModels","models/props/portal_door_combined.mdl",{prop_door_type=0})
end

if IsMounted("left4dead2")||IsMounted("left4dead")then
 list.Set("DoorModels","models/props_doors/doormainmetal01.mdl",{prop_door_type=7})
list.Set("DoorModels","models/props_doors/doormainmetalsmall01.mdl",{prop_door_type=1})

list.Set("DoorModels","models/props_doors/doorfreezer01.mdl",{prop_door_type=6})

list.Set("DoorModels","models/props_doors/doormainmetalwindow01.mdl",{prop_door_type=10})
list.Set("DoorModels","models/props_doors/doormainmetalwindowsmall01.mdl",{prop_door_type=1})

list.Set("DoorModels","models/props_doors/doormain01.mdl",{prop_door_type=1})
list.Set("DoorModels","models/props_doors/doormain01_airport.mdl",{prop_door_type=7})
list.Set("DoorModels","models/props_doors/doormain01_airport_small.mdl",{prop_door_type=8})
list.Set("DoorModels","models/props_doors/doormain01_small.mdl",{prop_door_type=9})
end

if IsMounted("left4dead2")then
 list.Set("DoorModels","models/props_downtown/door_interior_128_01.mdl",{prop_door_type=1})
list.Set("DoorModels","models/props_downtown/metal_door_112.mdl",{prop_door_type=1})
list.Set("DoorModels","models/props_doors/door_rotate_112.mdl",{prop_door_type=1})
list.Set("DoorModels","models/props_doors/door_sliding_112.mdl",{prop_door_type=1})


list.Set("DoorModels","models/props_doors/checkpoint_door_-01.mdl",{prop_door_type=4})
list.Set("DoorModels","models/props_doors/checkpoint_door_-02.mdl",{prop_door_type=5})
list.Set("DoorModels","models/props_doors/checkpoint_door_01.mdl",{prop_door_type=6})
list.Set("DoorModels","models/props_doors/checkpoint_door_02.mdl",{prop_door_type=5})


list.Set("DoorModels","models/props_doors/doormain_rural01.mdl",{prop_door_type=9})
list.Set("DoorModels","models/props_doors/doormain_rural01_small.mdl",{prop_door_type=9})
end

if IsMounted("left4dead2")||IsMounted("csgo")then
 list.Set("DoorModels","models/props_downtown/door_interior_112_01.mdl",{prop_door_type=1})
list.Set("DoorModels","models/props_downtown/metal_door_112.mdl",{prop_door_type=1})
end
if IsMounted("left4dead2")||IsMounted("left4dead")||IsMounted("csgo")then
 list.Set("DoorModels","models/props_doors/doorglassmain01.mdl",{prop_door_type=10})
list.Set("DoorModels","models/props_doors/doorglassmain01_small.mdl",{prop_door_type=10})
end

if IsMounted("ep2")then
 list.Set("DoorModels","models/props_mining/elevator01_cagedoor.mdl",{prop_door_type=0})
list.Set("DoorModels","models/props_mining/techgate01.mdl",{prop_door_type=0})


end



TOOL.Information={{name="left"}}

language.Add("tool.prop_door","Doors")
language.Add("tool.prop_door.name","Door Tool")
language.Add("tool.prop_door.desc","Spawn a variety of doors")
language.Add("tool.prop_door.left","Spawn a door")

language.Add("tool.prop_door.model","Door Model:")
language.Add("tool.prop_door.key_open","Open door")
language.Add("tool.prop_door.key_close","Close door")
language.Add("tool.prop_door.key_lock","Lock door")
language.Add("tool.prop_door.key_unlock","Unlock door")
language.Add("tool.prop_door.auto_close","Auto close")
language.Add("tool.prop_door.auto_close_delay","Auto close delay:")
language.Add("tool.prop_door.skin","Door skin:")

language.Add("tool.prop_door.specific","Door specific options")

language.Add("tool.prop_door.r_double","Make double doors")
language.Add("tool.prop_door.breakable","Make breakable (if model supports it)")
language.Add("tool.prop_door.r_hardware","Hardware Type")
language.Add("tool.prop_door.r_distance","Rotation distance:")
language.Add("tool.prop_door.r_speed","Open speed:")

language.Add("tool.prop_door.lever","Lever")
language.Add("tool.prop_door.pushbar","Push Bar")
language.Add("tool.prop_door.keypad","Lever with Keypad")

language.Add("Cleanup_prop_doors","Doors")
language.Add("Cleaned_prop_doors","Cleaned up all Doors")
language.Add("SBoxLimit_prop_doors","You've hit the Door limit!")
language.Add("Undone_prop_door","Door undone")

language.Add("max_prop_doors","Max Doors:")

function TOOL:UpdateControlPanel(index)
local panel=controlpanel.Get("prop_door")
if!panel then Msg("Couldn't find prop_door panel!")return end

 panel:ClearControls()
self.BuildCPanel(panel)
end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:AddControl("ComboBox",{MenuButton=1,Folder="prop_door",Options={[ "#preset.default"]=ConVarsDefault},CVars=table.GetKeys(ConVarsDefault)})

panel:AddControl("PropSelect",{Label="#tool.prop_door.model",Height=3,ConVar="prop_door_model",Models=list.Get("DoorModels")})
panel:AddControl("Numpad",{Label="#tool.prop_door.key_open",Label2="#tool.prop_door.key_close",Command="prop_door_key_open",Command2="prop_door_key_close"})
panel:AddControl("Numpad",{Label="#tool.prop_door.key_lock",Label2="#tool.prop_door.key_unlock",Command="prop_door_key_lock",Command2="prop_door_key_unlock"})

panel:AddControl("Checkbox",{Label="#tool.prop_door.auto_close",Command="prop_door_auto_close"})
panel:AddControl("Slider",{Label="#tool.prop_door.auto_close_delay",Type="Float",Min=0,Max=32,Command="prop_door_auto_close_delay"})

local typ=GetConVarNumber("prop_door_type")
local numSkins=NumModelSkins(GetConVarString("prop_door_model"))

if typ==0&&numSkins<=1 then return end

 panel:Help("#tool.prop_door.specific")

if numSkins>1 then
 panel:AddControl("Slider",{Label="#tool.prop_door.skin",Min=1,Max=numSkins,Command="prop_door_skin"})
end

 if typ==0 then return end

 panel:AddControl("Checkbox",{Label="#tool.prop_door.r_double",Command="prop_door_r_double"})

panel:AddControl("Checkbox",{Label="#tool.prop_door.breakable",Command="prop_door_breakable"})

local r_hard=GetConVarNumber("prop_door_r_hardware")
if(typ!=3&&r_hard==3)||(typ==2&&r_hard!=1)then LocalPlayer():ConCommand("prop_door_r_hardware 1")end

 local r_hardware={
["#tool.prop_door.lever"]={prop_door_r_hardware="1"},
["#tool.prop_door.pushbar"]={prop_door_r_hardware="2"}
}

if typ==3 then r_hardware["#tool.prop_door.keypad"]={prop_door_r_hardware="3"}end

 if typ!=2 then
 panel:AddControl("ListBox",{Label="#tool.prop_door.r_hardware",Height=68,Options=r_hardware})
end

 panel:AddControl("Slider",{Label="#tool.prop_door.r_distance",Type="Float",Min=72,Max=128,Command="prop_door_r_distance"})
panel:AddControl("Slider",{Label="#tool.prop_door.r_speed",Type="Float",Min=48,Max=256,Command="prop_door_r_speed"})
end
