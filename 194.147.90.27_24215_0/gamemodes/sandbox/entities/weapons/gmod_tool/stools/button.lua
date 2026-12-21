-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/button.lua

TOOL.Category="Construction"
TOOL.Name="#tool.button.name"

TOOL.ClientConVar[ "model"]="models/maxofs2d/button_05.mdl"
TOOL.ClientConVar[ "keygroup"]="37"
TOOL.ClientConVar[ "description"]=""
TOOL.ClientConVar[ "toggle"]="1"

TOOL.Information={
{name="left"},
{name="right"}
}

cleanup.Register("buttons")

local function IsValidButtonModel(model)
for mdl,_ in pairs(list.Get("ButtonModels"))do
 if mdl:lower()==model:lower()then return true end
 end
 return false
end

function TOOL:RightClick(trace,worldweld)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end

 do return true end

















































end

function TOOL:LeftClick(trace)

return self:RightClick(trace,true)

end



















































function TOOL:UpdateGhostButton(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:GetClass()=="gmod_button"||trace.Entity:IsPlayer())then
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
if!IsValidButtonModel(mdl)then self:ReleaseGhostEntity()return end

 if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=mdl:lower()then
 self:MakeGhostEntity(mdl,vector_origin,angle_zero)
end

 self:UpdateGhostButton(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.button.desc")
CPanel:ToolPresets("button",ConVarsDefault)

CPanel:KeyBinder("#tool.button.key","button_keygroup")

CPanel:TextEntry("#tool.button.text","button_description")

CPanel:CheckBox("#tool.button.toggle","button_toggle")
CPanel:ControlHelp("#tool.button.toggle.help")

CPanel:PropSelect("#tool.button.model","button_model",list.Get("ButtonModels"),0)

end

list.Set("ButtonModels","models/maxofs2d/button_01.mdl",{})
list.Set("ButtonModels","models/maxofs2d/button_02.mdl",{})
list.Set("ButtonModels","models/maxofs2d/button_03.mdl",{})
list.Set("ButtonModels","models/maxofs2d/button_04.mdl",{})
list.Set("ButtonModels","models/maxofs2d/button_05.mdl",{})
list.Set("ButtonModels","models/maxofs2d/button_06.mdl",{})
list.Set("ButtonModels","models/maxofs2d/button_slider.mdl",{})
