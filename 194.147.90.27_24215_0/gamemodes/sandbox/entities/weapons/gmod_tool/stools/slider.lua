-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/slider.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.slider.name"

TOOL.ClientConVar[ "width"]="1.5"
TOOL.ClientConVar[ "material"]="cable/cable"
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

local tr_new={}
tr_new.start=trace.HitPos
 tr_new.endpos=trace.HitPos+(trace.HitNormal*16384)
tr_new.filter={self:GetOwner()}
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


 if!hook.Run("CanTool",self:GetOwner(),tr,"slider",self,2)then
 self:ClearObjects()
return
 end

 local Phys2=tr.Entity:GetPhysicsObjectNum(tr.PhysicsBone)
self:SetObject(2,tr.Entity,tr.HitPos,Phys2,tr.PhysicsBone,trace.HitNormal)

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

CPanel:Help("#tool.slider.help")
CPanel:ToolPresets("slider",ConVarsDefault)

CPanel:NumSlider("#tool.slider.width","slider_width",0,10)

CPanel:RopeSelect("slider_material")

CPanel:ColorPicker("#tool.slider.color","slider_color_r","slider_color_g","slider_color_b")

end
