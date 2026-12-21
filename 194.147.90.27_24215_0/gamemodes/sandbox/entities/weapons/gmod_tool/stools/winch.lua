-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/winch.lua

TOOL.Category="Constraints"
TOOL.Name="#tool.winch.name"

TOOL.ClientConVar[ "rope_material"]="cable/rope"
TOOL.ClientConVar[ "rope_width"]="3"
TOOL.ClientConVar[ "fwd_speed"]="64"
TOOL.ClientConVar[ "bwd_speed"]="64"
TOOL.ClientConVar[ "fwd_group"]="44"
TOOL.ClientConVar[ "bwd_group"]="41"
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


 if!hook.Run("CanTool",ply,tr,"winch",self,2)then
 self:ClearObjects()
return false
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

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.winch.help")
CPanel:ToolPresets("winch",ConVarsDefault)

CPanel:KeyBinder("#tool.winch.forward","winch_fwd_group","#tool.winch.backward","winch_bwd_group")

CPanel:NumSlider("#tool.winch.fspeed","winch_fwd_speed",0,1000)
CPanel:ControlHelp("#tool.winch.fspeed.help")

CPanel:NumSlider("#tool.winch.bspeed","winch_bwd_speed",0,1000)
CPanel:ControlHelp("#tool.winch.bspeed.help")

CPanel:NumSlider("#tool.winch.width","winch_rope_width",0,10)

CPanel:RopeSelect("winch_rope_material")

CPanel:ColorPicker("#tool.winch.color","winch_color_r","winch_color_g","winch_color_b")

end
