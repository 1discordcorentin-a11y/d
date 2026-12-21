-- oink.industries
-- lua source: addons/wire/lua/wire/stools/latch.lua
WireToolSetup.setCategory("Physics/Constraints")
WireToolSetup.open("latch","Weld/Constraint Latch","gmod_wire_latch",nil,"Constraint Latches")

TOOL.ClientConVar[ "model"]="models/jaanus/wiretool/wiretool_siren.mdl"

do
 language.Add("Tool.wire_latch.name","Latch Tool (Wire)")
language.Add("Tool.wire_latch.desc","Makes a controllable latch")
TOOL.Information={
{name="left_0",stage=0,text="Choose the first entity to be latched"},
{name="left_1",stage=1,text="Choose the second entity to be latched"},
{name="reload_1",stage=1,text="Cancel"},
{name="left_2",stage=2,text="Place the controller"},
{name="reload_2",stage=2,text="Cancel"},
}
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(15)

function TOOL:LeftClick(trace)
if trace.Entity:IsValid()&&trace.Entity:IsPlayer()then return end




 local iNum=self:NumObjects()

local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

if iNum>1 then
 do
 self:ClearObjects()
return true
 end



























 elseif iNum==1 then
 do
 return true
 end















 else
 self:SetStage(iNum+1)

end

 return true
end

function TOOL:Reload(trace)
if IsValid(self.Constraint)then
 self.Constraint:Remove()
end

 self.Constraint=nil
 self:ClearObjects()
self:SetStage(0)
end

function TOOL.BuildCPanel(panel)
panel:AddControl("Header",{Text="#Tool.wire_latch.name",Description="#Tool.wire_latch.desc"})
WireDermaExts.ModelSelect(panel,"wire_latch_model",list.Get("Wire_Misc_Tools_Models"),1)
end
