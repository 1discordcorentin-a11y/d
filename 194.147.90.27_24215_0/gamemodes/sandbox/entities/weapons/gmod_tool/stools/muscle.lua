-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/muscle.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.muscle.name"

TOOL.ClientConVar[ "group"]="37"
TOOL.ClientConVar[ "width"]="2"
TOOL.ClientConVar[ "addlength"]="100"
TOOL.ClientConVar[ "fixed"]="1"
TOOL.ClientConVar[ "period"]="1"
TOOL.ClientConVar[ "material"]="cable/rope"
TOOL.ClientConVar[ "starton"]="0"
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

if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return end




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
return false
 end


 if trace.HitWorld&&tr.HitWorld then
 self:ClearObjects()
return false
 end

 if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then
 self:ClearObjects()
return false
 end
 if IsValid(tr.Entity)&&tr.Entity:IsPlayer()then
 self:ClearObjects()
return false
 end


 if!hook.Run("CanTool",ply,tr,"muscle",self,2)then
 self:ClearObjects()
return false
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

CPanel:Help("#tool.muscle.help")
CPanel:ToolPresets("muscle",ConVarsDefault)

CPanel:KeyBinder("#tool.muscle.numpad","muscle_group")

CPanel:NumSlider("#tool.muscle.length","muscle_addlength",-1000,1000)
CPanel:ControlHelp("#tool.muscle.length.help")

CPanel:NumSlider("#tool.muscle.period","muscle_period",0,10)
CPanel:ControlHelp("#tool.muscle.period.help")

CPanel:CheckBox("#tool.muscle.fixed","muscle_fixed")
CPanel:ControlHelp("#tool.muscle.fixed.help")

CPanel:CheckBox("#tool.muscle.starton","muscle_starton")
CPanel:ControlHelp("#tool.muscle.starton.help")

CPanel:NumSlider("#tool.muscle.width","muscle_width",0,5)

CPanel:RopeSelect("muscle_material")

CPanel:ColorPicker("#tool.muscle.color","muscle_color_r","muscle_color_g","muscle_color_b")

end
