-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/thruster.lua

TOOL.Category="Construction"
TOOL.Name="#tool.thruster.name"

TOOL.ClientConVar[ "force"]="1500"
TOOL.ClientConVar[ "model"]="models/props_phx2/garbage_metalcan001a.mdl"
TOOL.ClientConVar[ "keygroup"]="45"
TOOL.ClientConVar[ "keygroup_back"]="42"
TOOL.ClientConVar[ "toggle"]="0"
TOOL.ClientConVar[ "collision"]="0"
TOOL.ClientConVar[ "effect"]="fire"
TOOL.ClientConVar[ "damageable"]="0"
TOOL.ClientConVar[ "soundname"]="PhysicsCannister.ThrusterLoop"

TOOL.Information={{name="left"}}

cleanup.Register("thrusters")

local function IsValidThrusterModel(model)
for mdl,_ in pairs(list.Get("ThrusterModels"))do
 if mdl:lower()==model:lower()then return true end
 end
 return false
end

function TOOL:LeftClick(trace)

if trace.Entity&&trace.Entity:IsPlayer()then return false end




 do return true end



















































































end



































































function TOOL:UpdateGhostThruster(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:GetClass()=="gmod_thruster"||trace.Entity:IsPlayer())then

 ent:SetNoDraw(true)
return

 end

 local ang=trace.HitNormal:Angle()
ang.pitch=ang.pitch+90

 local min=ent:OBBMins()
ent:SetPos(trace.HitPos - trace.HitNormal*min.z)
ent:SetAngles(ang)

ent:SetNoDraw(false)

end

function TOOL:Think()

local mdl=self:GetClientInfo("model")
if!IsValidThrusterModel(mdl)then self:ReleaseGhostEntity()return end

 if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=mdl:lower()then
 self:MakeGhostEntity(mdl,vector_origin,angle_zero)
end

 self:UpdateGhostThruster(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.thruster.desc")
CPanel:ToolPresets("thruster",ConVarsDefault)

CPanel:KeyBinder("#tool.thruster.forward","thruster_keygroup","#tool.thruster.back","thruster_keygroup_back")

CPanel:NumSlider("#tool.thruster.force","thruster_force",1,10000)

local combo=CPanel:ComboBoxMulti("#tool.thruster.effect")
for k,v in pairs(list.Get("ThrusterEffects"))do
 combo:AddOption(k,{thruster_effect=v.thruster_effect})
end

 CPanel:ComboBoxMulti("#tool.thruster.sound",list.Get("ThrusterSounds"))

CPanel:CheckBox("#tool.thruster.toggle","thruster_toggle")
CPanel:CheckBox("#tool.thruster.collision","thruster_collision")
CPanel:CheckBox("#tool.thruster.damagable","thruster_damageable")

CPanel:PropSelect("#tool.thruster.model","thruster_model",list.Get("ThrusterModels"),0)

end

list.Set("ThrusterSounds","#thrustersounds.none",{thruster_soundname=""})
list.Set("ThrusterSounds","#thrustersounds.steam",{thruster_soundname="PhysicsCannister.ThrusterLoop"})
list.Set("ThrusterSounds","#thrustersounds.zap",{thruster_soundname="WeaponDissolve.Charge"})
list.Set("ThrusterSounds","#thrustersounds.beam",{thruster_soundname="WeaponDissolve.Beam"})
list.Set("ThrusterSounds","#thrustersounds.elevator",{thruster_soundname="eli_lab.elevator_move"})
list.Set("ThrusterSounds","#thrustersounds.energy",{thruster_soundname="combine.sheild_loop"})
list.Set("ThrusterSounds","#thrustersounds.ring",{thruster_soundname="k_lab.ringsrotating"})
list.Set("ThrusterSounds","#thrustersounds.resonance",{thruster_soundname="k_lab.teleport_rings_high"})
list.Set("ThrusterSounds","#thrustersounds.dropship",{thruster_soundname="k_lab2.DropshipRotorLoop"})
list.Set("ThrusterSounds","#thrustersounds.machine",{thruster_soundname="Town.d1_town_01_spin_loop"})

list.Set("ThrusterModels","models/dav0r/thruster.mdl",{})
list.Set("ThrusterModels","models/MaxOfS2D/thruster_projector.mdl",{})
list.Set("ThrusterModels","models/MaxOfS2D/thruster_propeller.mdl",{})
list.Set("ThrusterModels","models/thrusters/jetpack.mdl",{})
list.Set("ThrusterModels","models/props_junk/plasticbucket001a.mdl",{})
list.Set("ThrusterModels","models/props_junk/PropaneCanister001a.mdl",{})
list.Set("ThrusterModels","models/props_junk/propane_tank001a.mdl",{})
list.Set("ThrusterModels","models/props_junk/PopCan01a.mdl",{})
list.Set("ThrusterModels","models/props_junk/MetalBucket01a.mdl",{})
list.Set("ThrusterModels","models/props_lab/jar01a.mdl",{})
list.Set("ThrusterModels","models/props_c17/lampShade001a.mdl",{})
list.Set("ThrusterModels","models/props_c17/canister_propane01a.mdl",{})
list.Set("ThrusterModels","models/props_c17/canister01a.mdl",{})
list.Set("ThrusterModels","models/props_c17/canister02a.mdl",{})
list.Set("ThrusterModels","models/props_trainstation/trainstation_ornament002.mdl",{})
list.Set("ThrusterModels","models/props_junk/TrafficCone001a.mdl",{})
list.Set("ThrusterModels","models/props_c17/clock01.mdl",{})
list.Set("ThrusterModels","models/props_junk/terracotta01.mdl",{})
list.Set("ThrusterModels","models/props_c17/TrapPropeller_Engine.mdl",{})
list.Set("ThrusterModels","models/props_c17/FurnitureSink001a.mdl",{})
list.Set("ThrusterModels","models/props_trainstation/trainstation_ornament001.mdl",{})
list.Set("ThrusterModels","models/props_trainstation/trashcan_indoor001b.mdl",{})
list.Set("ThrusterModels","models/props_c17/pottery02a.mdl",{})
list.Set("ThrusterModels","models/props_c17/pottery03a.mdl",{})


list.Set("ThrusterModels","models/props_phx2/garbage_metalcan001a.mdl",{})


list.Set("ThrusterModels","models/hunter/plates/plate.mdl",{})
list.Set("ThrusterModels","models/hunter/blocks/cube025x025x025.mdl",{})


list.Set("ThrusterModels","models/XQM/AfterBurner1.mdl",{})
list.Set("ThrusterModels","models/XQM/AfterBurner1Medium.mdl",{})
list.Set("ThrusterModels","models/XQM/AfterBurner1Big.mdl",{})
list.Set("ThrusterModels","models/XQM/AfterBurner1Huge.mdl",{})
list.Set("ThrusterModels","models/XQM/AfterBurner1Large.mdl",{})
