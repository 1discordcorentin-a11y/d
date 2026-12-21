-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/cb_query.lua
local rndx=classicbox.rndx

function classicbox.Query(content,title,...)
local window=vgui.Create("CBFrame")
window:SetTitle(title||"Message Title (First Parameter)")
window:SetDraggable(false)
window:ShowCloseButton(false)
window:SetBackgroundBlur(true)
window:SetDrawOnTop(true)

local inner_panel=vgui.Create("Panel",window)

function inner_panel:Paint(w,h)
rndx.Draw(5,0,0,w,h,Color(66,66,66))
end

 local text=vgui.Create("DLabel",inner_panel)
text:SetText(content||"Message Text (Second Parameter)")
text:SetFont("CBFont")
text:SizeToContents()
text:SetContentAlignment(5)
text:SetTextColor(color_white)

local button_panel=vgui.Create("Panel",window)
button_panel:SetTall(30)

local args={...}
local important=istable(args[#args])&&args[#args]||{}

if important then
 local result={}

for _,important_button in ipairs(important)do
 result[important_button]=true
 end

 important=result
 args[#args]=nil
 end

 local x=5
 local options=0

 for k=1,8,2 do
 local txt=args[k]
if txt==nil then break end

 local func=args[k+1]||function()end

 local button=vgui.Create("CBButton",button_panel)
button:SetRounding(true)
button:SetEnableShadow(true)
button:SetText(txt)
button:SizeToContents()
button:SetTall(20)
button:SetWide(button:GetWide()+20)
button:SetPos(x,5)

function button:OnMousePressed(key)
if key==MOUSE_LEFT&&!self.Locked then
 window:Close()
func()
end
 end

 if important[(k+1)/ 2]then
 local unlock_time=SysTime()+3
 local paint_over=button.PaintOver

 button.Locked=true
 button:SetHovering(false)
button:SetCursor("no")

function button:PaintOver(w,h)
paint_over(self,w,h)

local lock_left=unlock_time - SysTime()

if lock_left<=0 then
 self.Locked=false
 self:SetHovering(true)
self:SetCursor("hand")
self.PaintOver=paint_over
 return
 end

 local x,y=self:LocalToScreen(0,0)
render.SetScissorRect(x+w*(1 - lock_left/ 3),y,x+w,y+h,true)
rndx.Draw(self:GetRoundingScale(),0,0,w,h,Color(0,0,0,150))
render.SetScissorRect(0,0,0,0,false)
end
 end

 x=x+button:GetWide()+5
 button_panel:SetWide(x)

options=options+1
 end

 local w,h=text:GetSize()
w=math.max(w,button_panel:GetWide())

window:SetSize(w+50,h+25+45+10)
window:Center()

inner_panel:StretchToParent(5,25,5,35)
text:StretchToParent(5,5,5,5)

button_panel:CenterHorizontal()
button_panel:AlignBottom(3)

window:MakePopup()

if options==0 then
 window:Close()
Error("Derma_Query: Created Query with no Options!?")
return nil
 end

 return window
end

function classicbox.StringRequest(title,content,default,confirm,cancel,confirm_text,cancel_text)
local window=vgui.Create("CBFrame")
window:SetTitle(title||"Message Title (First Parameter)")
window:SetDraggable(false)
window:ShowCloseButton(false)
window:SetBackgroundBlur(true)
window:SetDrawOnTop(true)

local inner_panel=vgui.Create("Panel",window)

function inner_panel:Paint(w,h)
rndx.Draw(5,0,0,w,h,Color(66,66,66))
end

 local text=vgui.Create("DLabel",inner_panel)
text:SetText(content||"Message Text (Second Parameter)")
text:SetFont("CBFont")
text:SizeToContents()
text:SetContentAlignment(5)
text:SetTextColor(color_white)

local text_entry=vgui.Create("DTextEntry",inner_panel)
text_entry:SetText(default||"")

function text_entry:OnEnter()
window:Close()
confirm(text_entry:GetValue())
end

 local button_panel=vgui.Create("Panel",window)
button_panel:SetTall(30)

local button=vgui.Create("CBButton",button_panel)
button:SetRounding(true)
button:SetEnableShadow(true)
button:SetText(confirm_text||"#dialog.ok")
button:SizeToContents()
button:SetTall(20)
button:SetWide(button:GetWide()+20)
button:SetPos(5,5)

function button:OnMousePressed(key)
if key==MOUSE_LEFT then
 window:Close()
confirm(text_entry:GetValue())
end
 end

 local button_cancel=vgui.Create("CBButton",button_panel)
button_cancel:SetRounding(true)
button_cancel:SetEnableShadow(true)
button_cancel:SetText(cancel_text||"#dialog.cancel")
button_cancel:SizeToContents()
button_cancel:SetTall(20)
button_cancel:SetWide(button:GetWide())
button_cancel:SetPos(5,5)
button_cancel:MoveRightOf(button,5)

function button_cancel:OnMousePressed(key)
if key==MOUSE_LEFT then
 window:Close()

if cancel then
 cancel(text_entry:GetValue())
end
 end
 end

 button_panel:SetWide(button:GetWide()+5+button_cancel:GetWide()+10)

local w,h=text:GetSize()
w=math.max(w,400)

window:SetSize(w+50,h+25+75+10)
window:Center()

inner_panel:StretchToParent(5,25,5,35)

text:StretchToParent(5,5,5,30)

text_entry:StretchToParent(5,nil,5,nil)
text_entry:AlignBottom(5)

text_entry:RequestFocus()
text_entry:SelectAllText(true)

button_panel:CenterHorizontal()
button_panel:AlignBottom(3)

window:MakePopup()

return window
end
