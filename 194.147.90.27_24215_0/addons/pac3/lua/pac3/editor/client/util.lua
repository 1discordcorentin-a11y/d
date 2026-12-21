-- oink.industries
-- lua source: addons/pac3/lua/pac3/editor/client/util.lua
pace.util={}

local surface=surface
local math=math

local white=surface.GetTextureID("gui/center_gradient.vtf")

function pace.util.DrawLine(x1,y1,x2,y2,w,skip_tex)
w=w||1
 if!skip_tex then surface.SetTexture(white)end

 local dx,dy=x1-x2,y1 - y2
 local ang=math.atan2(dx,dy)
local dst=math.sqrt((dx*dx)+(dy*dy))

x1=x1 - dx*0.5
 y1=y1 - dy*0.5

 surface.DrawTexturedRectRotated(x1,y1,w,dst,math.deg(ang))
end

function pace.util.FastDistance(x1,y1,z1,x2,y2,z2)
return math.sqrt((x2 - x1)^2+(y2 - y1)^2+(z2 - z1)^2)
end

function pace.util.FastDistance2D(x1,y1,x2,y2)
return math.sqrt((x2 - x1)^2+(y2 - y1)^2)
end

local function isUpperCase(charIn)
return
 charIn=='A'||
charIn=='B'||
charIn=='C'||
charIn=='D'||
charIn=='E'||
charIn=='F'||
charIn=='G'||
charIn=='H'||
charIn=='I'||
charIn=='J'||
charIn=='K'||
charIn=='L'||
charIn=='M'||
charIn=='N'||
charIn=='O'||
charIn=='P'||
charIn=='Q'||
charIn=='R'||
charIn=='S'||
charIn=='T'||
charIn=='U'||
charIn=='V'||
charIn=='W'||
charIn=='X'||
charIn=='Y'||
charIn=='Z'
end

function pace.util.FriendlyName(strIn)
local prevChar
 local outputTab={}
local iterableArray=string.Explode('',strIn)

for i,charIn in ipairs(iterableArray)do
 if!prevChar&&!isUpperCase(charIn)||prevChar==' '&&!isUpperCase(charIn)then
 prevChar=string.upper(charIn)
table.insert(outputTab,prevChar)
elseif charIn=='_'then
 iterableArray[i]=' '
prevChar=' '
table.insert(outputTab,' ')
elseif isUpperCase(charIn)then
 if prevChar=='_'&&(!iterableArray[i+1]||isUpperCase(iterableArray[i+1]))then
 if charIn=='L'then
 prevChar=' '
table.insert(outputTab,'Left ')
elseif charIn=='R'then
 prevChar=' '
table.insert(outputTab,'Right ')



else
 prevChar=charIn
 table.insert(outputTab,charIn)
end
 elseif!isUpperCase(prevChar)then
 prevChar=charIn
 table.insert(outputTab,' ')
table.insert(outputTab,charIn)
else
 prevChar=charIn
 table.insert(outputTab,charIn)
end
 else
 local condUpper=
charIn=='m'&&iterableArray[i+1]=='p'&&iterableArray[i - 1]==' '||
charIn=='p'&&iterableArray[i - 1]=='m'&&iterableArray[i - 2]==' '||
charIn=='w'&&(iterableArray[i - 1]=='C'||iterableArray[i - 1]=='c')||
charIn=='c'&&iterableArray[i+1]=='w'||
charIn=='i'&&(iterableArray[i - 1]=='C'||iterableArray[i - 1]=='c')||
charIn=='c'&&iterableArray[i+1]=='i'||
(charIn=='x'||charIn=='y'||charIn=='z')&&!iterableArray[i+1]&&iterableArray[i - 1]==' '

if condUpper then
 prevChar=string.upper(charIn)
table.insert(outputTab,prevChar)
else
 prevChar=charIn
 table.insert(outputTab,charIn)
end
 end
 end

 return table.concat(outputTab,'')
end


function pace.MessagePrompt(strText,strTitle,strButtonText)

local Window=vgui.Create("DFrame")
Window:SetTitle(strTitle||"Message")
Window:SetDraggable(false)
Window:ShowCloseButton(false)
Window:SetBackgroundBlur(true)
Window:SetDrawOnTop(true)
Window:SetSizable(true)
Window:SetTall(300)
Window:SetWide(500)
Window:Center()

Window.OnRemove=function()
hook.Remove("Think","pace_modal_escape")
end

 hook.Add("Think","pace_modal_escape",function()
if input.IsKeyDown(KEY_ESCAPE)then
 if Window:IsValid()then
 Window:Remove()
end
 end
 end)

local DScrollPanel=vgui.Create("DScrollPanel",Window)
DScrollPanel:Dock(FILL)

local Text=DScrollPanel:Add("DLabel")
Text:SetText(strText||"Message Text")
Text:SetTextColor(color_white)
Text:Dock(FILL)
Text:SetAutoStretchVertical(true)
Text:SetWrap(true)

local Button=vgui.Create("DButton",Window)
Button:SetText(strButtonText||"OK")
Button:Dock(BOTTOM)
Button:SetTall(20)
Button:SetPos(5,5)
Button.DoClick=function()Window:Close()end

 Window:MakePopup()
Window:DoModal()

Window:InvalidateLayout(true)

return Window
end

function pace.MultilineStringRequest(strTitle,strText,strDefaultText,fnEnter,fnCancel,strButtonText,strButtonCancelText)
if IsValid(pace.last_modal)then pace.last_modal:Remove()end
 local Window=vgui.Create("DFrame")
pace.last_modal=Window
 Window:SetTitle(strTitle||"Message Title (First Parameter)")
Window:SetDraggable(false)
Window:ShowCloseButton(false)
Window:SetBackgroundBlur(true)
Window:SetDrawOnTop(true)
Window:SetSize(400,400)

local InnerPanel=vgui.Create("DPanel",Window)
InnerPanel:SetPaintBackground(false)
InnerPanel:Dock(FILL)

local Text=vgui.Create("DLabel",InnerPanel)
Text:SetText(strText||"Message Text (Second Parameter)")
Text:SizeToContents()
Text:SetContentAlignment(5)
Text:SetTextColor(color_white)
Text:Dock(TOP)

local TextEntry=vgui.Create("DTextEntry",InnerPanel)
TextEntry:SetText(strDefaultText||"")
TextEntry:SetMultiline(true)
TextEntry:Dock(FILL)
TextEntry:SetUpdateOnType(true)
TextEntry.OnChange=function(self)self:SetText(self:GetValue():gsub("\t","    "))end
 TextEntry.OnEnter=function()Window:Close()fnEnter(TextEntry:GetValue())end

 local ButtonPanel=vgui.Create("DPanel",Window)
ButtonPanel:SetTall(30)
ButtonPanel:SetPaintBackground(false)
ButtonPanel:Dock(BOTTOM)

local Button=vgui.Create("DButton",ButtonPanel)
Button:SetText(strButtonText||"OK")
Button:SizeToContents()
Button:SetTall(20)
Button:SetWide(Button:GetWide()+20)
Button:SetPos(5,5)
Button.DoClick=function()Window:Close()fnEnter(TextEntry:GetValue())end

 local ButtonCancel=vgui.Create("DButton",ButtonPanel)
ButtonCancel:SetText(strButtonCancelText||"Cancel")
ButtonCancel:SizeToContents()
ButtonCancel:SetTall(20)
ButtonCancel:SetWide(Button:GetWide()+20)
ButtonCancel:SetPos(5,5)
ButtonCancel.DoClick=function()Window:Close()if fnCancel then fnCancel(TextEntry:GetValue())end end
 ButtonCancel:MoveRightOf(Button,5)

ButtonPanel:SetWide(Button:GetWide()+5+ButtonCancel:GetWide()+10)

Window:MakePopup()
Window:DoModal()
Window:Center()

return Window

end
