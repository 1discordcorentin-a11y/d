-- oink.industries
-- lua source: lua/vgui/propselect.lua

local PANEL={}

local border=0
local border_w=8
local matHover=Material("gui/ps_hover.png","nocull")
local boxHover=GWEN.CreateTextureBorder(border,border,64 - border*2,64 - border*2,border_w,border_w,border_w,border_w,matHover)


local function HighlightedButtonPaint(self,w,h)

boxHover(0,0,w,h,color_white)

end

function PANEL:Init()



self.List=vgui.Create("DPanelList",self)
self.List:EnableHorizontal(true)
self.List:EnableVerticalScrollbar()
self.List:SetSpacing(1)
self.List:SetPadding(3)

Derma_Hook(self.List,"Paint","Paint","Panel")

self.Controls={}
self.Height=2

end

function PANEL:AddModel(model,ConVars)
if ConVars&&!istable(ConVars)then
 ErrorNoHaltWithStack("bad argument #2 to 'PropSelect.AddModel' (table expected, got ".. type(ConVars).. ")")
ConVars=nil
 end


 local Icon=vgui.Create("SpawnIcon",self)
Icon:SetModel(model)
Icon:SetTooltip(model)
Icon.Model=model
 Icon.Value=model
 Icon.ConVars=ConVars||{}

local ConVarName=self:ConVar()


Icon.DoClick=function(pnl)
self:SelectModel(pnl)

self:OnSelect(pnl.Model,pnl)

for k,v in pairs(pnl.ConVars)do
 LocalPlayer():ConCommand(Format("%s \"%s\"\n",k,v))
end


 if ConVarName then LocalPlayer():ConCommand(Format("%s \"%s\"\n",ConVarName,model))end
 end
 Icon.OpenMenu=function(button)
self:OnRightClick(button)
end


 self.List:AddItem(Icon)
table.insert(self.Controls,Icon)

return Icon
end

function PANEL:AddModelEx(value,model,skin)

local icon=vgui.Create("SpawnIcon",self)
icon:SetModel(model,skin)
icon:SetTooltip(model)
icon.Model=model
 icon.Value=value
 icon.ConVars={}

local ConVarName=self:ConVar()


icon.DoClick=function(pnl)
self:SelectModel(pnl)

self:OnSelect(pnl.Model,pnl)

if ConVarName then LocalPlayer():ConCommand(Format("%s \"%s\"\n",ConVarName,icon.Value))end
 end
 icon.OpenMenu=function(button)
self:OnRightClick(button)
end


 self.List:AddItem(icon)
table.insert(self.Controls,icon)

return icon
end

function PANEL:Clear()

for k,icon in pairs(self.Controls)do
 icon:Remove()
self.Controls[k]=nil
 end

 self.List:CleanList()
self.SelectedIcon=nil
 self.OldSelectedPaintOver=nil

end

function PANEL:ControlValues(kv)

self.BaseClass.ControlValues(self,kv)

self.Height=kv.height||2




 if kv.models then
 for k,v in SortedPairs(kv.models)do
 self:AddModel(k,v)
end
 end




 if kv.modelstable then
 local tmp={}
for k,v in SortedPairsByMemberValue(kv.modelstable,"model")do
 tmp[ k]=v.model:lower()..(v.skin||0)
end

 for k,v in SortedPairsByValue(tmp)do
 v=kv.modelstable[ k]
self:AddModelEx(k,v.model,v.skin||0)
end
 end

 self:InvalidateLayout(true)

end

function PANEL:PerformLayout(w,h)

local y=self.BaseClass.PerformLayout(self,w,h)

if self.Height>=1 then
 local Height=(64+self.List:GetSpacing())*math.max(self.Height,1)+self.List:GetPadding()*2 - self.List:GetSpacing()

self.List:SetPos(0,y)
self.List:SetSize(self:GetWide(),Height)

y=y+Height

 self:SetTall(y+5)
else
 self.List:SetWide(self:GetWide())
self.List:SizeToChildren(false,true)
self:SetTall(self.List:GetTall()+5)
end

end

function PANEL:FindModelByValue(value)

for k,icon in pairs(self.Controls)do
 if icon.Model==value||icon.Value==value then return icon end
 end

end

function PANEL:SelectModel(icon)


if self.SelectedIcon then
 self.SelectedIcon.PaintOver=self.OldSelectedPaintOver
 end


 self.OldSelectedPaintOver=icon.PaintOver
 icon.PaintOver=HighlightedButtonPaint
 self.SelectedIcon=icon
 self.CurrentValue=icon.Value

end

function PANEL:FindAndSelectButton(value)

local icon=self:FindModelByValue(value)
if!icon then return end

 self:SelectModel(icon)

end

function PANEL:TestForChanges()

local cvar=self:ConVar()
if!cvar then return end

 local value=GetConVarString(cvar)
if value==self.CurrentValue then return end

 self:FindAndSelectButton(value)

end

function PANEL:OnSelect(material,pnl)



end

function PANEL:OnRightClick(button)



local menu=DermaMenu()
menu:AddOption("#spawnmenu.menu.copy",function()SetClipboardText(button.Model)end):SetIcon("icon16/page_copy.png")
menu:Open()

end

vgui.Register("PropSelect",PANEL,"ContextBase")
