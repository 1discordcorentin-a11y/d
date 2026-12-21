-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/balloon.lua

TOOL.Category="Construction"
TOOL.Name="#tool.balloon.name"

TOOL.ClientConVar[ "ropelength"]="64"
TOOL.ClientConVar[ "force"]="500"
TOOL.ClientConVar[ "r"]="255"
TOOL.ClientConVar[ "g"]="255"
TOOL.ClientConVar[ "b"]="0"
TOOL.ClientConVar[ "model"]="normal_skin1"

TOOL.Information={
{name="left"},
{name="right"}
}

cleanup.Register("balloons")

function TOOL:LeftClick(trace,attach)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end
 do return true end





































































































end

function TOOL:RightClick(trace)

return self:LeftClick(trace,false)

end














































function TOOL:UpdateGhostBalloon(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:IsPlayer()||trace.Entity:GetClass()=="gmod_balloon")then
 ent:SetNoDraw(true)
return
 end

 local CurPos=ent:GetPos()
local NearestPoint=ent:NearestPoint(CurPos -(trace.HitNormal*512))
local Offset=CurPos - NearestPoint

 local pos=trace.HitPos+Offset

 local modeltable=list.GetEntry("BalloonModels",self:GetClientInfo("model"))
if modeltable&&modeltable.skin then ent:SetSkin(modeltable.skin)end

 ent:SetPos(pos)
ent:SetAngles(angle_zero)

ent:SetNoDraw(false)

end

function TOOL:Think()

if!IsValid(self.GhostEntity)||self.GhostEntity.model!=self:GetClientInfo("model")then

 local modeltable=list.GetEntry("BalloonModels",self:GetClientInfo("model"))
if!modeltable then self:ReleaseGhostEntity()return end

 self:MakeGhostEntity(modeltable.model,vector_origin,angle_zero)
if IsValid(self.GhostEntity)then self.GhostEntity.model=self:GetClientInfo("model")end

 end

 self:UpdateGhostBalloon(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.balloon.help")
CPanel:ToolPresets("balloon",ConVarsDefault)

CPanel:NumSlider("#tool.balloon.ropelength","balloon_ropelength",5,1000)

CPanel:NumSlider("#tool.balloon.force","balloon_force",-1000,2000)
CPanel:ControlHelp("#tool.balloon.force.help")

CPanel:ColorPicker("#tool.balloon.color","balloon_r","balloon_g","balloon_b")

CPanel:PropSelect("#tool.balloon.model","balloon_model",list.Get("BalloonModels"),0)

end

list.Set("BalloonModels","normal",{model="models/maxofs2d/balloon_classic.mdl",skin=0})
list.Set("BalloonModels","normal_skin1",{model="models/maxofs2d/balloon_classic.mdl",skin=1})
list.Set("BalloonModels","normal_skin2",{model="models/maxofs2d/balloon_classic.mdl",skin=2})
list.Set("BalloonModels","normal_skin3",{model="models/maxofs2d/balloon_classic.mdl",skin=3})

list.Set("BalloonModels","gman",{model="models/maxofs2d/balloon_gman.mdl",nocolor=true})
list.Set("BalloonModels","mossman",{model="models/maxofs2d/balloon_mossman.mdl",nocolor=true})

list.Set("BalloonModels","dog",{model="models/balloons/balloon_dog.mdl"})
list.Set("BalloonModels","heart",{model="models/balloons/balloon_classicheart.mdl"})
list.Set("BalloonModels","star",{model="models/balloons/balloon_star.mdl"})
