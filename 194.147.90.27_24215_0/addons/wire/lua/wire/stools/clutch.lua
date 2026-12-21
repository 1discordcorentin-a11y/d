-- oink.industries
-- lua source: addons/wire/lua/wire/stools/clutch.lua
WireToolSetup.setCategory("Physics")
WireToolSetup.open("clutch","Clutch","gmod_wire_clutch",nil,"Clutchs")

do
 language.Add("Tool.wire_clutch.name","Clutch Tool (Wire)")
language.Add("Tool.wire_clutch.desc","Control rotational friction between props")
TOOL.Information={
{name="left_0",stage=0,text="Place/Select a clutch controller"},
{name="right_0",stage=0,text="Select an entity to apply the clutch to"},
{name="reload_0",stage=0,text="Remove clutch from entity/deselect controller"},
{name="right_1",stage=1,text="Right click on the second entity you want the clutch to apply to"},
}
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(8)






TOOL.ClientConVar[ "model"]="models/jaanus/wiretool/wiretool_siren.mdl"





local Send_Links





















 do
 local Linked_Ents={}
local Unique_Ents={}


local function Receive_links(um)
table.Empty(Linked_Ents)
local num_constraints=um:ReadShort()||0

 if num_constraints~=0 then
 for i=1,num_constraints do
 local Ent1=um:ReadEntity()
local Ent2=um:ReadEntity()
table.insert(Linked_Ents,{Ent1=Ent1,Ent2=Ent2})

Unique_Ents[Ent1]=true
 Unique_Ents[Ent2]=true
 end
 end
 end

 usermessage.Hook("wire_clutch_links",Receive_links)





local function InView(pos2D)
if pos2D.x>0&&pos2D.y>0&&pos2D.x<ScrW()&&pos2D.y<ScrH()then
 return true
 end
 return false
 end



 local function DrawBaseLine(pos,viewpos)
local dist=math.Clamp(viewpos:Distance(pos),50,5000)
local linelength=3000/ dist

 local pos2D=pos:ToScreen()
local pos1={x=pos2D.x+linelength,y=pos2D.y}
local pos2={x=pos2D.x - linelength,y=pos2D.y}

surface.DrawLine(pos1.x,pos1.y,pos2.x,pos2.y)
end



 local function DrawSelectCircle(pos,viewpos)
local pos2D=pos:ToScreen()

if InView(pos2D)then
 surface.DrawCircle(pos2D.x,pos2D.y,7,Color(255,100,100,255))
end
 end

 function TOOL:DrawHUD()
local DrawnEnts={}

local controller=self:GetWeapon():GetNWEntity("WireClutchController")
if!IsValid(controller)then return end


 local viewpos=LocalPlayer():GetViewModel():GetPos()
local controllerpos=controller:LocalToWorld(controller:OBBCenter())
DrawSelectCircle(controllerpos,viewpos)

local numconstraints_0=#Linked_Ents
 if numconstraints_0~=0 then

 surface.SetDrawColor(100,255,100,255)



for k,v in pairs(Linked_Ents)do
 local basepos
 local pos1,pos2

 local IsValid1=IsValid(v.Ent1)
local IsValid2=IsValid(v.Ent2)

if IsValid1 then pos1=v.Ent1:GetPos():ToScreen()end
 if IsValid2 then pos2=v.Ent2:GetPos():ToScreen()end

 if!IsValid1&&!IsValid2 then
 table.remove(Linked_Ents,k)
elseif v.Ent1:IsWorld()then
 basepos=v.Ent2:GetPos()+Vector(0,0,-30)
pos1=basepos:ToScreen()
elseif v.Ent2:IsWorld()then
 basepos=v.Ent1:GetPos()+Vector(0,0,-30)
pos2=basepos:ToScreen()
end

 if pos1&&pos2 then
 if InView(pos1)&&InView(pos2)then
 surface.DrawLine(pos1.x,pos1.y,pos2.x,pos2.y)

if!DrawnEnts[v.Ent1]&&IsValid1 then
 surface.DrawCircle(pos1.x,pos1.y,5,Color(100,255,100,255))
DrawnEnts[v.Ent1]=true
 end

 if!DrawnEnts[v.Ent2]&&IsValid2 then
 surface.DrawCircle(pos2.x,pos2.y,5,Color(100,255,100,255))
DrawnEnts[v.Ent2]=true
 end

 if basepos then
 DrawBaseLine(basepos,viewpos)
end
 end
 end
 end
 end
 end
end





























function TOOL:RightClick(trace)
do return true end



























































end








function TOOL:Reload(trace)
local stage=self:NumObjects()

if stage==1 then
 self:ClearObjects()
self:SetStage(0)
return


 elseif IsValid(self.controller)then
 if trace.Entity:IsWorld()then
 self:ClearObjects()
self:SetStage(0)
self.controller=nil

 else
 for k,v in pairs(self.controller.clutch_ballsockets)do
 if k.Ent1==trace.Entity||k.Ent2==trace.Entity then
 self.controller:RemoveClutch(k)
end
 end

 end


 self:SelectController(self.controller)
end

 return true
end

function TOOL:Holster()
self:ClearObjects()
self:SetStage(0)
self:ReleaseGhostEntity()
end

function TOOL.BuildCPanel(panel)
panel:AddControl("Header",{Text="#Tool.wire_clutch.name",Description="#Tool.wire_clutch.desc"})
WireDermaExts.ModelSelect(panel,"wire_clutch_model",list.Get("Wire_Misc_Tools_Models"),1)
end


 do return end
