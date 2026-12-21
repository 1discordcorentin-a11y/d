-- oink.industries
-- lua source: addons/wire/lua/wire/tool_loader.lua


local function LoadTools()

for _,filename in pairs(file.Find("wire/stools/*.lua","LUA"))do
 include("wire/stools/"..filename)
AddCSLuaFile("wire/stools/"..filename)
end


 if TOOL then WireToolSetup.close()end
end



local function NoGhostOn(self,trace)
return self.NoGhostOn&&table.HasValue(self.NoGhostOn,trace.Entity:GetClass())
end


WireToolObj={}
setmetatable(WireToolObj,ToolObj)


WireToolObj.Tab="Wire"



function WireToolObj:LeftClick(trace)
if!trace.HitPos||trace.Entity:IsPlayer()||trace.Entity:IsNPC()||(SERVER&&!util.IsValidPhysicsObject(trace.Entity,trace.PhysicsBone))then return false end
 if self.NoLeftOnClass&&trace.HitNonWorld&&(trace.Entity:GetClass()==self.WireClass||NoGhostOn(self,trace))then return false end

 do return true end






end





















































































function WireToolObj:Reload(trace)
if!IsValid(trace.Entity)then return false end
 do return true end



























end


function WireToolObj:UpdateGhost(ent)
if!IsValid(ent)then return end

 local trace=self:GetOwner():GetEyeTrace()
if!trace.Hit then return end


 if IsValid(trace.Entity)&&(trace.Entity:IsPlayer()||trace.Entity:IsNPC()||trace.Entity:GetClass()==self.WireClass||NoGhostOn(self,trace))then
 ent:SetNoDraw(true)
return
 end

 ent:SetAngles(self:GetAngle(trace))
self:SetPos(ent,trace)


ent:SetNoDraw(false)
end



function WireToolObj:Think()
local model=self:GetModel()
if!IsValid(self.GhostEntity)||self.GhostEntity:GetModel()~=model then
 if self.GetGhostAngle then
 self:MakeGhostEntity(model,Vector(0,0,0),self:GetGhostAngle(self:GetOwner():GetEyeTrace()))
else
 self:MakeGhostEntity(model,Vector(0,0,0),self.GhostAngle||Angle(0,0,0))
end
 if IsValid(self.GhostEntity)&&CLIENT then self.GhostEntity:SetPredictable(true)end
 end
 self:UpdateGhost(self.GhostEntity)
end

function WireToolObj:CheckHitOwnClass(trace)
return trace.Entity:IsValid()&&trace.Entity:GetClass()==self.WireClass
end








local ValidModelCache={[""]=false}
function WireToolObj:CheckValidModel(model)
local val=ValidModelCache[model||""]
if val~=nil then return val end


 do
 ValidModelCache[model]=file.Exists(model,"GAME")
end
 return ValidModelCache[model]
end

function WireToolObj:GetModel()
local model_convar=self:GetClientInfo("model")
if self.ClientConVar.modelsize then
 local modelsize=self:GetClientInfo("modelsize")
if modelsize~=""then
 local model=string.sub(model_convar,1,-5).."_".. modelsize .. string.sub(model_convar,-4)
if self:CheckValidModel(model)then return model end
 model=string.GetPathFromFilename(model_convar).. modelsize .."_".. string.GetFileFromFilename(model_convar)
if self:CheckValidModel(model)then return model end
 end
 end
 if self:CheckValidModel(model_convar)then
 return model_convar
 end
 return self.Model||self.ClientConVar.model||"models/props_c17/oildrum001.mdl"
end

function WireToolObj:GetAngle(trace)
local Ang
 if math.abs(trace.HitNormal.x)<0.001&&math.abs(trace.HitNormal.y)<0.001 then
 Ang=Vector(0,0,trace.HitNormal.z):Angle()
else
 Ang=trace.HitNormal:Angle()
end
 if self.GetGhostAngle then
 Ang=self:GetGhostAngle(trace)
elseif self.GhostAngle then
 Ang=Ang+self.GhostAngle
 end
 if self.ClientConVar.createflat then

 if self:GetClientNumber("createflat")==0 then
 Ang.pitch=Ang.pitch+90
 end
 local model=self:GetModel()
if string.find(model,"pcb")||string.find(model,"hunter")then

 Ang.pitch=Ang.pitch+90
 end
 else
 Ang.pitch=Ang.pitch+90
 end

 return Ang
end

function WireToolObj:SetPos(ent,trace)

local min=ent:OBBMins()
if self.GetGhostMin then
 ent:SetPos(trace.HitPos - trace.HitNormal*self:GetGhostMin(min,trace))
elseif self.GhostMin then
 ent:SetPos(trace.HitPos - trace.HitNormal*min[self.GhostMin])
elseif self.ClientConVar.createflat&&(self:GetClientNumber("createflat")==1)~=((string.find(self:GetModel(),"pcb")||string.find(self:GetModel(),"hunter"))~=nil)then

 ent:SetPos(trace.HitPos+trace.HitNormal*ent:OBBMaxs().x)
else
 ent:SetPos(trace.HitPos - trace.HitNormal*min.z)
end
end


 do
 local fonttab={font="Helvetica",size=60,weight=900}
for size=60,20,-2 do
 fonttab.size=size
 surface.CreateFont("GmodToolScreen"..size,fonttab)
end

 local txBackground=surface.GetTextureID("models/weapons/v_toolgun/wirescreen_bg")
function WireToolObj:DrawToolScreen(width,height)
surface.SetTexture(txBackground)
surface.DrawTexturedRect(0,0,width,height)

local text=self.Name
 if self.ScreenFont then
 surface.SetFont(self.ScreenFont)
else
 for size=60,20,-2 do
 surface.SetFont("GmodToolScreen"..size)
local x,y=surface.GetTextSize(text)
if x<=(width - 16)then
 self.ScreenFont="GmodToolScreen"..size
 break
 end
 end
 end
 local w,h=surface.GetTextSize(text)
local x=width/2 - w/2
 local y=105 - h/2


 surface.SetTextColor(0,0,0,255)
surface.SetTextPos(x+3,y+3)
surface.DrawText(text)

surface.SetTextColor(255,255,255,255)
surface.SetTextPos(x,y)
surface.DrawText(text)

local model=ClientsideModel(self:GetModel())

if IsValid(model)then
 model:SetNoDraw(true)
model:SetIK(false)

local params=PositionSpawnIcon(model,vector_origin,true)

cam.Start3D(params.origin,params.angles,params.fov,128 - 32,150,64,64,params.znear,params.zfar)
render.SuppressEngineLighting(true)
render.SetLightingOrigin(vector_origin)
render.SetColorModulation(1,1,1)

render.ResetModelLighting(0.2,0.2,0.2)
render.SetModelLighting(BOX_TOP,1,1,1)
render.SetModelLighting(BOX_FRONT,1,1,1)

render.ClearDepth(true)
model:DrawModel()

render.SuppressEngineLighting(false)
cam.End3D()

model:Remove()
end

 local on=self:GetOwner():GetInfo("wire_tool_weldworld")~="0"&&!self:GetOwner():KeyDown(IN_WALK)
draw.DrawText("World Weld:  "..(on&&"On"||"Off"),
"GmodToolScreen20",
5,height-38,
Color(on&&150||255,on&&255||150,150,255)
)
local on=self:GetOwner():GetInfo("wire_tool_nocollide")~="0"&&!self:GetOwner():KeyDown(IN_WALK)
draw.DrawText("Nocollide All: "..(on&&"On"||"Off"),
"GmodToolScreen20",
5,height-22,
Color(on&&150||255,on&&255||150,150,255)
)
end

 CreateClientConVar("wire_tool_weldworld","0",true,true)
CreateClientConVar("wire_tool_nocollide","1",true,true)
local function CreateCPanel_WireOptions(Panel)
Panel:ClearControls()

Panel:Help("Hold Alt while spawning Wire entities\nto disable Weld and Nocollide All")
Panel:CheckBox("Allow Weld to World","wire_tool_weldworld")
Panel:CheckBox("Nocollide All","wire_tool_nocollide")
end
 hook.Add("PopulateToolMenu","WireLib_WireOptions",function()
spawnmenu.AddToolMenuOption("Wire","Options","WireOptions","Tool Options","","",CreateCPanel_WireOptions,nil)
end)
end



WireToolHelpers={}


function WireToolHelpers.GetTOOL(mode,ply)
do ply=LocalPlayer()end
 if!ply then return end

 for _,wep in ipairs(ply:GetWeapons())do
 if wep:GetClass()=="gmod_tool"then
 return wep:GetToolObject(mode)
end
 end
end


function WireToolHelpers.GetActiveTOOL(mode,ply)
do ply=LocalPlayer()end
 if!ply then return end

 local activeWep=ply:GetActiveWeapon()
if!IsValid(activeWep)||activeWep:GetClass()~="gmod_tool"||activeWep.Mode~=mode then return end

 return activeWep:GetToolObject(mode)
end

 do

 function WireToolHelpers.MakePresetControl(panel,mode,folder)
if!mode||!panel then return end
 local TOOL=WireToolHelpers.GetTOOL(mode)
if!TOOL then return end
 local ctrl=vgui.Create("ControlPresets",panel)
ctrl:SetPreset(folder||mode)
if TOOL.ClientConVar then
 local options={}
for k,v in pairs(TOOL.ClientConVar)do
 if k~="id"then
 k=mode.."_"..k
 options[k]=v
 ctrl:AddConVar(k)
end
 end
 ctrl:AddOption("#Default",options)
end
 panel:AddPanel(ctrl)
end

 function WireToolHelpers.MakeModelSizer(panel,convar)
return panel:AddControl("ListBox",{
Label="Model Size",
Options={
["normal"]={[convar]=""},
["mini"]={[convar]="mini"},
["nano"]={[convar]="nano"}
}
})
end


 function WireToolHelpers.MakeModelSel(panel,mode)
local TOOL=WireToolHelpers.GetTOOL(mode)
if!TOOL then return end
 ModelPlug_AddToCPanel(panel,TOOL.short_name,TOOL.Mode,true)
end
end

function WireToolHelpers.SetupSingleplayerClickHacks(TOOL)end
if game.SinglePlayer()then



























 do
 net.Receive("wire_singleplayer_tool_wtfgarry",function(len)
local funcname=net.ReadString()
local toolname=net.ReadString()
local tool=WireToolHelpers.GetTOOL(toolname)
if!tool then return end
 tool[funcname](tool,LocalPlayer():GetEyeTrace())
end)
end
end


WireToolSetup={}


function WireToolSetup.setCategory(s_cat,...)
WireToolSetup.cat=s_cat

 local categories={...}
if#categories>0 then
 WireToolSetup.Wire_MultiCategories=categories
 else
 WireToolSetup.Wire_MultiCategories=nil
 end
end


function WireToolSetup.setToolMenuIcon(icon)

TOOL.Wire_ToolMenuIcon=icon
end






function WireToolSetup.open(s_mode,s_name,s_class,f_toolmakeent,s_pluralname)

if TOOL then WireToolSetup.close()end


 TOOL=WireToolObj:Create()


TOOL.Mode="wire_"..s_mode
 TOOL.short_name=s_mode
 TOOL.Category=WireToolSetup.cat
 TOOL.Wire_MultiCategories=WireToolSetup.Wire_MultiCategories
 TOOL.Name=s_name
 TOOL.PluralName=s_pluralname
 TOOL.WireClass=s_class
 if f_toolmakeent then
 TOOL.LeftClick_Make=f_toolmakeent
 end
 local info=debug.getinfo(2,"S")
if info then
 TOOL.SourceFile=info.short_src
 end
end


function WireToolSetup.close()
TOOL:CreateConVars()

if hook.Run("PreRegisterTOOL",TOOL,TOOL.Mode)~=false then
 SWEP.Tool[TOOL.Mode]=TOOL
 end

 TOOL=nil
end



function WireToolSetup.BaseLang()
do
 language.Add("undone_"..TOOL.WireClass,"Undone Wire "..TOOL.Name)
if TOOL.PluralName then
 language.Add("Cleanup_"..TOOL.WireClass,"Wire "..TOOL.PluralName)
language.Add("Cleaned_"..TOOL.WireClass,"Cleaned Up Wire "..TOOL.PluralName)
end
 for _,info in pairs(TOOL.Information||{})do
 if info.text then
 language.Add("Tool.".. TOOL.Mode .. ".".. info.name,info.text)
end
 end
 end
 cleanup.Register(TOOL.WireClass)
end

function WireToolSetup.SetupMax(i_limit,s_maxlimitname,s_warning)
TOOL.MaxLimitName=s_maxlimitname||TOOL.WireClass:sub(6).."s"
s_warning=s_warning||"You've hit the Wire "..TOOL.PluralName.." limit!"
do
 language.Add("SBoxLimit_"..TOOL.MaxLimitName,s_warning)
AddWireAdminMaxDevice(TOOL.PluralName,TOOL.MaxLimitName)


end
end





function WireToolSetup.SetupLinking(SingleLink,linkedname)
TOOL.SingleLink=SingleLink
 linkedname=linkedname||"entity"
do
 if TOOL.Information==nil||next(TOOL.Information)==nil then
 TOOL.Information={
{name="left_0",stage=0},
{name="right_0",stage=0},
{name="reload_0",stage=0},
{name="right_1",stage=1},
{name="right_2",stage=2},
}
if!SingleLink then
 table.insert(TOOL.Information,{name="info_1",stage=1})
table.insert(TOOL.Information,{name="info_2",stage=2})
table.insert(TOOL.Information,{name="reload_2",stage=2})
end
 end

 language.Add("Tool."..TOOL.Mode..".left_0","Create/Update "..TOOL.Name)
language.Add("Tool."..TOOL.Mode..".right_0","Select a ".. TOOL.Name .. " to link")
language.Add("Tool."..TOOL.Mode..".reload_0","Unlink everything from a ".. TOOL.Name)
language.Add("Tool."..TOOL.Mode..".right_1","Now select the ".. linkedname .. " to link to")
language.Add("Tool."..TOOL.Mode..".right_2","Now select the ".. linkedname .. " to unlink")

if!SingleLink then
 language.Add("Tool."..TOOL.Mode..".info_1","Hold shift to link to more")
language.Add("Tool."..TOOL.Mode..".info_2","Hold shift to unlink from more")
language.Add("Tool."..TOOL.Mode..".reload_2","Reload on the same controller again to clear all linked entities.")
end

 local last_requested=0

 function TOOL:DrawHUD()
local trace=self:GetOwner():GetEyeTrace()

if!IsValid(trace.Entity)then
 last_requested=0
 end

 if self:CheckHitOwnClass(trace)then
 local controller=trace.Entity

 if controller.WireLinkedEnts then
 local controller_pos=controller:GetPos():ToScreen()

for _,ent in pairs(controller.WireLinkedEnts)do
 if IsValid(ent)then
 local linked_pos=ent:GetPos():ToScreen()
surface.SetDrawColor(255,255,100)
surface.DrawLine(controller_pos.x,controller_pos.y,linked_pos.x,linked_pos.y)
end
 end
 end

 if CurTime()- last_requested>1 then
 net.Start("WireLinkedEntsRequest")
net.WriteEntity(controller)
net.SendToServer()

last_requested=CurTime()
end
 end
 end
 end

 function TOOL:RightClick(trace)
if!trace.HitPos||!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end























 end

 function TOOL:Reload(trace)
if!trace.HitPos||!IsValid(trace.Entity)||trace.Entity:IsPlayer()then
 self:SetStage(0)
return false
 end
 do return true end

























 end

 if!SingleLink then
 function TOOL:Think()
if self.HasLinked then
 if!self:GetOwner():KeyDown(IN_SPEED)then self:SetStage(0)end
 if self:GetStage()==0 then self.HasLinked=false end
 end
 WireToolObj.Think(self)
end
 end
end


























do
 net.Receive("WireLinkedEntsRequest",function(netlen)
local controller=net.ReadEntity()

if IsValid(controller)then
 controller.WireLinkedEnts={}

for i=1,net.ReadUInt(MAX_EDICT_BITS)do
 local linked=net.ReadEntity()

if IsValid(linked)then
 table.insert(controller.WireLinkedEnts,linked)
end
 end
 end
 end)
end

LoadTools()
