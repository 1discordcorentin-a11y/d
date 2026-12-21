-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/emitter.lua

TOOL.Category="Construction"
TOOL.Name="#tool.emitter.name"

TOOL.ClientConVar[ "key"]="51"
TOOL.ClientConVar[ "delay"]="1"
TOOL.ClientConVar[ "toggle"]="1"
TOOL.ClientConVar[ "starton"]="0"
TOOL.ClientConVar[ "effect"]="sparks"
TOOL.ClientConVar[ "scale"]="1"

TOOL.Information={
{name="left"},
{name="right"}
}

cleanup.Register("emitters")

function TOOL:LeftClick(trace,worldweld)

if trace.Entity&&trace.Entity:IsPlayer()then return false end




 do return true end
































































end

function TOOL:RightClick(trace)

return self:LeftClick(trace,true)

end
























































function TOOL:UpdateGhostEmitter(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:GetClass()=="gmod_emitter"||trace.Entity:IsPlayer())then

 ent:SetNoDraw(true)
return

 end

 ent:SetPos(trace.HitPos)
ent:SetAngles(trace.HitNormal:Angle())

ent:SetNoDraw(false)

end

function TOOL:Think()

if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!="models/props_lab/tpplug.mdl"then
 self:MakeGhostEntity("models/props_lab/tpplug.mdl",vector_origin,angle_zero)
end

 self:UpdateGhostEmitter(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.emitter.desc")
CPanel:ToolPresets("emitter",ConVarsDefault)

CPanel:KeyBinder("#tool.emitter.key","emitter_key")
CPanel:NumSlider("#tool.emitter.delay","emitter_delay",0.01,2)

CPanel:NumSlider("#tool.emitter.scale","emitter_scale",0,6)
CPanel:ControlHelp("#tool.emitter.scale.help")

CPanel:CheckBox("#tool.emitter.toggle","emitter_toggle")
CPanel:CheckBox("#tool.emitter.starton","emitter_starton")

local matselect=CPanel:MatSelect("emitter_effect",nil,true,0.25,0.25)
for k,v in pairs(list.Get("EffectType"))do
 matselect:AddMaterialEx(v.print,v.material||"gui/effects/default.png",k,{emitter_effect=k})
end

 CPanel:AddItem(matselect)

end
