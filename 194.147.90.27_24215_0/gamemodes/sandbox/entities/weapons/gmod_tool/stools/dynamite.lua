-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/dynamite.lua

TOOL.Category="Construction"
TOOL.Name="#tool.dynamite.name"

TOOL.ClientConVar[ "group"]=52
TOOL.ClientConVar[ "damage"]=200
TOOL.ClientConVar[ "delay"]=0
TOOL.ClientConVar[ "model"]="models/dav0r/tnt/tnt.mdl"
TOOL.ClientConVar[ "remove"]=0

TOOL.Information={{name="left"}}

cleanup.Register("dynamite")

local function IsValidDynamiteModel(model)
for mdl,_ in pairs(list.Get("DynamiteModels"))do
 if mdl:lower()==model:lower()then return true end
 end
 return false
end

function TOOL:LeftClick(trace)

if!trace.HitPos||IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end
 do return true end










































end



























































function TOOL:UpdateGhostDynamite(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:IsPlayer()||trace.Entity:GetClass()=="gmod_dynamite")then
 ent:SetNoDraw(true)
return
 end

 ent:SetAngles(angle_zero)

local CurPos=ent:GetPos()
local Offset=CurPos - ent:NearestPoint(CurPos -(trace.HitNormal*512))

ent:SetPos(trace.HitPos+Offset)

ent:SetNoDraw(false)

end

function TOOL:Think()

local mdl=self:GetClientInfo("model")
if!IsValidDynamiteModel(mdl)then self:ReleaseGhostEntity()return end

 if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=mdl:lower()then
 self:MakeGhostEntity(mdl,vector_origin,angle_zero)
end

 self:UpdateGhostDynamite(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.dynamite.help")
CPanel:ToolPresets("dynamite",ConVarsDefault)

CPanel:KeyBinder("#tool.dynamite.explode","dynamite_group")

CPanel:NumSlider("#tool.dynamite.damage","dynamite_damage",0,500)
CPanel:ControlHelp("#tool.dynamite.damage.help")

CPanel:NumSlider("#tool.dynamite.delay","dynamite_delay",0,10)
CPanel:ControlHelp("#tool.dynamite.delay.help")

CPanel:CheckBox("#tool.dynamite.remove","dynamite_remove")

CPanel:PropSelect("#tool.dynamite.model","dynamite_model",list.Get("DynamiteModels"),0)

end

list.Set("DynamiteModels","models/dav0r/tnt/tnt.mdl",{})
list.Set("DynamiteModels","models/dav0r/tnt/tnttimed.mdl",{})
list.Set("DynamiteModels","models/dynamite/dynamite.mdl",{})
