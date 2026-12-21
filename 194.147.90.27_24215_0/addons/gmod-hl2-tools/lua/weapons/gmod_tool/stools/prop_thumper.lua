-- oink.industries
-- lua source: addons/gmod-hl2-tools/lua/weapons/gmod_tool/stools/prop_thumper.lua

TOOL.Category="Half-Life 2"
TOOL.Name="#tool.prop_thumper"

TOOL.ClientConVar["model"]="models/props_combine/CombineThumper002.mdl"
TOOL.ClientConVar[ "dustscale"]="128"
TOOL.ClientConVar[ "activate"]="38"
TOOL.ClientConVar[ "deactivate"]="39"

cleanup.Register("prop_thumpers")






















































































function TOOL:LeftClick(trace)
if trace.HitSky||!trace.HitPos||trace.HitNormal.z<0.98 then return false end
 if IsValid(trace.Entity)&&(trace.Entity:GetClass()=="prop_thumper"||trace.Entity:IsPlayer()||trace.Entity:IsNPC())then return false end
 do return true end






















end

function TOOL:UpdateGhostEntity(ent,ply)
if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()

if!trace.Hit||trace.HitNormal.z<0.98||IsValid(trace.Entity)&&(trace.Entity:GetClass()=="prop_thumper"||trace.Entity:IsPlayer()||trace.Entity:IsNPC())then
 ent:SetNoDraw(true)
return
 end

 local ang=trace.HitNormal:Angle()
ang.pitch=ang.pitch - 270

 if trace.HitNormal.z>0.9999 then ang.y=ply:GetAngles().y+90 end

 local min=ent:OBBMins()
ent:SetPos(trace.HitPos - trace.HitNormal*min.z)

ent:SetAngles(ang)
ent:SetNoDraw(false)
end

function TOOL:Think()
if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=self:GetClientInfo("model")then
 self:MakeGhostEntity(self:GetClientInfo("model"),Vector(0,0,0),Angle(0,0,0))
end
 self:UpdateGhostEntity(self.GhostEntity,self:GetOwner())
end

list.Set("ThumperModels","models/props_combine/CombineThumper001a.mdl",{})
list.Set("ThumperModels","models/props_combine/CombineThumper002.mdl",{})



TOOL.Information={{name="left"}}

language.Add("tool.prop_thumper","Thumpers")
language.Add("tool.prop_thumper.name","Thumper Tool")
language.Add("tool.prop_thumper.desc","Spawn thumpers from Half-Life 2")
language.Add("tool.prop_thumper.left","Spawn a thumper")

language.Add("tool.prop_thumper.model","Thumper Model:")
language.Add("tool.prop_thumper.dustscale","Thumper dust size:")
language.Add("tool.prop_thumper.dustscale.help","The scale of dust produced when thumper hits ground.")
language.Add("tool.prop_thumper.activate","Activate Thumper")
language.Add("tool.prop_thumper.deactivate","Deactivate Thumper")

language.Add("Cleanup_prop_thumpers","Thumpers")
language.Add("Cleaned_prop_thumpers","Cleaned up all Thumpers")
language.Add("SBoxLimit_prop_thumpers","You've hit the Thumper limit!")
language.Add("Undone_prop_thumper","Thumper undone")

language.Add("max_prop_thumpers","Max Thumpers:")

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(panel)
panel:AddControl("ComboBox",{MenuButton=1,Folder="prop_thumper",Options={[ "#preset.default"]=ConVarsDefault},CVars=table.GetKeys(ConVarsDefault)})

panel:AddControl("PropSelect",{Label="#tool.prop_thumper.model",Height=1,ConVar="prop_thumper_model",Models=list.Get("ThumperModels")})
panel:AddControl("Numpad",{Label="#tool.prop_thumper.activate",Label2="#tool.prop_thumper.deactivate",Command="prop_thumper_activate",Command2="prop_thumper_deactivate"})
panel:AddControl("Slider",{Label="#tool.prop_thumper.dustscale",Min=64,Max=1024,Command="prop_thumper_dustscale",Help=true})
end
