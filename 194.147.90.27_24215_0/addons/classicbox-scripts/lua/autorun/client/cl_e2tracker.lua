-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_e2tracker.lua
local frame
local cbdraw=classicbox.cbdraw
local sortingtype=1

local function AddChips()
local tab={}

for i=1,net.ReadUInt(MAX_EDICT_BITS)do
 table.insert(tab,{net.ReadString(),net.ReadUInt(16),net.ReadUInt(16),net.ReadUInt(MAX_EDICT_BITS),net.ReadPlayer()})
end

 if sortingtype==1 then
 table.sort(tab,function(a,b)
return a[1]<b[1]
end)
elseif sortingtype==2 then
 table.sort(tab,function(a,b)
return(a[5]:IsValid()&&a[5]:Nick()||"???")<(b[5]:IsValid()&&b[5]:Nick()||"???")
end)
elseif sortingtype==3 then
 table.sort(tab,function(a,b)
return a[2]>b[2]
end)
elseif sortingtype==4 then
 table.sort(tab,function(a,b)
return a[3]>b[3]
end)
end

 for _,data in ipairs(tab)do
 frame.scrollpanel:AddPanel(data[1],data[2],data[3],data[4],data[5])
end
end

net.Receive("classicbox_e2tracker",function()
if IsValid(frame)then
 for _,v in ipairs(frame.scrollpanel.chips)do
 v:Remove()
end

 frame.scrollpanel.chips={}
AddChips()

return
 end

 frame=vgui.Create("CBFrame")
frame:SetTitle("E2-чипы")

local width,height=cbdraw.ScreenScale(480),cbdraw.ScreenScaleH(378)
frame:SetSizable(true)
frame:SetMinWidth(width)
frame:SetMinHeight(height)
frame:SetSize(width,height)
frame:Center()
frame:MakePopup()

local sortingtypes={
[1]="Сортировать по названию",
[2]="Сортировать по нику",
[3]="Сортировать по OPS",
[4]="Сортировать по CPU Time"
}

local sortbutton=vgui.Create("CBButton",frame)
sortbutton:SetText(sortingtypes[sortingtype])
sortbutton:SetEnableShadow(true)
sortbutton:DockMargin(0,2,0,0)
sortbutton:Dock(BOTTOM)

function sortbutton:OnMousePressed(keycode)
if keycode==MOUSE_LEFT then
 sortingtype=sortingtype==4&&1||sortingtype+1
 sortbutton:SetText(sortingtypes[sortingtype])
RunConsoleCommand("ulx","e2tracker")
end
 end

 local updatebutton=vgui.Create("CBButton",frame)
updatebutton:SetText("Обновить список")
updatebutton:SetEnableShadow(true)
updatebutton:DockMargin(0,2,0,0)
updatebutton:Dock(BOTTOM)

function updatebutton:OnMousePressed(keycode)
if keycode==MOUSE_LEFT then
 RunConsoleCommand("ulx","e2tracker")
end
 end

 local scrollpanel=vgui.Create("CBScrollPanel",frame)
scrollpanel:Dock(FILL)
scrollpanel.chips={}
frame.scrollpanel=scrollpanel

 local tall=draw.GetFontHeight("CBFont")*3+10
 local has_manage_access=ULib.ucl.query(LocalPlayer(),"ulx e2trackermanage")

function scrollpanel:AddPanel(name,ops,cputime,entindex,ply)
local panel=vgui.Create("CBPanel",scrollpanel)
panel.info={name=name,ops=ops,cputime=cputime,entindex=entindex,ply=ply}
panel:DockMargin(0,0,0,2)
panel:Dock(TOP)
panel:SetHovering(true)
panel:SetChildHover(true)
panel:SetTall(tall)
table.insert(scrollpanel.chips,panel)

local avatar=vgui.Create("AvatarImage",panel)
avatar:DockMargin(5,5,5,5)
avatar:Dock(LEFT)
avatar:SetWide(tall - 10)
avatar:SetCursor("hand")
avatar:SetPlayer(ply,64)

function avatar:OnMousePressed(keycode)
if keycode==MOUSE_LEFT&&ply:IsValid()then
 ply:ShowProfile()
end
 end

 local text=vgui.Create("Panel",panel)
text:DockMargin(5,5,5,5)
text:Dock(FILL)

local nick=string.format("Ник: %s",ply:IsValid()&&ply:Nick()||"???")
name="Название: ".. string.gsub(name,"\n","")
cputime="CPU Time: ".. cputime .. "us"
ops="OPS: ".. ops

 function text:Paint(w,h)
local tW,tH=cbdraw.SimpleText(nick,0,0,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
local tW2,tH2=cbdraw.SimpleText(name,0,tH,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
cbdraw.SimpleText(cputime,0,tH+tH2,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
cbdraw.SimpleText(ops,105,tH+tH2,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
end

 function text:OnMousePressed(keycode)
if keycode==MOUSE_RIGHT&&ply:IsValid()then
 local menu=DermaMenu(false,self)

local button1=menu:AddOption("Скопировать имя",function()if ply:IsValid()then SetClipboardText(ply:Nick())end end)
button1:SetIcon("icon16/user.png")

local button2=menu:AddOption("Скопировать SteamID",function()if ply:IsValid()then SetClipboardText(ply:SteamID())end end)
button2:SetIcon("icon16/information.png")

if has_manage_access then
 menu:AddSpacer()

local button3=menu:AddOption("Просмотреть код",function()RunConsoleCommand("wire_expression_requestcode",entindex)end)
button3:SetIcon("icon16/book_open.png")

local button4=menu:AddOption("Телепортироваться к чипу",function()net.Start("classicbox_e2tracker")net.WriteUInt(3,2)net.WriteUInt(entindex,MAX_EDICT_BITS)net.SendToServer()end)
button4:SetIcon("icon16/arrow_up.png")

local button5=menu:AddOption("Удалить все чипы",function()
net.Start("classicbox_e2tracker")
net.WriteUInt(1,2)
net.WritePlayer(ply)
net.SendToServer()

for _,v in ipairs(scrollpanel.chips)do
 if v.info&&v.info.ply==ply then
 v:Remove()
end
 end
 end)

button5:SetIcon("icon16/cross.png")
end

 menu:Open()
end
 end

 if has_manage_access then
 local button=vgui.Create("CBButton",panel)
button:SetText("Удалить")
button:SetEnableShadow(true)
button:SetMainColor(Color(255,0,0))
button:SetSecondColor(Color(255,50,50))
button:SetRounding(true)
button:DockMargin(5,10,5,10)
button:Dock(RIGHT)

function button:OnMousePressed(keycode)
if keycode==MOUSE_LEFT then
 net.Start("classicbox_e2tracker")
net.WriteUInt(2,2)
net.WriteUInt(entindex,MAX_EDICT_BITS)
net.SendToServer()

panel:Remove()
end
 end
 end
 end

 AddChips()
end)
