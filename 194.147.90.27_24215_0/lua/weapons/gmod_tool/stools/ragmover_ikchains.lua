-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ragmover_ikchains.lua

TOOL.Name="#tool.ragmover_ikchains.name2"
TOOL.Category="Poser"
TOOL.Command=nil
TOOL.ConfigName=""

TOOL.ClientConVar["type"]=1

local ikchains_iktypes={
"tool.ragmover_ikchains.ik1",
"tool.ragmover_ikchains.ik2",
"tool.ragmover_ikchains.ik3",
"tool.ragmover_ikchains.ik4",
"tool.ragmover_ikchains.ik5",
"tool.ragmover_ikchains.ik6",
"tool.ragmover_ikchains.ik7",
"tool.ragmover_ikchains.ik8",
"tool.ragmover_ikchains.ik9",
"tool.ragmover_ikchains.ik10"
}

local BAD_ORDER=0
local SAME_BONE=1
local SUCCESS=2
local CHAIN_CLEARED=3
local ENT_SELECTED=4
local SAVE_SUCCESS=5
local SAVE_FAIL=6
local LOAD_SUCCESS=7

local RGM_IK_DUPE_KEY="Ragdoll Mover IK Dupe Data"

local function PrettifyMDLName(name)
local tablething=string.Explode("/",name)
name=tablething[#tablething]
name=string.sub(name,1,-5)
return name
end

local function rgmCanTool(ent,pl)
local cantool

 if CPPI&&ent.CPPICanTool then
 cantool=ent:CPPICanTool(pl,"ragmover_ikchains")
else
 cantool=true
 end

 return cantool
end

local function rgmSendNotif(message,pl)
net.Start("RAGDOLLMOVER_IK")
net.WriteUInt(1,3)
net.WriteUInt(message,5)
net.Send(pl)
end

local function rgmSendBone(ent,physbone,pl)
net.Start("RAGDOLLMOVER_IK")
net.WriteUInt(3,3)
net.WriteEntity(ent)
net.WriteUInt(ent:TranslatePhysBoneToBone(physbone),10)
net.Send(pl)
end

local function rgmCallReset(pl)
net.Start("RAGDOLLMOVER_IK")
net.WriteUInt(4,3)
net.Send(pl)
end

local function rgmSendPhysBones(ent)
local num=ent:GetPhysicsObjectCount()

net.WriteUInt(num,6)

for i=0,num - 1 do
 net.WriteUInt(ent:TranslatePhysBoneToBone(i),10)

local parent=rgm.GetPhysBoneParent(ent,i)
parent=parent&&ent:TranslatePhysBoneToBone(parent)||1023
 net.WriteUInt(parent,10)
end
end

local function rgmReceivePhysBones()
local bones={}
local num=net.ReadUInt(6)

for i=0,num - 1 do
 bones[net.ReadUInt(10)]=net.ReadUInt(10)
end

 return bones
end

local function rgmSendEnt(ent,pl)
net.Start("RAGDOLLMOVER_IK")
net.WriteUInt(5,3)
net.WriteEntity(ent)
net.Send(pl)
end

local function RecursionBoneFind(ent,startbone,lookfor)
local nextbone=rgm.GetPhysBoneParent(ent,startbone)
if!nextbone then return false end

 if nextbone==lookfor then return true end
 return RecursionBoneFind(ent,nextbone,lookfor)
end

local function RecursionPropFind(startent,lookfor)
local nextent=startent.rgmPRparent
 if!nextent then return false end

 nextent=startent.rgmPRidtoent[nextent]
if nextent==lookfor then return true end
 return RecursionPropFind(nextent,lookfor)
end























































































































function TOOL:LeftClick(tr)
local ent=tr.Entity
 if!IsValid(ent)||!rgmCanTool(ent,self:GetOwner())||(ent:GetClass()~="prop_ragdoll"&&!ent.rgmPRenttoid)||!tr.PhysicsBone then return false end
 local stage=self:GetStage()

if stage==0 then
 self.IsPropRagdoll=ent.rgmPRenttoid&&true||false
 self.SelectedHipEnt=ent
 self.SelectedHip=tr.PhysicsBone
 self.SelectedKneeEnt=nil
 self.SelectedKnee=nil





 self:SetStage(1)
return true
 elseif stage==1 then
 if ent~=self.SelectedHipEnt&&(!ent.rgmPRenttoid||!ent.rgmPRenttoid[self.SelectedHipEnt])then return false end
 if(!self.IsPropRagdoll&&self.SelectedHip==tr.PhysicsBone)||(self.IsPropRagdoll&&self.SelectedHipEnt==ent)then

 return false
 end

 self.SelectedKneeEnt=ent
 self.SelectedKnee=tr.PhysicsBone





 self:SetStage(2)
return true
 else
 if ent~=self.SelectedHipEnt&&(!ent.rgmPRenttoid||!ent.rgmPRenttoid[self.SelectedHipEnt])then return false end
 if(!self.IsPropRagdoll&&(self.SelectedHip==tr.PhysicsBone||self.SelectedKnee==tr.PhysicsBone))||(self.IsPropRagdoll&&(self.SelectedHipEnt==ent||self.SelectedKneeEnt==ent))then

 return false
 end

 if!self.IsPropRagdoll&&RecursionBoneFind(self.SelectedHipEnt,tr.PhysicsBone,self.SelectedKnee)&&RecursionBoneFind(self.SelectedHipEnt,self.SelectedKnee,self.SelectedHip)then
 if!ent.rgmIKChains then ent.rgmIKChains={}end
 local Type=self:GetClientNumber("type",1)
ent.rgmIKChains[Type]={hip=self.SelectedHip,knee=self.SelectedKnee,foot=tr.PhysicsBone,type=Type}

self:SetStage(0)
self.SelectedHipEnt=nil
 self.SelectedHip=nil
 self.SelectedKneeEnt=nil
 self.SelectedKnee=nil








 return true
 elseif self.IsPropRagdoll&&RecursionPropFind(ent,self.SelectedKneeEnt)&&RecursionPropFind(self.SelectedKneeEnt,self.SelectedHipEnt)then
 local Type=self:GetClientNumber("type",1)
local IKTable={hip=ent.rgmPRenttoid[self.SelectedHipEnt],knee=ent.rgmPRenttoid[self.SelectedKneeEnt],foot=ent.rgmPRenttoid[ent],type=Type}
for id,ent in pairs(ent.rgmPRidtoent)do
 if!ent.rgmIKChains then ent.rgmIKChains={}end
 ent.rgmIKChains[Type]=IKTable




 end

 self:SetStage(0)
self.SelectedHipEnt=nil
 self.SelectedHip=nil
 self.SelectedKneeEnt=nil
 self.SelectedKnee=nil






 return true
 else





 self:SetStage(0)
self.SelectedHipEnt=nil
 self.SelectedHip=nil
 self.SelectedKnee=nil
 self.SelectedKnee=nil
 return false
 end
 end
 return false
end

function TOOL:RightClick(tr)
local ent=tr.Entity

 if!rgmCanTool(ent,self:GetOwner())then return end

 if ent:GetClass()=="prop_ragdoll"||(ent:GetClass()=="prop_physics"&&ent.rgmPRidtoent)then








 return true
 end

 return false
end

function TOOL:Reload(tr)
if self:GetStage()==0 then
 local Type=self:GetClientNumber("type",1)
local ent=tr.Entity
 if ent.rgmIKChains&&ent.rgmIKChains[Type]then




 if ent.rgmPRenttoid then
 for ent,_ in pairs(ent.rgmPRenttoid)do
 ent.rgmIKChains[Type]=nil




 end
 else
 ent.rgmIKChains[Type]=nil




 end
 end
 return true
 else

 self:SetStage(0)
self.SelectedHip=nil
 self.SelectedKnee=nil
 end
 return false
end


























 do

local IK_DIR="rgmik"

local SelectedEntName="none"
local SelectedEnt=nil
local ChainSavePanel=nil

local RGM_NOTIFY={
[BAD_ORDER]=true,
[SAME_BONE]=true,
[SUCCESS]=false,
[CHAIN_CLEARED]=false,
[ENT_SELECTED]=false,
[SAVE_SUCCESS]=false,
[SAVE_FAIL]=true,
[LOAD_SUCCESS]=false
}

local function ChainSaver(cpanel)
local main=vgui.Create("DPanel")
main:SetTall(45)

main.selector=vgui.Create("DComboBox",main)

if!file.Exists(IK_DIR,"DATA")then file.CreateDir(IK_DIR)end
 local files=file.Find(IK_DIR .. "/*.txt","DATA")
for k,file in ipairs(files)do
 main.selector:AddChoice(string.sub(file,1,-5))
end

 main.save=vgui.Create("DButton",main)
main.save:SetText("#tool.ragmover_ikchains.save")
main.save.DoClick=function()
net.Start("RAGDOLLMOVER_IK")
net.WriteUInt(0,1)
net.SendToServer()
end

 main.load=vgui.Create("DButton",main)
main.load:SetText("#tool.ragmover_ikchains.load")
main.load.DoClick=function()
if!SelectedEnt then return end

 local name=main.selector:GetSelected()
if!name then return end
 if!file.Exists(IK_DIR,"DATA")||!file.Exists(IK_DIR .. "/".. name .. ".txt","DATA")then return end

 local json=file.Read(IK_DIR .. "/".. name .. ".txt","DATA")
local iktable=util.JSONToTable(json)

net.Start("RAGDOLLMOVER_IK")
net.WriteUInt(1,1)
net.WriteBool(iktable.ispropragdoll)
net.WriteUInt(#iktable,4)
if!iktable.ispropragdoll then
 for k,ik in ipairs(iktable)do
 net.WriteUInt(ik.type,4)
net.WriteUInt(SelectedEnt:LookupBone(ik.hip)||1023,10)
net.WriteUInt(SelectedEnt:LookupBone(ik.knee)||1023,10)
net.WriteUInt(SelectedEnt:LookupBone(ik.foot)||1023,10)
end
 else
 for k,ik in ipairs(iktable)do
 net.WriteUInt(ik.type,4)
net.WriteUInt(ik.hip,13)
net.WriteUInt(ik.knee,13)
net.WriteUInt(ik.foot,13)
end
 end
 net.SendToServer()
end

 main.label=vgui.Create("DLabel")
main.label:SetDark(true)

main.PerformLayout=function()
main.selector:SetPos(0,0)
main.selector:SetSize(main:GetWide(),20)

main.save:SetPos(0,25)
main.save:SetSize(main:GetWide()/ 2 - 20,20)

main.load:SetPos(main:GetWide()/ 2+20,25)
main.load:SetSize(main:GetWide()/ 2 - 20,20)
end

 main.SetText=function(self,text)
self.label:SetText(language.GetPhrase("#tool.ragmover_ikchains.selectedragdoll").. " ".. text)
self.label:SizeToContents()
end

 main.AddChoice=function(self,option)
self.selector:AddChoice(option)
end

 cpanel:AddItem(main)
cpanel:AddItem(main.label)

return main
end

local function LimbSelection(cpanel)
local main=vgui.Create("DPanel")
main:SetTall(200)

local buttons={}

for k,v in ipairs(ikchains_iktypes)do
 buttons[k]=vgui.Create("DButton",main)

buttons[k]:SetText("#".. v)

buttons[k].DoClick=function()
RunConsoleCommand("ragmover_ikchains_type",k)
main.text:SetText(language.GetPhrase("tool.ragmover_ikchains.ikslot").. " ".. language.GetPhrase(ikchains_iktypes[k]))
end

 local mceil=math.ceil

 buttons[k].PerformLayout=function(self)
local x,y,tall

 if(k%2)~=0 then
 x=0
 else
 x=main:GetWide()/ 2+5
 end

 if k==1||k==2 then
 y=55
 elseif k<5 then
 y=0
 else
 y=130+(mceil((k - 4)/ 2)- 1)*25
 end

 if k>4 then
 tall=20
 else
 tall=50
 end

 self:SetPos(x,y)
self:SetSize(main:GetWide()/ 2 - 5,tall)
end
 end

 main.text=vgui.Create("DLabel",cpanel)

local id=GetConVar("ragmover_ikchains_type"):GetInt()~=0&&GetConVar("ragmover_ikchains_type"):GetInt()||1
 main.text:SetText(language.GetPhrase("tool.ragmover_ikchains.ikslot").. " ".. language.GetPhrase(ikchains_iktypes[id]))
main.text:SetDark(true)
main.text:SizeToContents()

main.PerformLayout=function(self)
for k,v in ipairs(ikchains_iktypes)do
 buttons[k]:PerformLayout()
end
 end

 cpanel:AddItem(main)
cpanel:AddItem(main.text)
end

function TOOL.BuildCPanel(CPanel)

ChainSavePanel=ChainSaver(CPanel)
LimbSelection(CPanel)
ChainSavePanel:SetText(SelectedEntName)

end

local PrevEnt=nil
local COLOR_GREEN=RGM_Constants.COLOR_GREEN
local AIMED_SKELETON,AIMED_BONE=nil,nil
local CHOSEN_HIP,CHOSEN_KNEE=nil,nil

function TOOL:DrawHUD()

local pl=LocalPlayer()

local aimedent=pl:GetEyeTrace().Entity

 if aimedent==PrevEnt&&IsValid(aimedent)&&(aimedent:GetClass()=="prop_ragdoll")then

 if AIMED_SKELETON then
 for bone,pbone in pairs(AIMED_SKELETON)do
 local pos=aimedent:GetBonePosition(bone)
pos=pos:ToScreen()

if pbone~=1023 then
 local ppos=aimedent:GetBonePosition(pbone)
ppos=ppos:ToScreen()
surface.SetDrawColor(255,255,255,255)
surface.DrawLine(ppos.x,ppos.y,pos.x,pos.y)
end

 surface.DrawCircle(pos.x,pos.y,2.5,COLOR_GREEN)
end
 end

 local aimedbone=AIMED_BONE||0
 local hipbone,kneebone=CHOSEN_HIP&&CHOSEN_HIP.bone||0,CHOSEN_KNEE&&CHOSEN_KNEE.bone||0
 local hipent,kneeent=CHOSEN_HIP&&CHOSEN_HIP.ent||nil,CHOSEN_KNEE&&CHOSEN_KNEE.ent||nil
 if aimedbone~=hipbone&&aimedbone~=kneebone||aimedent~=hipent&&aimedent~=kneeent then
 rgm.DrawBoneName(aimedent,aimedbone)
end

 else
 PrevEnt=aimedent
 end

 local iktype=self:GetClientNumber("type",1)
iktype=((iktype==3)||(iktype==4))&&true||false

 if CHOSEN_HIP&&IsValid(CHOSEN_HIP.ent)then
 local hipname=iktype&&"#tool.ragmover_ikchains.upperarm"||"#tool.ragmover_ikchains.hip"
rgm.DrawBoneName(CHOSEN_HIP.ent,CHOSEN_HIP.bone,hipname)
end

 if CHOSEN_KNEE&&IsValid(CHOSEN_KNEE.ent)then
 local kneename=iktype&&"#tool.ragmover_ikchains.elbow"||"#tool.ragmover_ikchains.knee"
rgm.DrawBoneName(CHOSEN_KNEE.ent,CHOSEN_KNEE.bone,kneename)
end

end

local function rgmDoNotification(message)
if RGM_NOTIFY[message]==true then
 notification.AddLegacy("#tool.ragmover_ikchains.message".. message,NOTIFY_ERROR,5)
surface.PlaySound("buttons/button10.wav")
elseif RGM_NOTIFY[message]==false then
 notification.AddLegacy("#tool.ragmover_ikchains.message".. message,NOTIFY_GENERIC,5)
surface.PlaySound("buttons/button14.wav")
end
end

local NETFUNC={
function(len)
local message=net.ReadUInt(5)
rgmDoNotification(message)
end,

function(len)
local pl=LocalPlayer()
AIMED_BONE=net.ReadUInt(10)

if net.ReadBool()then
 AIMED_SKELETON=rgmReceivePhysBones()
end
 end,

function(len)
local ent=net.ReadEntity()
local bone=net.ReadUInt(10)
local pl=LocalPlayer()
local tool=pl:GetTool("ragmover_ikchains")
if!tool then return end

 local stage=tool:GetStage()
if stage==0 then
 CHOSEN_HIP={bone=bone,ent=ent}
elseif stage==1 then
 CHOSEN_KNEE={bone=bone,ent=ent}
end
 end,

function(len)
local pl=LocalPlayer()
CHOSEN_HIP=nil
 CHOSEN_KNEE=nil
 end,

function(len)
SelectedEnt=net.ReadEntity()
local pname=PrettifyMDLName(SelectedEnt:GetModel())

SelectedEntName="[".. SelectedEnt:EntIndex().. "] ".. pname

 if ChainSavePanel then
 ChainSavePanel:SetText(SelectedEntName)
end
 end,

function(len)
local iktable={}
local ispropragdoll=net.ReadBool()
local ent=net.ReadEntity()
local count=net.ReadUInt(4)

if!ispropragdoll then
 for i=1,count do
 iktable[i]={}
iktable[i].type=net.ReadUInt(4)
iktable[i].hip=ent:GetBoneName(net.ReadUInt(10))
iktable[i].knee=ent:GetBoneName(net.ReadUInt(10))
iktable[i].foot=ent:GetBoneName(net.ReadUInt(10))
end
 else
 iktable.ispropragdoll=true
 for i=1,count do
 iktable[i]={}
iktable[i].type=net.ReadUInt(4)
iktable[i].hip=net.ReadUInt(13)
iktable[i].knee=net.ReadUInt(13)
iktable[i].foot=net.ReadUInt(13)
end
 end

 local json=util.TableToJSON(iktable,true)
if!file.Exists(IK_DIR,"DATA")then file.CreateDir(IK_DIR)end

 local name=PrettifyMDLName(ent:GetModel())
if file.Exists(IK_DIR .. "/".. name .. ".txt","DATA")then
 local exists=true
 local count=1

 while exists do
 local newname=name .. count

 if!file.Exists(IK_DIR .. "/".. newname .. ".txt","DATA")then
 name=newname
 exists=false
 end

 count=count+1
 end
 end

 file.Write(IK_DIR .. "/".. name .. ".txt",json)
ChainSavePanel:AddChoice(name)
rgmDoNotification(5)
end
}

net.Receive("RAGDOLLMOVER_IK",function(len)
NETFUNC[net.ReadUInt(3)](len)
end)

end
