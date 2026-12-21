-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/lamp.lua

TOOL.Category="Construction"
TOOL.Name="#tool.lamp.name"

TOOL.ClientConVar[ "r"]="255"
TOOL.ClientConVar[ "g"]="255"
TOOL.ClientConVar[ "b"]="255"
TOOL.ClientConVar[ "key"]="37"
TOOL.ClientConVar[ "fov"]="90"
TOOL.ClientConVar[ "distance"]="1024"
TOOL.ClientConVar[ "brightness"]="4"
TOOL.ClientConVar[ "texture"]="effects/flashlight001"
TOOL.ClientConVar[ "model"]="models/lamps/torch.mdl"
TOOL.ClientConVar[ "toggle"]="1"

TOOL.Information={
{name="left"},
{name="right"},
}

cleanup.Register("lamps")

local function IsValidLampModel(model)
for mdl,_ in pairs(list.Get("LampModels"))do
 if mdl:lower()==model:lower()then return true end
 end
 return false
end

function TOOL:LeftClick(trace)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end
 do return true end



































































end

function TOOL:RightClick(trace)

if!IsValid(trace.Entity)||trace.Entity:GetClass()!="gmod_lamp"then return false end
 do return true end






















end







































































function TOOL:UpdateGhostLamp(ent,ply)

if!IsValid(ent)then return end

 local trace=ply:GetEyeTrace()
if!trace.Hit||IsValid(trace.Entity)&&(trace.Entity:IsPlayer()||trace.Entity:GetClass()=="gmod_lamp")then

 ent:SetNoDraw(true)
return

 end

 local CurPos=ent:GetPos()
local NearestPoint=ent:NearestPoint(CurPos -(trace.HitNormal*512))
local LampOffset=CurPos - NearestPoint

 ent:SetPos(trace.HitPos+LampOffset)

ent:SetNoDraw(false)

end

function TOOL:Think()

local mdl=self:GetClientInfo("model")
if!IsValidLampModel(mdl)then self:ReleaseGhostEntity()return end

 if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()!=mdl:lower()then
 self:MakeGhostEntity(mdl,vector_origin,angle_zero)
end

 self:UpdateGhostLamp(self.GhostEntity,self:GetOwner())

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.lamp.desc")
CPanel:ToolPresets("lamp",ConVarsDefault)

CPanel:KeyBinder("#tool.lamp.key","lamp_key")

CPanel:NumSlider("#tool.lamp.fov","lamp_fov",10,170)
CPanel:NumSlider("#tool.lamp.distance","lamp_distance",64,2048)
CPanel:NumSlider("#tool.lamp.brightness","lamp_brightness",0,8)

CPanel:CheckBox("#tool.lamp.toggle","lamp_toggle")

CPanel:ColorPicker("#tool.lamp.color","lamp_r","lamp_g","lamp_b")

local MatSelect=CPanel:MatSelect("lamp_texture",nil,false,0.33,0.33)
MatSelect.Height=4
 for k,v in pairs(list.Get("LampTextures"))do
 MatSelect:AddMaterial(v.Name||k,k)
end

 CPanel:PropSelect("#tool.lamp.model","lamp_model",list.Get("LampModels"),0)

end

list.Set("LampTextures","effects/flashlight001",{Name="#lamptexture.default"})
list.Set("LampTextures","effects/flashlight/slit",{Name="#lamptexture.slit"})
list.Set("LampTextures","effects/flashlight/circles",{Name="#lamptexture.circles"})
list.Set("LampTextures","effects/flashlight/window",{Name="#lamptexture.window"})
list.Set("LampTextures","effects/flashlight/logo",{Name="#lamptexture.logo"})
list.Set("LampTextures","effects/flashlight/gradient",{Name="#lamptexture.gradient"})
list.Set("LampTextures","effects/flashlight/bars",{Name="#lamptexture.bars"})
list.Set("LampTextures","effects/flashlight/tech",{Name="#lamptexture.techdemo"})
list.Set("LampTextures","effects/flashlight/soft",{Name="#lamptexture.soft"})
list.Set("LampTextures","effects/flashlight/hard",{Name="#lamptexture.hard"})
list.Set("LampTextures","effects/flashlight/caustics",{Name="#lamptexture.caustics"})
list.Set("LampTextures","effects/flashlight/square",{Name="#lamptexture.square"})
list.Set("LampTextures","effects/flashlight/camera",{Name="#lamptexture.camera"})
list.Set("LampTextures","effects/flashlight/view",{Name="#lamptexture.view"})

list.Set("LampModels","models/lamps/torch.mdl",{})
list.Set("LampModels","models/maxofs2d/lamp_flashlight.mdl",{Offset=Vector(8.5,0,0)})
list.Set("LampModels","models/maxofs2d/lamp_projector.mdl",{Offset=Vector(8.5,0,0)})
list.Set("LampModels","models/props_wasteland/light_spotlight01_lamp.mdl",{Offset=Vector(9,0,4),Skin=1,Scale=3})
list.Set("LampModels","models/props_wasteland/light_spotlight02_lamp.mdl",{Offset=Vector(5.5,0,0),Skin=1})
list.Set("LampModels","models/props_c17/light_decklight01_off.mdl",{Offset=Vector(3,0,0),Skin=1,Scale=3})
list.Set("LampModels","models/props_wasteland/prison_lamp001c.mdl",{Offset=Vector(0,0,-5),Angle=Angle(90,0,0)})
