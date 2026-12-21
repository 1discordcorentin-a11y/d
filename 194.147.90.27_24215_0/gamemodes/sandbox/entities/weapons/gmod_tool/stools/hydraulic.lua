-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/hydraulic.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.hydraulic.name"

TOOL.ClientConVar[ "group"]="37"
TOOL.ClientConVar[ "width"]="3"
TOOL.ClientConVar[ "addlength"]="100"
TOOL.ClientConVar[ "fixed"]="1"
TOOL.ClientConVar[ "speed"]="64"
TOOL.ClientConVar[ "toggle"]="1"
TOOL.ClientConVar[ "material"]="cable/rope"
TOOL.ClientConVar[ "color_r"]="255"
TOOL.ClientConVar[ "color_g"]="255"
TOOL.ClientConVar[ "color_b"]="255"

TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1,op=1},
{name="right",stage=0},
{name="reload"}
}

function TOOL:LeftClick(trace)

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return false end




 local iNum=self:NumObjects()

local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)
self:SetOperation(1)

if iNum>0 then

 do
 self:ClearObjects()
return true
 end






















































 else

 self:SetStage(iNum+1)

end

 return true

end

function TOOL:RightClick(trace)

if self:GetOperation()==1 then return false end




 local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

local ply=self:GetOwner()

local tr_new={}
tr_new.start=trace.HitPos
 tr_new.endpos=trace.HitPos+(trace.HitNormal*16384)
tr_new.filter={ply}
if IsValid(trace.Entity)then
 table.insert(tr_new.filter,trace.Entity)
end

 local tr=util.TraceLine(tr_new)
if!tr.Hit then
 self:ClearObjects()
return
 end


 if trace.HitWorld&&tr.HitWorld then
 self:ClearObjects()
return
 end

 if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then
 self:ClearObjects()
return
 end

 if IsValid(tr.Entity)&&tr.Entity:IsPlayer()then
 self:ClearObjects()
return
 end


 if!hook.Run("CanTool",ply,tr,"hydraulic",self,2)then
 self:ClearObjects()
return
 end

 local Phys2=tr.Entity:GetPhysicsObjectNum(tr.PhysicsBone)
self:SetObject(2,tr.Entity,tr.HitPos,Phys2,tr.PhysicsBone,tr.HitNormal)

do
 self:ClearObjects()
return true
 end


















































end

function TOOL:Reload(trace)

if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end



end

function TOOL:Holster()

self:ClearObjects()

end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.hydraulic.help")
CPanel:ToolPresets("hydraulic",ConVarsDefault)

CPanel:KeyBinder("#tool.hydraulic.controls","hydraulic_group")

CPanel:NumSlider("#tool.hydraulic.addlength","hydraulic_addlength",-1000,1000)
CPanel:ControlHelp("#tool.hydraulic.addlength.help")

CPanel:NumSlider("#tool.hydraulic.speed","hydraulic_speed",0,128)
CPanel:ControlHelp("#tool.hydraulic.speed.help")

CPanel:CheckBox("#tool.hydraulic.fixed","hydraulic_fixed")
CPanel:ControlHelp("#tool.hydraulic.fixed.help")

CPanel:CheckBox("#tool.toggle","hydraulic_toggle")
CPanel:ControlHelp("#tool.toggle.help")

CPanel:NumSlider("#tool.hydraulic.width","hydraulic_width",0,5)

CPanel:RopeSelect("hydraulic_material")

CPanel:ColorPicker("#tool.hydraulic.color","hydraulic_color_r","hydraulic_color_g","hydraulic_color_b")

end
