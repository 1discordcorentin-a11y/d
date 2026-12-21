-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_newscoreboard.lua
local cbdraw=classicbox.cbdraw
local rndx=classicbox.rndx

local color_red=Color(255,0,0)
local color_orange=Color(255,125,0)
local color_green=Color(0,255,0)

local ranks={
superadmin={"Суперадмин",Color(255,155,0)},
admin_main={"Главный админ",Color(255,75,0)},
admin_senior={"Админ",Color(255,75,0)},
admin={"Модератор",Color(0,200,155)},
eventologist={"Ивентолог",Color(255,0,100)},
user={"Игрок",Color(255,255,100)}
}

cbdraw.CreateFont("ScoreboardNick",{
font="Roboto",
extended=true,
size=16,
shadow=true
},1)

local scoreboard_base
local showtabimages=CreateClientConVar("classicbox_showtabimages","1")
local autofocus=CreateClientConVar("classicbox_autofocus","0")

local function Scoreboard(show)
if!show&&IsValid(scoreboard_base)then
 scoreboard_base:AlphaTo(0,0.1,0,function()
if IsValid(scoreboard_base)then
 scoreboard_base:Remove()
end
 end)

return
 end

 if IsValid(scoreboard_base)then
 scoreboard_base:Remove()
end

 scoreboard_base=vgui.Create("Panel")
scoreboard_base:SetAlpha(0)
scoreboard_base:AlphaTo(255,0.1,0)
scoreboard_base:SetSize(cbdraw.ScreenScale(480*1.6),cbdraw.ScreenScaleH(486*1.25))
scoreboard_base:Center()

if autofocus:GetBool()then
 scoreboard_base:MakePopup()
scoreboard_base:SetKeyboardInputEnabled(false)
end

 local scoreboard=vgui.Create("CBScrollPanel",scoreboard_base)
scoreboard:SetBackgroundColor(color_transparent)
scoreboard:DockMargin(2,0,2,2)
scoreboard:Dock(FILL)

function scoreboard_base:Paint(w,h)
h=math.min(h,h -(scoreboard:GetTall()- scoreboard:GetCanvas():GetTall()))

surface.SetDrawColor(44,44,44)
rndx.Draw(5,0,0,w,h,nil,rndx.MANUAL_COLOR)

surface.SetDrawColor(0,0,0)
rndx.DrawOutlined(5,0,0,w,h,nil,1,rndx.MANUAL_COLOR)
end

 local AddPlayerPanel
 local sort_key=nil
 local sort_desc=true

 local sort_functions={
nick=function(ply)return string.lower(ply:Nick())end,
ping=function(ply)return ply:Ping()end,
time=function(ply)return ply:GetUTimeTotalTime()end,
mode=function(ply)return ply:HasBuildMode()&&1||0 end,
kd=function(ply)return ply:Frags()end
}

local function SortPlayers(players)
if sort_key then
 local sort_func=sort_functions[sort_key]

table.sort(players,function(a,b)
if sort_desc then
 return sort_func(a)>sort_func(b)
else
 return sort_func(a)<sort_func(b)
end
 end)
else
 table.sort(players,function(a,b)return a:GetUTimeTotalTime()>b:GetUTimeTotalTime()end)
end
 end

 local function ApplySort()
for _,panel in ipairs(scoreboard:GetCanvas():GetChildren())do
 panel:Remove()
end

 local players=player.GetAll()
SortPlayers(players)

for _,ply in ipairs(players)do
 AddPlayerPanel(ply)
end
 end

 local function AddColumn(parent,sort_id)
local column=vgui.Create("DLabel",parent)
column:SetWide(cbdraw.ScreenScale(70))
column:Dock(RIGHT)

if sort_id then
 column:SetMouseInputEnabled(true)
column:SetCursor("hand")

function column:Paint(w,h)
surface.SetDrawColor(0,0,0,25)
surface.DrawLine(0,0,0,h)
local tW=cbdraw.SimpleText(self:GetText(),w/ 2,h/ 2,self:GetTextColor(),"CBFont","CBFont_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

if sort_key==sort_id then
 local x,y=w/ 2+tW/ 2+8,h/ 2

 surface.SetDrawColor(255,255,255)
draw.NoTexture()

if sort_desc then
 surface.DrawPoly({{x=x - 4,y=y - 2},{x=x+4,y=y - 2},{x=x,y=y+3}})
else
 surface.DrawPoly({{x=x,y=y - 3},{x=x+4,y=y+2},{x=x - 4,y=y+2}})
end
 end

 return true
 end

 function column:OnMousePressed(keycode)
if keycode==MOUSE_LEFT then
 if sort_key==sort_id then
 sort_desc=!sort_desc
 else
 sort_key=sort_id
 sort_desc=true
 end

 ApplySort()
end
 end
 else
 function column:Paint(w,h)
surface.SetDrawColor(0,0,0,25)
surface.DrawLine(0,0,0,h)
cbdraw.SimpleText(self:GetText(),w/ 2,h/ 2,self:GetTextColor(),"CBFont","CBFont_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
return true
 end
 end

 return column
 end

 local header=vgui.Create("DLabel",scoreboard_base)
header:SetMouseInputEnabled(true)
header:SetCursor("hand")
header:SetTall(header:GetTall()+2)
header:Dock(TOP)

function header:Think()
local vbar=scoreboard:GetVBar()
local padding_new=vbar:IsVisible()&&vbar:GetWide()+2||2
 local _,_,padding_old=self:GetDockPadding()

if padding_new~=padding_old then
 self:DockPadding(0,0,padding_new,0)
self:InvalidateLayout()
end
 end

 local ping_column=AddColumn(header,"ping")
ping_column:SetText("Пинг")

local timeplayed_column=AddColumn(header,"time")
timeplayed_column:SetText("Время")

local mode_column=AddColumn(header,"mode")
mode_column:SetText("Режим")

local kd_column=AddColumn(header,"kd")
kd_column:SetText("K/D")

function header:Paint(w,h)
local tW=cbdraw.SimpleText(self:GetText(),5,h/ 2,self:GetTextColor(),"CBFont","CBFont_Shadow",5,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)

if sort_key=="nick"then
 local x,y=5+(tW||0)+10,h/ 2

 surface.SetDrawColor(255,255,255)
draw.NoTexture()

if sort_desc then
 surface.DrawPoly({{x=x - 4,y=y - 2},{x=x+4,y=y - 2},{x=x,y=y+3}})
else
 surface.DrawPoly({{x=x,y=y - 3},{x=x+4,y=y+2},{x=x - 4,y=y+2}})
end
 end

 return true
 end

 function header:OnMousePressed(keycode)
if keycode==MOUSE_LEFT then
 if sort_key=="nick"then
 sort_desc=!sort_desc
 else
 sort_key="nick"
sort_desc=false
 end

 ApplySort()
end
 end

 local moderators_count=0

 for _,ply in player.Iterator()do
 if ply:IsAdmin()then
 moderators_count=moderators_count+1
 end
 end

 header:SetText(string.format("Игрок (%i игроков, %i модераторов)",player.GetCount(),moderators_count))

local commands_access={}
local local_player=LocalPlayer()
CAMI.PlayerHasAccess(local_player,"ulx ban",function(bool)if bool then commands_access["ulx ban"]=true end end)
CAMI.PlayerHasAccess(local_player,"ulx jail",function(bool)if bool then commands_access["ulx jail"]=true end end)
CAMI.PlayerHasAccess(local_player,"ulx kick",function(bool)if bool then commands_access["ulx kick"]=true end end)
CAMI.PlayerHasAccess(local_player,"ulx mute",function(bool)if bool then commands_access["ulx mute"]=true end end)
CAMI.PlayerHasAccess(local_player,"ulx gag",function(bool)if bool then commands_access["ulx gag"]=true end end)
CAMI.PlayerHasAccess(local_player,"ulx goto",function(bool)if bool then commands_access["ulx goto"]=true end end)
CAMI.PlayerHasAccess(local_player,"ulx bring",function(bool)if bool then commands_access["ulx bring"]=true end end)
CAMI.PlayerHasAccess(local_player,"ulx return",function(bool)if bool then commands_access["ulx return"]=true end end)
CAMI.PlayerHasAccess(local_player,"FSpectate",function(bool)if bool then commands_access["FSpectate"]=true end end)
CAMI.PlayerHasAccess(local_player,"CPP_Cleanup",function(bool)if bool then commands_access["CPP_Cleanup"]=true end end)

function AddPlayerPanel(ply)
local basepanel=vgui.Create("Panel",scoreboard)
basepanel:DockMargin(0,0,0,2)
basepanel:Dock(TOP)

function basepanel:Think()
if!ply:IsValid()then
 self:Remove()
end
 end

 local img_url=showtabimages:GetBool()&&ply:GetCBString("player_tabimage",false)

if img_url then
 local img_background=vgui.Create("HTML",basepanel)
img_background:SetHTML("<style>body,html{margin:0;padding:0}img{width:100vw;height:100vh;object-fit:cover;display:block}</style><img src=\"".. string.gsub(img_url,"\"","&quot;").. "\">")

function basepanel:PerformLayout(w,h)
img_background:SetSize(w,h)
end

 function img_background:OnDocumentReady()
function img_background:Think()
if scoreboard_base:GetAlpha()~=255 then
 self:RunJavascript("document.querySelector(\"img\").style.opacity = \"".. scoreboard_base:GetAlpha()/ 255 .. "\";")
end
 end
 end
 end

 local basetall=cbdraw.ScreenScaleH(38)
basepanel:SetTall(basetall)

local panel=vgui.Create("Panel",basepanel)
panel:SetTall(basetall)
panel:Dock(TOP)

local avatar=vgui.Create("AvatarImage",panel)
avatar:Dock(LEFT)
avatar:SetWidth(basetall)
avatar:SetCursor("hand")
avatar:SetPlayer(ply,64)

function avatar:OnMousePressed(keycode)
if keycode==MOUSE_LEFT then
 ply:ShowProfile()
end
 end

 local nick=vgui.Create("DLabel",panel)
nick:DockMargin(5,0,0,0)
nick:Dock(FILL)

function nick:Paint(w,h)
if!ply:IsValid()then
 return
 end

 local nickname=ec_markup.CachePlayer("ScoreBoard",ply,function()
return ec_markup.Parse(ply:RichNick(),nil,true,color_white,"ScoreboardNick","ScoreboardNick_Shadow")
end)

nickname:Draw(0,h/ 2 - nickname:GetTall()/ 2)
return true
 end

 local ping=AddColumn(panel)
local ping_delay=0

 function ping:Think()
if CurTime()<ping_delay||!ply:IsValid()then
 return
 end

 local player_ping=ply:Ping()
ping:SetText(player_ping .. "ms")

if player_ping>=150 then
 ping:SetTextColor(color_red)
elseif player_ping>100 then
 ping:SetTextColor(color_orange)
else
 ping:SetTextColor(color_green)
end

 ping_delay=CurTime()+1
 end

 ping:Think()

local timeplayed=AddColumn(panel)
timeplayed:SetText(math.floor(ply:GetUTimeTotalTime()/ 3600).. "ч")

local mode=AddColumn(panel)
mode:SetText(ply:HasBuildMode()&&"Билд"||"ПВП")

local kd=AddColumn(panel)
kd:SetText(math.max(ply:Frags(),0).. "/".. math.max(ply:Deaths(),0))

local function ContextMenu(keep_open,parent)
local menu=DermaMenu(keep_open,parent)

local copyname=menu:AddOption("Скопировать ник",function()SetClipboardText(ply:Nick())end)
copyname:SetIcon("icon16/user.png")

local copysteamid=menu:AddOption("Скопировать SteamID",function()SetClipboardText(ply:SteamID())end)
copysteamid:SetIcon("icon16/information.png")

if local_player~=ply then
 local ismuted=ply:IsMuted()
local mutebutton=menu:AddOption(ismuted&&"Размутить"||"Замутить",function()ply:SetMuted(!ismuted)end)
mutebutton:SetText((ismuted&&"Размутить"||"Замутить").. " (".. math.Round(ply:GetVoiceVolumeScale()*100).. "%)")
mutebutton:SetIcon(ismuted&&"icon16/sound_mute.png"||"icon16/sound.png")

function mutebutton:OnMouseWheeled(scrolldelta)
local oldscale=math.floor(ply:GetVoiceVolumeScale()*100)
oldscale=math.Round(oldscale/ 5)*5

 ply:SetVoiceVolumeScale((oldscale+(scrolldelta*5))/ 100)
self:SetText((ismuted&&"Размутить"||"Замутить").. " (".. math.Round(ply:GetVoiceVolumeScale()*100).. "%)")

return true
 end

 menu:AddSpacer()

if commands_access["FSpectate"]then
 local spectatecontext=menu:AddOption("Наблюдать за игроком",function()RunConsoleCommand("FSpectate",ply:UserID())end)
spectatecontext:SetIcon("icon16/eye.png")
end

 if commands_access["ulx ban"]||commands_access["ulx jail"]||commands_access["ulx kick"]||commands_access["ulx mute"]||commands_access["ulx gag"]then
 local steamid=ply:SteamID()
local submenu,punishcontext=menu:AddSubMenu("Выдать наказание игроку")
punishcontext:SetIcon("icon16/shield.png")

if commands_access["ulx ban"]then
 local bancontext=submenu:AddOption("Забанить игрока",function()
classicbox.StringRequest("Бан","Введите время бана","",function(time)
classicbox.StringRequest("Бан","Введите причину бана","",function(reason)
RunConsoleCommand("ulx","ban","$".. steamid,time,reason)
end)
end)
end)

bancontext:SetIcon("icon16/delete.png")
end

 if commands_access["ulx jail"]then
 local jailcontext=submenu:AddOption("Заджайлить игрока",function()
classicbox.StringRequest("Джайл","Введите время джайла","",function(time)
classicbox.StringRequest("Джайл","Введите причину джайла","",function(reason)
RunConsoleCommand("ulx","jailtp","$".. steamid,time,reason)
end)
end)
end)

jailcontext:SetIcon("icon16/door_open.png")
end

 if commands_access["ulx kick"]then
 local kickcontext=submenu:AddOption("Кикнуть игрока",function()
classicbox.StringRequest("Кик","Введите причину кика","",function(reason)
RunConsoleCommand("ulx","kick","$".. steamid,reason)
end)
end)

kickcontext:SetIcon("icon16/disconnect.png")
end

 if commands_access["ulx mute"]then
 local mutecontext=submenu:AddOption("Замутить игрока",function()
classicbox.StringRequest("Мут","Введите время мута","",function(time)
classicbox.StringRequest("Мут","Введите причину мута","",function(reason)
RunConsoleCommand("ulx","mute","$".. steamid,time,reason)
end)
end)
end)

mutecontext:SetIcon("icon16/comment_delete.png")
end

 if commands_access["ulx gag"]then
 local gagcontext=submenu:AddOption("Загагать игрока",function()
classicbox.StringRequest("Гаг","Введите время гага","",function(time)
classicbox.StringRequest("Гаг","Введите причину гага","",function(reason)
RunConsoleCommand("ulx","gag","$".. steamid,time,reason)
end)
end)
end)

gagcontext:SetIcon("icon16/sound_mute.png")
end
 end

 if commands_access["ulx goto"]then
 local gotocontext=menu:AddOption("Телепортироваться к игроку",function()RunConsoleCommand("ulx","goto","$".. ply:SteamID())end)
gotocontext:SetIcon("icon16/arrow_up.png")
else
 local requestgotocontext=menu:AddOption("Отправить запрос на телепортацию",function()RunConsoleCommand("ulx","requestgoto","$".. ply:SteamID())end)
requestgotocontext:SetIcon("icon16/arrow_up.png")
end

 if commands_access["ulx bring"]then
 local bringcontext=menu:AddOption("Телепортировать игрока к себе",function()RunConsoleCommand("ulx","bring","$".. ply:SteamID())end)
bringcontext:SetIcon("icon16/arrow_down.png")
else
 local acceptgotocontext=menu:AddOption("Принять запрос на телепортацию",function()RunConsoleCommand("ulx","acceptgoto","$".. ply:SteamID())end)
acceptgotocontext:SetIcon("icon16/lightning.png")
end

 if commands_access["ulx return"]then
 local returncontext=menu:AddOption("Вернуть на оригинальную позицию",function()RunConsoleCommand("ulx","return","$".. ply:SteamID())end)
returncontext:SetIcon("icon16/house.png")
end

 if commands_access["CPP_Cleanup"]then
 local cleanupcontext=menu:AddOption("Очистить пропы",function()RunConsoleCommand("CPP_Cleanup",ply:SteamID())end)
cleanupcontext:SetIcon("icon16/box.png")
end
 end

 menu:AddSpacer()

local iso=ply:GetCBString("GeoIpCountry_ISO",false)

local country=menu:AddOption(classicbox.Countries[iso]||"Неизвестная страна")
if iso then country:SetIcon("flags16/".. iso .. ".png")end

 menu:Open()
end

 local addinfo
 local color=88

 function panel:Paint(w,h)
local ishovered=panel:IsHovered()||addinfo&&addinfo:IsHovered()
color=Lerp(RealFrameTime()*(ishovered&&15||10),color,ishovered&&113||97)
surface.SetDrawColor(color,color,color,img_url&&200)
surface.DrawRect(0,0,w,h)
end

 function panel:OnMousePressed(keycode)
if keycode==MOUSE_RIGHT then
 ContextMenu(false,panel)
return
 elseif keycode~=MOUSE_LEFT then
 return
 end

 if!addinfo then
 addinfo=vgui.Create("Panel",basepanel)
addinfo.OnMousePressed=panel.OnMousePressed
 addinfo.Paint=panel.Paint
 addinfo:SetTall(basetall)
addinfo:Dock(TOP)

local ents_count=0

 for name,value in pairs(ply:GetCBVarTable())do
 if string.StartsWith(name,"Count.")&&isnumber(value)then
 ents_count=ents_count+value
 end
 end

 local rank=vgui.Create("DLabel",addinfo)
rank:DockMargin(5,0,0,0)
rank:SetFont("CBFont")
rank:Dock(LEFT)

local rankinfo=ranks[ply:GetUserGroup()]||ranks["user"]
local ranktext,rankcolor=rankinfo[1],rankinfo[2]
if ply:HasE2Power()then ranktext=ranktext .. " с E2P"end
 rank:SetText("Ранг: ".. ranktext)
rank:SizeToContents()

function rank:Paint(w,h)
local tW,_=cbdraw.SimpleText("Ранг: ",0,h/ 2,color_white,"CBFont","CBFont_Shadow",5,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
cbdraw.SimpleText(ranktext,tW,h/ 2,rankcolor,"CBFont","CBFont_Shadow",5,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
return true
 end

 local ents_text=vgui.Create("DLabel",addinfo)
ents_text:SetText("Энтити: ".. ents_count)
ents_text:SetWide(cbdraw.ScreenScale(70*2))
ents_text:Dock(RIGHT)

function ents_text:Paint(w,h)
surface.SetDrawColor(0,0,0,25)
surface.DrawLine(0,0,0,h)
surface.DrawLine(0,0,w,0)
cbdraw.SimpleText(self:GetText(),w/ 2,h/ 2,color_white,"CBFont","CBFont_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
return true
 end

 local balance=vgui.Create("DLabel",addinfo)
balance:SetText("Баланс: ".. ply:GetPoints())
balance:SetWide(cbdraw.ScreenScale(70*2))
balance:Dock(RIGHT)

function balance:Paint(w,h)
surface.SetDrawColor(0,0,0,25)
surface.DrawLine(0,0,0,h)
surface.DrawLine(0,0,w,0)
cbdraw.SimpleText(self:GetText(),w/ 2,h/ 2,color_white,"CBFont","CBFont_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
return true
 end
 end

 if!panel.FullOpen then
 basepanel:Stop()
basepanel:SizeTo(-1,basetall*2,0.25,0,0.5)
panel.FullOpen=true
 else
 basepanel:Stop()
basepanel:SizeTo(-1,basetall,0.25,0,0.5,function()addinfo:Remove()addinfo=nil end)
panel.FullOpen=false
 end
 end
 end

 ApplySort()
end

hook.Add("PostGamemodeLoaded","Scoreboard_Init",function()
function GAMEMODE:ScoreboardShow()
Scoreboard(true)
end

 function GAMEMODE:ScoreboardHide()
Scoreboard(false)
end
end)

hook.Add("PlayerBindPress","Scoreboard_EnableControls",function(ply,bind,pressed,code)
if(code==MOUSE_LEFT||code==MOUSE_RIGHT)&&IsValid(scoreboard_base)then
 scoreboard_base:MakePopup()
scoreboard_base:SetKeyboardInputEnabled(false)
return true
 end
end)
