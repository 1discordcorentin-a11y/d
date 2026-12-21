-- oink.industries
-- lua source: addons/multi-parent/lua/weapons/gmod_tool/stools/multi_parent.lua
TOOL.Category="Constraints"
TOOL.Name="#tool.multi_parent.name"
TOOL.Command=nil
TOOL.ConfigName=""
TOOL.Information={
{name="left"},
{name="right_parent",stage=0},
{name="right_unparent",stage=1},
{name="reload_unparenting",stage=0},
{name="reload_parenting",stage=1},
}

TOOL.ClientConVar[ "removeconstraints"]="0"
TOOL.ClientConVar[ "nocollide"]="0"
TOOL.ClientConVar[ "disablecollisions"]="0"
TOOL.ClientConVar[ "weld"]="0"
TOOL.ClientConVar[ "weight"]="0"
TOOL.ClientConVar[ "radius"]="256"
TOOL.ClientConVar[ "disableshadow"]="0"











do
 language.Add("tool.multi_parent.name","Multi-Parent")
language.Add("tool.multi_parent.desc","Parent multiple props to one prop.")

language.Add("tool.multi_parent.left","Select a prop (Shift to select all, Use to area select)")
language.Add("tool.multi_parent.right_parent","Parent all selected entities to prop")
language.Add("tool.multi_parent.right_unparent","Unparent all selected entities")
language.Add("tool.multi_parent.reload_unparenting","Clear targets (Shift to switch to unparenting mode)")
language.Add("tool.multi_parent.reload_parenting","Clear targets (Shift to switch to parenting mode)")

language.Add("tool.multi_parent.autoselectradius","Auto Select Radius:")
language.Add("tool.multi_parent.removeconstraints","Remove Constraints")
language.Add("tool.multi_parent.nocollide","No Collide")
language.Add("tool.multi_parent.weld","Weld")
language.Add("tool.multi_parent.disablecollisions","Disable Collisions")
language.Add("tool.multi_parent.weight","Set Weight")
language.Add("tool.multi_parent.disableshadow","Disable Shadows")

language.Add("tool.multi_parent.removeconstraints.help","Remove all constraints before parenting. This cannot be undone!")
language.Add("tool.multi_parent.nocollide.help","Checking this creates a no collide constraint between the entity and parent. Unchecking will save on constraints (read: lag) but you will have to area-copy to duplicate your contraption.")
language.Add("tool.multi_parent.weld.help","Checking this creates a weld between the entity and parent. This will retain the physics on parented props and you will still be able to physgun them, but it will cause more lag (not recommended).")
language.Add("tool.multi_parent.disablecollisions.help","Disable all collisions before parenting. Useful for props that are purely for visual effect.")
language.Add("tool.multi_parent.weight.help","Checking this will set the entity's weight to 0.1 before parenting. Useful for props that are purely for visual effect.")
language.Add("tool.multi_parent.disableshadow.help","Disables shadows for parented entities.")

language.Add("Undone_Multi-Parent","Undone Multi-Parent")
language.Add("tool.multi_parent.notify","Multi-Parent: %s entities were selected.")
end

function TOOL.BuildCPanel(panel)
panel:AddControl("Slider",{
Label="#tool.multi_parent.autoselectradius",
Type="integer",
Min="64",
Max="1024",
Command="multi_parent_radius"
})
panel:AddControl("Checkbox",{
Label="#tool.multi_parent.removeconstraints",
Command="multi_parent_removeconstraints",
Help=true
})
panel:AddControl("Checkbox",{
Label="#tool.multi_parent.nocollide",
Command="multi_parent_nocollide",
Help=true
})
panel:AddControl("Checkbox",{
Label="#tool.multi_parent.weld",
Command="multi_parent_weld",
Help=true
})
panel:AddControl("Checkbox",{
Label="#tool.multi_parent.disablecollisions",
Command="multi_parent_disablecollisions",
Help=true
})
panel:AddControl("Checkbox",{
Label="#tool.multi_parent.weight",
Command="multi_parent_weight",
Help=true
})
panel:AddControl("Checkbox",{
Label="#tool.multi_parent.disableshadow",
Command="multi_parent_disableshadow",
Help=true
})
end

TOOL.entTbl={}

function TOOL:IsPropOwner(ply,ent)
if CPPI then
 return ent:CPPIGetOwner()==ply
 else
 for k,v in pairs(g_SBoxObjects)do
 for _,j in pairs(v)do
 for _,e in pairs(j)do
 if e==ent&&k==ply:UniqueID()then return true end
 end
 end
 end
 end

 return false
end

function TOOL:IsSelected(ent)
local eid=ent:EntIndex()

return self.entTbl[eid]~=nil
end

local defaultColor=Color(0,0,0,0)
local parentColor=Color(0,255,0,100)
local unparentColor=Color(255,0,0,100)

function TOOL:Select(ent)
local eid=ent:EntIndex()

if!self:IsSelected(ent)then
 local oldColor=ent:GetColor()||defaultColor
 local newColor=self:GetStage()==0&&parentColor||unparentColor

 self.entTbl[eid]=oldColor
 ent:SetColor(newColor)
ent:SetRenderMode(RENDERMODE_TRANSALPHA)
end
end

function TOOL:Deselect(ent)
local eid=ent:EntIndex()

if self:IsSelected(ent)then
 local col=self.entTbl[eid]
ent:SetColor(col)
self.entTbl[eid]=nil
 end
end

function TOOL:ParentCheck(child,parent)
while IsValid(parent)do
 if child==parent then
 return false
 end

 parent=parent:GetParent()
end

 return true
end

local function sendNotification(selected,ply)
net.Start("MultiParent_SendNotification")
net.WriteUInt(selected,MAX_EDICT_BITS)
net.Send(ply)
end

function TOOL:LeftClick(trace)
local ent=trace.Entity

 if ent:IsValid()&&ent:IsPlayer()then return end


 local ply=self:GetOwner()
local inUse=ply:KeyDown(IN_USE)

if!inUse&&ent:IsWorld()then return false end
 do return true end





























end

local function unparentTargets(entTbl)
do return end


































end

function TOOL:RightClick(trace)
local entTbl=self.entTbl




 if self:GetStage()==1 then
 unparentTargets(entTbl)

return true
 end

 local ent=trace.Entity

 if ent:IsValid()&&ent:IsPlayer()then return false end

 if ent:IsWorld()then return false end
 do return true end


















































































































end

function TOOL:Reload()
local curStage=self:GetStage()
local entTbl=self.entTbl


 if self:GetOwner():KeyDown(IN_SPEED)then
 self:SetStage(curStage==0&&1||0)

local newColor=curStage==0&&unparentColor||parentColor


 for k in pairs(entTbl)do
 local prop=ents.GetByIndex(k)

if prop:IsValid()then
 prop:SetColor(newColor)
end
 end

 return false
 end

 do return true end














end

local isSingleplayer=game.SinglePlayer()













local parentFrameColor=ColorAlpha(parentColor,parentColor.a+50)
local unparentFrameColor=ColorAlpha(unparentColor,unparentColor.a+50)
local parentHaloColor=Color(250,118,255,255)
local childHaloColor=Color(0,255,0,255)
local haloStrength=4
local haloPasses=2
local shouldRenderAreaSelect=false
local shouldRenderParentHalos=false
local curStage=0
local curRadius=64

function TOOL:Think()
local ply=self:GetOwner()
shouldRenderParentHalos=true
 shouldRenderAreaSelect=ply:KeyDown(IN_USE)
if!shouldRenderAreaSelect then return end

 curStage=self:GetStage()
curRadius=math.Clamp(self:GetClientNumber("radius"),64,1024)
end

hook.Add("PostDrawTranslucentRenderables","MultiParent_RenderAreaSelect",function(bDrawingDepth,_,isDraw3DSkybox)
if!shouldRenderAreaSelect then return end
 if bDrawingDepth||isDraw3DSkybox then return end

 local pos=LocalPlayer():GetEyeTrace().HitPos
 local sphereQuality=20
 local sphereColor=curStage==0&&parentColor||unparentColor
 local frameColor=curStage==0&&parentFrameColor||unparentFrameColor

 render.SetColorMaterial()
render.DrawSphere(pos,curRadius,sphereQuality,sphereQuality,sphereColor)
render.DrawWireframeSphere(pos,curRadius,sphereQuality,sphereQuality,frameColor,true)
end)

hook.Add("PreDrawHalos","MultiParent_RenderParents",function()
if!shouldRenderParentHalos then return end

 local ent=LocalPlayer():GetEyeTrace().Entity
 if!IsValid(ent)then return end

 local parent=ent:GetParent()

if IsValid(parent)then
 halo.Add({parent},parentHaloColor,haloStrength,haloStrength,haloPasses,true,true)
end

 local childHalos={}

for _,child in pairs(ent:GetChildren())do
 if!IsValid(child)||child:GetClass()=="class CLuaEffect"then continue end

 table.insert(childHalos,child)
end

 if#childHalos>0 then
 halo.Add(childHalos,childHaloColor,haloStrength,haloStrength,haloPasses,true,true)
end
end)

local function onDestroyTool()
shouldRenderAreaSelect=false
 shouldRenderParentHalos=false
end

TOOL.Holster=onDestroyTool
TOOL.OnRemove=onDestroyTool

if isSingleplayer then
 net.Receive("MultiParent_CleanupClientVisuals",onDestroyTool)
end

net.Receive("MultiParent_SendNotification",function()
local selected=net.ReadUInt(MAX_EDICT_BITS)
local notifyText=language.GetPhrase("tool.multi_parent.notify")

notification.AddLegacy(notifyText:format(selected),NOTIFY_GENERIC,5)
end)
