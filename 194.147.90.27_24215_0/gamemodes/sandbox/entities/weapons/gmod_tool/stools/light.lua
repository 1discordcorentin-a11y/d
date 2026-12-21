-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/light.lua

TOOL.Category="Construction"
TOOL.Name="#tool.light.name"

TOOL.ClientConVar[ "ropelength"]="64"
TOOL.ClientConVar[ "ropematerial"]="cable/rope"
TOOL.ClientConVar[ "r"]="255"
TOOL.ClientConVar[ "g"]="255"
TOOL.ClientConVar[ "b"]="255"
TOOL.ClientConVar[ "brightness"]="2"
TOOL.ClientConVar[ "size"]="256"
TOOL.ClientConVar[ "key"]="37"
TOOL.ClientConVar[ "toggle"]="1"

TOOL.Information={
{name="left"},
{name="right"}
}

cleanup.Register("lights")

function TOOL:LeftClick(trace,attach)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end
 do return true end





















































































end

function TOOL:RightClick(trace)

return self:LeftClick(trace,false)

end




































































function TOOL:UpdateGhostLight(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:IsPlayer()||trace.Entity:GetClass()=="gmod_light")then

 ent:SetNoDraw(true)
return

 end

 ent:SetPos(trace.HitPos+trace.HitNormal*8)
ent:SetAngles(trace.HitNormal:Angle()- Angle(90,0,0))

ent:SetNoDraw(false)

end

function TOOL:Think()

if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!="models/maxofs2d/light_tubular.mdl"then
 self:MakeGhostEntity("models/maxofs2d/light_tubular.mdl",vector_origin,angle_zero)
end

 self:UpdateGhostLight(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.light.desc")
CPanel:ToolPresets("light",ConVarsDefault)

CPanel:KeyBinder("#tool.light.key","light_key")

CPanel:NumSlider("#tool.light.ropelength","light_ropelength",0,256)
CPanel:NumSlider("#tool.light.brightness","light_brightness",-6,6,0)
CPanel:NumSlider("#tool.light.size","light_size",0,1024)

CPanel:CheckBox("#tool.light.toggle","light_toggle")

CPanel:ColorPicker("#tool.light.color","light_r","light_g","light_b")

end
