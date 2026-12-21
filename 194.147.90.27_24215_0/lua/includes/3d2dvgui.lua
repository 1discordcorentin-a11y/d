-- oink.industries
-- lua source: lua/includes/3d2dvgui.lua
























local origin=Vector(0,0,0)
local angle=Angle(0,0,0)
local normal=Vector(0,0,0)
local scale=0
local maxrange=0


local function getCursorPos()
local p=util.IntersectRayWithPlane(LocalPlayer():EyePos(),LocalPlayer():GetAimVector(),origin,normal)

if!p then return end
 if WorldToLocal(LocalPlayer():GetShootPos(),Angle(0,0,0),origin,angle).z<0 then return end

 if maxrange>0&&p:Distance(LocalPlayer():EyePos())>maxrange then
 return
 end

 local pos=WorldToLocal(p,Angle(0,0,0),origin,angle)

return pos.x,-pos.y
end

local function getParents(pnl)
local parents={}
local parent=pnl:GetParent()

while parent do
 table.insert(parents,parent)
parent=parent:GetParent()
end

 return parents
end

local function absolutePanelPos(pnl)
local x,y=pnl:GetPos()
local parents=getParents(pnl)

for _,parent in ipairs(parents)do
 local px,py=parent:GetPos()
x=x+px
 y=y+py
 end

 return x,y
end

local function pointInsidePanel(pnl,x,y)
local px,py=absolutePanelPos(pnl)
local sx,sy=pnl:GetSize()
if!x||!y then return end
 x=x/ scale
 y=y/ scale

 return pnl:IsVisible()&&x>=px&&y>=py&&x<=px+sx&&y<=py+sy
end


local inputWindows={}
local usedpanel={}

local function isMouseOver(pnl)
return pointInsidePanel(pnl,getCursorPos())
end

local function postPanelEvent(pnl,event,...)
if!IsValid(pnl)||!pnl:IsVisible()||!pointInsidePanel(pnl,getCursorPos())then return false end
 local handled=false

 for i,child in pairs(table.Reverse(pnl:GetChildren()))do
 if!child:IsMouseInputEnabled()then continue end

 if postPanelEvent(child,event,...)then
 handled=true
 break
 end
 end

 if!handled&&pnl[event]then
 pnl[event](pnl,...)

usedpanel[pnl]={...}

return true
 else
 return false
 end
end


local function checkHover(pnl,x,y,found)
if!(x&&y)then
 x,y=getCursorPos()
end

 local validchild=false

 for c,child in pairs(table.Reverse(pnl:GetChildren()))do
 if!child:IsMouseInputEnabled()then continue end
 local check=checkHover(child,x,y,found||validchild)

if check then
 validchild=true
 end
 end

 if found then
 if pnl.Hovered then
 pnl.Hovered=false

 if pnl.OnCursorExited then
 pnl:OnCursorExited()
end
 end
 else
 if!validchild&&pointInsidePanel(pnl,x,y)then
 pnl.Hovered=true

 if pnl.OnCursorEntered then
 pnl:OnCursorEntered()
end

 return true
 else
 pnl.Hovered=false

 if pnl.OnCursorExited then
 pnl:OnCursorExited()
end
 end
 end

 return false
end


hook.Add("KeyPress","VGUI3D2DMousePress",function(_,key)
if key==IN_USE then
 for pnl in pairs(inputWindows)do
 if IsValid(pnl)then
 origin=pnl.Origin
 scale=pnl.Scale
 angle=pnl.Angle
 normal=pnl.Normal
 local inputKey=input.IsKeyDown(KEY_LSHIFT)&&MOUSE_RIGHT||MOUSE_LEFT
 postPanelEvent(pnl,"OnMousePressed",inputKey)
end
 end
 end
end)

hook.Add("KeyRelease","VGUI3D2DMouseRelease",function(_,key)
if key==IN_USE then
 for pnl,pnlKey in pairs(usedpanel)do
 if IsValid(pnl)then
 origin=pnl.Origin
 scale=pnl.Scale
 angle=pnl.Angle
 normal=pnl.Normal

 if pnl["OnMouseReleased"]then
 pnl["OnMouseReleased"](pnl,pnlKey[1])
end

 usedpanel[pnl]=nil
 end
 end
 end
end)

function vgui.Start3D2D(pos,ang,res)
origin=pos
 scale=res
 angle=ang
 normal=ang:Up()
maxrange=0
 cam.Start3D2D(pos,ang,res)
end

function vgui.MaxRange3D2D(range)
maxrange=isnumber(range)&&range||0
end

function vgui.IsPointingPanel(pnl)
origin=pnl.Origin
 scale=pnl.Scale
 angle=pnl.Angle
 normal=pnl.Normal

 return pointInsidePanel(pnl,getCursorPos())
end

local Panel=FindMetaTable("Panel")

function Panel:Paint3D2D()
if!self:IsValid()then return end

 inputWindows[self]=true

 local oldMouseX=gui.MouseX
 local oldMouseY=gui.MouseY
 local cx,cy=getCursorPos()

function gui.MouseX()
return(cx||0)/ scale
 end

 function gui.MouseY()
return(cy||0)/ scale
 end


 if self.Think&&!self.OThink then
 self.OThink=self.Think

 self.Think=function()
origin=self.Origin
 scale=self.Scale
 angle=self.Angle
 normal=self.Normal
 self:OThink()
end
 end


 local _,tab=checkHover(self)

self.Origin=origin
 self.Scale=scale
 self.Angle=angle
 self.Normal=normal

 self:SetPaintedManually(false)
self:PaintManual()
self:SetPaintedManually(true)
gui.MouseX=oldMouseX
 gui.MouseY=oldMouseY
end

function vgui.End3D2D()
cam.End3D2D()
end
