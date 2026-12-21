-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/rb655_easy_bonemerge.lua

TOOL.Category="Robotboy655"
TOOL.Name="#tool.rb655_easy_bonemerge.name"

TOOL.ClientConVar[ "noglow"]="0"






















































































































































































































function TOOL:GetSelectedEntity()
return self:GetWeapon():GetNWEntity("rb655_bonemerge_entity")
end

function TOOL:SetSelectedEntity(ent)



if!IsValid(ent)then ent=NULL end
 if IsValid(ent)&&ent:GetModel():StartWith("*")then ent=NULL end
 if IsValid(ent)&&ent:IsPlayer()&&ent!=self:GetOwner()then ent=NULL end

 if self:GetSelectedEntity()==ent then return end

 self:GetWeapon():SetNWEntity("rb655_bonemerge_entity",ent)
end

function TOOL:LeftClick(tr)
local ent=self:GetSelectedEntity()
if!IsValid(ent)||!IsValid(tr.Entity)||tr.Entity==ent||tr.Entity:IsPlayer()||tr.Entity:IsNPC()||tr.Entity:GetModel():StartWith("*")then return false end

 if IsValid(tr.Entity)&&tr.Entity:GetClass()=="prop_effect"then tr.Entity=tr.Entity.AttachedEntity end
 if!IsValid(ent)||!IsValid(tr.Entity)||tr.Entity==ent||tr.Entity:IsPlayer()||tr.Entity:IsNPC()||tr.Entity:GetModel():StartWith("*")then return false end

 do return true end









end

function TOOL:RightClick(tr)
local ent=!self:GetOwner():KeyDown(IN_USE)&&tr.Entity||self:GetOwner()


return true
end

function TOOL:Reload(tr)
local ent=!self:GetOwner():KeyDown(IN_USE)&&tr.Entity||self:GetOwner()
if!IsValid(ent)then return false end




 return true
end

function TOOL:MakeGhostEntity(model,pos,angle)

util.PrecacheModel(model)




if CLIENT&&game.SinglePlayer()then return end


 self:ReleaseGhostEntity()




do
 self.GhostEntity=ents.CreateClientProp(model)


end


 if!IsValid(self.GhostEntity)then
 self.GhostEntity=nil
 return
 end

 self.GhostEntity:SetModel(model)
self.GhostEntity:SetPos(pos)
self.GhostEntity:SetAngles(angle)
self.GhostEntity:Spawn()

self.GhostEntity:SetSolid(SOLID_VPHYSICS)
self.GhostEntity:SetMoveType(MOVETYPE_NONE)
self.GhostEntity:SetNotSolid(true)
self.GhostEntity:SetRenderMode(RENDERMODE_GLOW)
self.GhostEntity:SetColor(Color(255,255,255,128))

end

function TOOL:UpdateGhostEntity(ent,ply,tr)
local selectedEnt=self:GetSelectedEntity()
if IsValid(selectedEnt)&&selectedEnt:GetClass()=="prop_effect"then selectedEnt=selectedEnt.AttachedEntity end

 if!IsValid(ent)||!IsValid(selectedEnt)then return end

 local trEnt=tr.Entity

 if!IsValid(trEnt)||trEnt==selectedEnt then
 ent:SetNoDraw(true)
return
 end

 if trEnt:GetClass()=="prop_effect"then
 local attachedEntity=trEnt.AttachedEntity

 if!IsValid(trEnt.AttachedEntity)then
 local tab=ents.FindByClassAndParent("prop_dynamic",trEnt)
if tab&&IsValid(tab[ 1])then attachedEntity=tab[ 1]end
 end

 if IsValid(attachedEntity)then trEnt=attachedEntity end
 end

 if trEnt:GetNumBodyGroups()then
 for id=0,trEnt:GetNumBodyGroups()- 1 do ent:SetBodygroup(id,trEnt:GetBodygroup(id))end
 end

 local clr=trEnt:GetColor()
clr.a=clr.a/ 2
 ent:SetColor(clr)

ent:SetMaterial(trEnt:GetMaterial())
ent:SetSkin(trEnt:GetSkin()||0)
ent:SetModel(trEnt:GetModel())
ent:SetParent(selectedEnt,0)
ent:AddEffects(EF_BONEMERGE)
ent:SetNoDraw(false)

for i=0,ent:GetBoneCount()do
 if trEnt:GetManipulateBoneScale(i)!=ent:GetManipulateBoneScale(i)then ent:ManipulateBoneScale(i,trEnt:GetManipulateBoneScale(i))end
 if trEnt:GetManipulateBoneAngles(i)!=ent:GetManipulateBoneAngles(i)then ent:ManipulateBoneAngles(i,trEnt:GetManipulateBoneAngles(i))end
 if trEnt:GetManipulateBonePosition(i)!=ent:GetManipulateBonePosition(i)then ent:ManipulateBonePosition(i,trEnt:GetManipulateBonePosition(i))end
 if trEnt:GetManipulateBoneJiggle(i)!=ent:GetManipulateBoneJiggle(i)then ent:ManipulateBoneJiggle(i,trEnt:GetManipulateBoneJiggle(i))end
 end

 for i=0,31 do
 local mat=trEnt:GetSubMaterial(i)
if mat:len()>0 then
 ent:SetSubMaterial(i,mat)
end
 end
end

function TOOL:Think()
if!IsValid(self:GetSelectedEntity())then self:ReleaseGhostEntity()return end

 local tr=util.TraceLine({
start=self:GetOwner():GetShootPos(),
endpos=self:GetOwner():GetShootPos()+self:GetOwner():GetAimVector()*16000,
filter=self:GetOwner(),
mask=MASK_ALL,
})

if!IsValid(tr.Entity)||tr.Entity==self:GetSelectedEntity()||tr.Entity:IsPlayer()||tr.Entity:GetModel():StartWith("*")then
 self:ReleaseGhostEntity()
return
 end

 if IsValid(tr.Entity)&&!IsValid(self.GhostEntity)then
 self:MakeGhostEntity(tr.Entity:GetModel(),Vector(0,0,0),Angle(0,0,0))
end

 self:UpdateGhostEntity(self.GhostEntity,self:GetOwner(),tr)
end



TOOL.Information={
{name="left",stage=1},
{name="right"},
{name="right_use"},
{name="reload",stage=0},
{name="reload_use",stage=0},
}

language.Add("tool.rb655_easy_bonemerge.left","Attach a model to selected object")
language.Add("tool.rb655_easy_bonemerge.right","Select an object to attach model(s) to")
language.Add("tool.rb655_easy_bonemerge.reload","Remove all attached model(s) from an object")
language.Add("tool.rb655_easy_bonemerge.right_use","Select yourself")
language.Add("tool.rb655_easy_bonemerge.reload_use","Remove all attached model(s) from yourself")

language.Add("tool.rb655_easy_bonemerge.name","Easy Bonemerge Tool")
language.Add("tool.rb655_easy_bonemerge.desc","Attaches models to objects using bonemerging")

language.Add("tool.rb655_easy_bonemerge.infos",[[
What is bone merging?
Bone merging is essentially what it sounds like, you select a model and click on other models to merge their bones together.

For bone merging to work successfully, two models MUST have at least ONE bone with exactly the same name.

If two models do not meet this requirement, the model you are trying to attach will be placed into the center of coordinates of the selected model, which is usually in the visual center of the model or it's lowest point.

Once bonemerged, the bones of the target model(s) will be placed into the exact positions of the bones with same names on the selected model.

You cannot select which bones to attach objects to. Bonemerging features are defined by the model author(s) and cannot be changed without editing the model.

Selected model - The entity you select with right click
Target model(s) - The entities you left click to bone merge onto the selected model

Right click on buttons below for extra options.]])

language.Add("tool.rb655_easy_bonemerge.noshared","Warning!\nNo shared bones!\nThese 2 models are not bonemerge compatible!")
language.Add("tool.rb655_easy_bonemerge.backwards","Warning!\nSelected model has less bones than target model!\nYou are most likely trying to bonemerge backwards!")

language.Add("undone_Bonemerge","Undone Bonemerged Prop")

language.Add("tool.rb655_easy_bonemerge.noglow","Don't render glow/halo around models")
language.Add("tool.rb655_easy_bonemerge.selected_undo","Undo:")
language.Add("tool.rb655_easy_bonemerge.noent","No entity selected!")
language.Add("tool.rb655_easy_bonemerge.nomodels","No attached models!")
language.Add("tool.rb655_easy_bonemerge.undo.tooltip","Remove this attached model from selected entity.\n\nRight click for more options.")

function TOOL:GetStage()
if IsValid(self:GetSelectedEntity())then return 1 end
 return 0
end

local function CountBonemergedChildren(ent)
local counter=0
 for k,v in pairs(ent:GetChildren())do
 if!IsValid(v)||v:GetClass()!="ent_bonemerged"then continue end

 counter=counter+1
 end
 return counter
end

local function UndoThisBonemerge(ent)
net.Start("rb655_bm_undo")
net.WriteEntity(ent)
net.SendToServer()
end

local function ApplyToolToBonemerge(ent,tool)
net.Start("rb655_bm_apply_tool")
net.WriteEntity(ent)
net.WriteString(tool)
net.SendToServer()
end

function TOOL.BuildCPanel(panel)

panel:Help("#tool.rb655_easy_bonemerge.infos")

panel:AddControl("Checkbox",{Label="#tool.rb655_easy_bonemerge.noglow",Command="rb655_easy_bonemerge_noglow"})

local pnl=vgui.Create("DPanel",panel)
pnl:Dock(TOP)
pnl:DockMargin(10,10,10,10)
pnl.Think=function(s)
local toolgun=LocalPlayer()
if!IsValid(toolgun)||!toolgun.GetTool then return end
 toolgun=toolgun:GetTool("rb655_easy_bonemerge")
if!istable(toolgun)then return end

 local ent=toolgun:GetSelectedEntity()
if IsValid(ent)&&ent:GetClass()=="prop_effect"then ent=ent.AttachedEntity end
 if!IsValid(ent)&&s.LastSelectedEntity!=nil then
 s.LastSelectedEntity=nil
 s:Rebuild()
elseif IsValid(ent)&&(s.LastSelectedEntity==nil||s.LastSelectedEntity!=ent||(s.LastChildrenNum||0)!=CountBonemergedChildren(ent))then
 s.LastSelectedEntity=ent
 s.LastChildrenNum=CountBonemergedChildren(ent)
s:Rebuild()
end
 end
 pnl.Rebuild=function(s)
for k,v in pairs(s:GetChildren())do v:Remove()end

 if!IsValid(s.LastSelectedEntity)then
 local txt=s:Add("DLabel")
txt:SetText("#tool.rb655_easy_bonemerge.noent")
txt:Dock(TOP)
txt:SetDark(true)
txt:DockMargin(10,10,10,10)

s:SetTall(40)
return
 end

 local height=0
 for k,v in pairs(s.LastSelectedEntity:GetChildren())do
 if!IsValid(v)||v:GetClass()!="ent_bonemerged"then continue end

 local btn=s:Add("DButton")
btn:SetText("Undo ".. v:GetModel():sub(8).. "#".. v:EntIndex())
btn:Dock(TOP)
btn:SetTooltip("#tool.rb655_easy_bonemerge.undo.tooltip")
btn:DockMargin(5,5,5,0)
btn.bonemergeButton=true
 btn.ent=v
 btn.DoClick=function(t)
UndoThisBonemerge(t.ent)
end
 btn.DoRightClick=function(t)
local menu=DermaMenu()
menu:AddOption("Open bonemerged model in Face Poser",function()ApplyToolToBonemerge(t.ent,"faceposer")end)
menu:AddOption("Open bonemerged model in Eye Poser",function()ApplyToolToBonemerge(t.ent,"eyeposer")end)
if LocalPlayer():GetTool("rb655_easy_bodygroup")then
 menu:AddOption("Open bonemerged model in Easy Bodygroup Tool",function()ApplyToolToBonemerge(t.ent,"rb655_easy_bodygroup")end)
end











 menu:Open()
end

 height=height+btn:GetTall()+5
 end

 if height>0 then
 s:SetTall(height+5)
else
 local txt=s:Add("DLabel")
txt:SetText("#tool.rb655_easy_bonemerge.nomodels")
txt:Dock(TOP)
txt:SetDark(true)
txt:DockMargin(10,10,10,10)
s:SetTall(40)
end
 end
 pnl:Rebuild()

end

local color_red=Color(255,0,0)

hook.Add("PreDrawHalos","rb655_bonemerge_highlight",function()
local hovered=vgui.GetHoveredPanel()
if!IsValid(hovered)||!hovered.bonemergeButton||!IsValid(hovered.ent)then return end

 halo.Add({hovered.ent},color_red,1,1,10,true,true)
end)





surface.CreateFont("rb655_easy_bonemerge_font",{
size=ScreenScale(8),
font="Roboto"
})

local function boxText(text,_x,_y)
surface.SetFont("rb655_easy_bonemerge_font")

local t=string.Explode("\n",language.GetPhrase(text))

local w,h=0,0
 for id,txt in pairs(t)do
 local tW,tH=surface.GetTextSize(txt)
w=math.max(w,tW)
h=math.max(h,h+tH)
end
 local x,y=_x - w/ 2,_y
 draw.RoundedBox(0,x - 5,y,w+10,h+10,Color(0,0,0,128))

for id,txt in pairs(t)do
 local _tW,tH=surface.GetTextSize(txt)

draw.SimpleText(txt,"rb655_easy_bonemerge_font",_x,_y+(id - 1)*tH+5,color_white,1,0)
end
end

local crossmat=Material("icon16/cross.png")
function TOOL:DrawHUD()
local ent=self:GetSelectedEntity()
if IsValid(ent)&&ent:GetClass()=="prop_effect"then ent=ent.AttachedEntity end

 if!IsValid(ent)then return end

 if!tobool(self:GetClientNumber("noglow"))then
 local t={ent}
if ent.GetActiveWeapon then table.insert(t,ent:GetActiveWeapon())end
 halo.Add(t,HSVToColor((CurTime()*3)%360,math.abs(math.sin(CurTime()/ 2)),1),2,2,1)
end



 local hasBones=false
 local target=util.TraceLine({
start=LocalPlayer():GetShootPos(),
endpos=LocalPlayer():GetShootPos()+LocalPlayer():GetAimVector()*16000,
filter=LocalPlayer(),
mask=MASK_ALL,
}).Entity

 if!IsValid(target)then return end











 if target:GetClass()=="prop_effect"then target=target.AttachedEntity end

 if!IsValid(target)then return end
 if target:GetModel():StartWith("*")then return end

 local bones={}
for id=0,ent:GetBoneCount()- 1 do table.insert(bones,ent:GetBoneName(id))end

 if target:GetBoneCount()then
 for id=0,target:GetBoneCount()- 1 do
 if table.HasValue(bones,target:GetBoneName(id))&&target:GetBoneName(id)!="__INVALIDBONE__"then
 hasBones=true
 break
 end
 end
 end

 if!hasBones then
 boxText("tool.rb655_easy_bonemerge.noshared",ScrW()/ 2,ScrH()/ 2+32)

local size=32
 surface.SetDrawColor(color_white)
surface.SetMaterial(crossmat)
surface.DrawTexturedRect(ScrW()/ 2 - size/ 2,ScrH()/ 2 - size/ 2,size,size)
end

 if hasBones&&ent:GetBoneCount()<target:GetBoneCount()&&target!=ent then
 boxText("tool.rb655_easy_bonemerge.backwards",ScrW()/ 2,ScrH()/ 2+100)
end
end
