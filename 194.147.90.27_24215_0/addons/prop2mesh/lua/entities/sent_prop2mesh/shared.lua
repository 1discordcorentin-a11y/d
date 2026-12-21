-- oink.industries
-- lua source: addons/prop2mesh/lua/entities/sent_prop2mesh/shared.lua



DEFINE_BASECLASS("base_anim")

ENT.PrintName="sent_prop2mesh"
ENT.Author="shadowscion"
ENT.AdminOnly=false
ENT.RenderGroup=RENDERGROUP_BOTH

cleanup.Register("sent_prop2mesh")





function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"Uploading")
end

function ENT:GetControllerCol(index)
return self.prop2mesh_controllers[index]&&self.prop2mesh_controllers[index].col
end

function ENT:GetControllerMat(index)
return self.prop2mesh_controllers[index]&&self.prop2mesh_controllers[index].mat
end

function ENT:GetControllerUVS(index)
return self.prop2mesh_controllers[index]&&self.prop2mesh_controllers[index].uvs
end

function ENT:GetControllerBump(index)
return self.prop2mesh_controllers[index]&&self.prop2mesh_controllers[index].bump
end

function ENT:GetControllerCRC(index)
return self.prop2mesh_controllers[index]&&self.prop2mesh_controllers[index].crc
end

function ENT:GetControllerScale(index)
return self.prop2mesh_controllers[index]&&self.prop2mesh_controllers[index].scale
end





properties.Add("prop2mesh",{
MenuLabel="Edit prop2mesh",
MenuIcon="icon16/image_edit.png",
PrependSpacer=true,
Order=3001,

Filter=function(self,ent,pl)
if!IsValid(ent)then return false end
 if!gamemode.Call("CanProperty",pl,"prop2mesh",ent)then return false end
 if prop2mesh.isValid(ent)then
 return next(ent.prop2mesh_controllers)~=nil
 end
 return ent:GetClass()=="gmod_wire_expression2"&&ent:GetNW2Bool("has_prop2mesh")
end,

Action=function(self,ent)
if ent:GetClass()=="gmod_wire_expression2"then
 self:RequestExport(ent,1)
return
 end

 if!self:Filter(ent,LocalPlayer())then
 if IsValid(prop2mesh.editor)then
 prop2mesh.editor:Remove()
end
 return
 end
 if!IsValid(prop2mesh.editor)then
 prop2mesh.editor=g_ContextMenu:Add("prop2mesh_editor")
elseif prop2mesh.editor.Entity==ent then
 return
 end

 local h=math.floor(ScrH()- 90)
local w=420

 prop2mesh.editor:SetPos(ScrW()- w - 30,ScrH()- h - 30)
prop2mesh.editor:SetSize(w,h)
prop2mesh.editor:SetDraggable(false)
prop2mesh.editor:RequestSetEntity(ent)
end,

Receive=function(self,len,pl)
local ent=net.ReadEntity()
local type=net.ReadUInt(8)

if!self:Filter(ent,pl)then return end
 if type~=1&&type~=2 then return end

 local ret
 if ent:GetClass()=="gmod_wire_expression2"then
 ret={}
for k in pairs(ent.context.data.prop2mesh)do
 if next(k.prop2mesh_controllers)~=nil then
 table.insert(ret,k)
end
 end
 else
 ret={ent}
end

 if next(ret)then
 net.Start("prop2mesh_export")
net.WriteUInt(type,8)
net.WriteUInt(#ret,32)
for i=1,#ret do
 net.WriteUInt(ret[i]:EntIndex(),32)
end
 net.Send(pl)
end
 end,

RequestExport=function(self,ent,type)
self:MsgStart()
net.WriteEntity(ent)
net.WriteUInt(type||1,8)
self:MsgEnd()
end,

MenuOpen=function(self,option,ent,tr)
if ent:GetClass()~="gmod_wire_expression2"then
 option.m_Image:SetImage("icon16/image_edit.png")
option.m_Image:SetImageColor(Color(255,255,255))
option:SetText("Edit prop2mesh")
















return
 end

 option.m_Image:SetImage("icon16/cog.png")
option.m_Image:SetImageColor(Color(255,125,125))
option:SetText("Export all E2M as .obj")
end,
})



properties.Add("prop2mesh_merge",{
MenuLabel="Merge prop2mesh into",
MenuIcon="icon16/chart_organisation.png",
PrependSpacer=false,
Order=3002,

Filter=function(self,ent,pl)
if!IsValid(ent)then return false end
 if!prop2mesh.isValid(ent)then return false end
 if!gamemode.Call("CanProperty",pl,"prop2mesh",ent)then return false end
 if CPPI&&ent:CPPIGetOwner()~=pl then return false end
 return next(ent.prop2mesh_controllers)~=nil
 end,

GetTargets=function(self,ent,pl)
local targets={}
for _,other in ipairs(ents.FindByClass("sent_prop2mesh"))do
 if other~=ent&&self:Filter(other,pl)then
 targets[#targets+1]=other
 end
 end
 return targets
 end,

Action=function(self,ent)end,

MenuOpen=function(self,option,ent,tr)
local submenu=option:AddSubMenu()
local targets=self:GetTargets(ent,LocalPlayer())

if!next(targets)then
 submenu:AddOption("(no other prop2mesh entities)",function()end):SetIcon("icon16/cross.png")
return
 end

 for _,other in ipairs(targets)do
 local count=#other.prop2mesh_controllers
 local label=string.format("Entity [%d] (%d controller%s)",other:EntIndex(),count,count==1&&""||"s")

submenu:AddOption(label,function()
Derma_Query(
"All controllers will be moved onto the target entity and this entity will be removed.\nIf your controllers are misaligned and have non uniform scaling, this may not work well.",
string.format("Merge this prop2mesh into Entity [%d]?",other:EntIndex()),
"Yes",function()
self:MsgStart()
net.WriteEntity(ent)
net.WriteEntity(other)
self:MsgEnd()
end,
"No",function()end
)
end):SetIcon("icon16/bullet_black.png")
end
 end,

Receive=function(self,len,pl)
local from=net.ReadEntity()
local into=net.ReadEntity()

if from==into then return end
 if!self:Filter(from,pl)then return end
 if!self:Filter(into,pl)then return end

 from:MergeEntities(into)
end,
})
