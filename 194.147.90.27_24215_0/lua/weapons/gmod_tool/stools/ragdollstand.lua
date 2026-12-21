-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ragdollstand.lua

TOOL.Category="Poser"
TOOL.Name="Stand Pose"
TOOL.Command=nil
TOOL.ConfigName=nil

TOOL.ClientConVar["use_bbox"]=0

function TOOL:LeftClick(tr)
if self:GetStage()==0 then

 if!IsValid(tr.Entity)then return false end
 if tr.Entity:GetClass()!="prop_ragdoll"then return false end

 do return true end



 else

 local rag=self.SelectedEnt
 if!IsValid(rag)then
 self:SetStage(0)
return true
 end

 local hpos=tr.HitPos
 local ent=ents.Create("prop_dynamic")
ent:SetModel(rag:GetModel())
ent:SetPos(hpos)
local min=ent:WorldSpaceAABB()
local diff=hpos.z - min.z
 if self:GetClientNumber("use_bbox")==1 then
 ent:SetPos(hpos+Vector(0,0,diff))
end
 local angle=(hpos - self:GetOwner():GetPos()):Angle()
ent:SetAngles(Angle(0,angle.y - 180,0))
ent:Spawn()

do return true end































 end
end

function TOOL:RightClick(tr)
if self:GetStage()==1 then
 self:SetStage(0)
return true
 end
 return false
end

 do

language.Add("tool.ragdollstand.name","Stand Pose")
language.Add("tool.ragdollstand.desc","Position ragdolls in a standing pose.")
language.Add("tool.ragdollstand.0","Left Click to select a ragdoll.")
language.Add("tool.ragdollstand.1","Now click on a position where you want the ragdoll to stand or Right Click to cancel.")

function TOOL.BuildCPanel(CPanel)
local CB=vgui.Create("DCheckBoxLabel",CPanel)
CB:SetText("Use Bounding Box")
CB:SetConVar("ragdollstand_use_bbox")
CB:SetDark(true)
CPanel:AddItem(CB)
end

end
