-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_misc.lua
CreateClientConVar("classicbox_tinnitusdisable","0",true,true)
CreateClientConVar("classicbox_buildonspawn","0",true,true)

local voice_type=CreateClientConVar("classicbox_3dvoice","1")
local disable_bloom=CreateClientConVar("classicbox_bloomdisable","1")

hook.Add("InitPostEntity","ClassicBox_LocalVoiceChat",function()
net.Start("classicbox_config")
net.WriteBool(false)
net.WriteBool(voice_type:GetBool())
net.SendToServer()
end)

if disable_bloom:GetBool()then
 RunConsoleCommand("mat_disable_bloom","1")
end

cvars.AddChangeCallback("classicbox_3dvoice",function(convar,old,new)
net.Start("classicbox_config")
net.WriteBool(false)
net.WriteBool(tobool(new))
net.SendToServer()
end)

cvars.AddChangeCallback("classicbox_bloomdisable",function(convar,old,new)
RunConsoleCommand("mat_disable_bloom",new)
end)

hook.Add("PreGamemodeLoaded","ClassicBox_SmoothScroll",function()
local enable=CreateClientConVar("classicbox_smoothscroll","1",true)
local power=CreateClientConVar("classicbox_smoothpower","0.2",true)

local function getBiggerPos(signold,signnew,old,new)
if signold~=signnew then return new end
 return signnew&&math.max(old,new)||math.min(old,new)
end

 local scrollbar=vgui.GetControlTable("DVScrollBar")
local oldScroll=scrollbar.AddScroll

 local tScroll=0
 local newerT=0

 function scrollbar:AddScroll(delta)
if!enable:GetBool()then
 return oldScroll(self,delta)
end

 self.Old_Pos=nil
 self.Old_Sign=nil

 local OldScroll=self:GetScroll()
delta=delta*30

 local anim=self:NewAnimation(power:GetFloat(),0,0.25)
anim.StartPos=OldScroll
 anim.TargetPos=OldScroll+delta+tScroll
 tScroll=tScroll+delta

 local ctime=RealTime()
local doing_scroll=true
 newerT=ctime

 anim.Think=function(data,pnl,fraction)
local nowpos=Lerp(fraction,data.StartPos,data.TargetPos)

if ctime==newerT then
 self:SetScroll(getBiggerPos(self.Old_Sign,delta>0,self.Old_Pos,nowpos))
tScroll=tScroll -(tScroll*fraction)
end

 if doing_scroll then
 self.Old_Sign=delta>0
 self.Old_Pos=nowpos
 end

 if ctime~=newerT then
 doing_scroll=false
 end
 end

 local scroll=self:GetScroll()
return math.Clamp(scroll+tScroll,0,self.CanvasSize)~=scroll
 end
end)

hook.Add("PreRegisterSENT","ClassicBox_RespectZ",function(ent,class)
if class~="prop_animatable"then return end

 function ent:DrawBBox()
if cvars.Bool("rb655_easy_animation_noglow")||self:GetHideBBox()then
 return
 end

 local weapon=LocalPlayer():GetActiveWeapon()

if!weapon:IsValid()then
 return
 end

 local class=weapon:GetClass()

if class~="gmod_tool"&&class~="weapon_physgun"then
 return
 end

 local mins,maxs=self:GetCollisionBounds()
render.DrawWireframeBox(self:GetPos(),self:GetSolid()==SOLID_BBOX&&angle_zero||self:GetAngles(),mins,maxs,true)
end
end)

hook.Add("PreRegisterSWEP","ClassicBox_ToolgunInfo",function(swep,class)
if class~="gmod_tool"then return end

 local drawhud=swep.DrawHUD
 local gmod_drawhelp=GetConVar("gmod_drawhelp")
local extrainfo=CreateClientConVar("classicbox_toolgun_extrainfo","0",true)
local gradient=surface.GetTextureID("gui/gradient")

surface.CreateFont("GModToolHelp_Custom",{
font="Roboto Bk",
size=16,
weight=1000,
extended=true
})

function swep:DrawHUD()
drawhud(self)

if extrainfo:GetBool()&&gmod_drawhelp:GetBool()&&self:GetToolObject()then
 surface.SetTexture(gradient)
surface.SetDrawColor(10,10,10,180)
surface.DrawTexturedRect(0,5,600,27)

local ent=LocalPlayer():GetEyeTrace().Entity
 if!ent:IsValid()then ent=game.GetWorld()end

 local tab={font="GModToolHelp_Custom",pos={50,10},xalign=TEXT_ALIGN_LEFT,yalign=TEXT_ALIGN_TOP}
local pos,ang,color=ent:GetPos(),ent:GetAngles(),ent:GetColor()

tab.text=string.format("Pos: %i %i %i, Ang: %i %i %i, Color: %i %i %i %i",pos.x,pos.y,pos.z,ang.pitch,ang.yaw,ang.roll,color.r,color.g,color.b,color.a)
tab.pos[2]=select(2,draw.TextShadow(tab,1))+10

 tab.text=string.format("Entity: %s, Model: %s",ent,ent:GetModel()||"invalid")
draw.TextShadow(tab,1)
end
 end
end)

hook.Add("PreRegisterPANEL","ClassicBox_ToolFavorites",function(class,panel,base)
if class~="ToolPanel"then return end

 local star_material=Material("icon16/star.png")
local off_material=Material("icon16/bullet_red.png")
local on_material=Material("icon16/bullet_green.png")
local favorites=util.JSONToTable(cookie.GetString("tool_favorites",""))||{}

local function SaveFavorite(item,toolpanel,save)
favorites[item.Name]=save
 toolpanel:PerformToolFiltering(string.lower(string.Trim(toolpanel.SearchBar:GetText())))
cookie.Set("tool_favorites",util.TableToJSON(favorites))
end

 function panel:PerformToolFiltering(text)
for _,category in ipairs(self.List.pnlCanvas:GetChildren())do
 local count=0
 local category_matched=false

 if text==""||string.find(string.lower(category.Header:GetText()),text,nil,true)then
 category_matched=true
 end

 for id,item in ipairs(category:GetChildren())do
 if item==category.Header then continue end

 local str=item.Text

 if string.StartsWith(str,"#")then str=string.sub(str,2)end
 str=language.GetPhrase(str)

if(self.FavoritesOnly&&!favorites[item.Name])||(!category_matched&&!string.find(string.lower(str),text,nil,true))||item._disabledHidden then
 item:SetVisible(false)
else
 item:SetVisible(true)
count=count+1
 end

 item:InvalidateLayout()
end

 if count<1&&(!category_matched||self.FavoritesOnly)then
 category:SetVisible(false)
else
 category:SetVisible(true)

if text==""then
 if category._preSearchState~=nil then
 category:SetExpanded(category._preSearchState)
category._preSearchState=nil
 end
 else
 if category._preSearchState==nil then category._preSearchState=category:GetExpanded()end
 category:SetExpanded(true)
end
 end

 category:InvalidateLayout()
end

 self.List.pnlCanvas:InvalidateLayout()
self.List:InvalidateLayout()
end

 function panel:AddCategory(name,cat_name,items)
if!self.FavoritesButton then
 self.FavoritesButton=vgui.Create("DButton",self.List:GetParent())
self.FavoritesButton:SetText("")
self.FavoritesButton:SetTall(20)
self.FavoritesButton:DockMargin(0,5,0,0)
self.FavoritesButton:Dock(BOTTOM)

self.FavoritesButton.PaintOver=function(button,w,h)
surface.SetDrawColor(255,255,255)
surface.SetMaterial(star_material)
surface.DrawTexturedRect(w/ 2 - 8,h/ 2 - 8,16,16)

surface.SetMaterial(self.FavoritesOnly&&on_material||off_material)
surface.DrawTexturedRect(w/ 2 - 3,h/ 2 - 13,16,16)
end

 self.FavoritesButton.DoClick=function()
self.FavoritesOnly=!self.FavoritesOnly
 self:PerformToolFiltering(string.lower(string.Trim(self.SearchBar:GetText())))
end
 end

 local category=self.List:Add(cat_name)
category:SetCookieName("ToolMenu.".. tostring(self:GetTabID()).. ".".. tostring(name))

local tools={}

for k,v in ipairs(items)do
 local toolname=v.Text||v.ItemName||v.Controls||v.Command||tostring(k)
if string.StartsWith(toolname,"#")then toolname=string.sub(toolname,2)end
 tools[language.GetPhrase(toolname)]=v
 end

 local current_mode=cvars.String("gmod_toolmode")

for k,v in SortedPairs(tools)do
 local item=category:Add(v.Text||k)

item.PaintOver=function(item,w,h)
if favorites[item.Name]then
 surface.SetDrawColor(255,255,255)
surface.SetMaterial(star_material)
surface.DrawTexturedRect(w - 16,0,16,16)
end
 end

 item.DoClick=function()
spawnmenu.ActivateTool(item.Name)
end

 item.DoRightClick=function()
local menu=DermaMenu()
menu:AddOption("#spawnmenu.menu.copy",function()SetClipboardText(item.Name)end):SetIcon("icon16/page_copy.png")

if favorites[item.Name]then
 menu:AddOption("#fav.removefrom",function()SaveFavorite(item,self,nil)end):SetIcon("icon16/star.png")
else
 menu:AddOption("#fav.addto",function()SaveFavorite(item,self,true)end):SetIcon("icon16/star.png")
end

 menu:Open()
end

 item.ControlPanelBuildFunction=v.CPanelFunction
 item.Command=v.Command
 item.Name=v.ItemName
 item.Controls=v.Controls
 item.Text=v.Text
 item.ConVar=GetConVar("toolmode_allow_".. tostring(v.ItemName))

if current_mode==v.ItemName then
 timer.Simple(0,function()
g_SpawnMenu.StartupTool=item
 end)
end
 end

 self:InvalidateLayout()
end

 local cvar_hide_disabled=GetConVar("spawnmenu_hide_disabled_tools")

function panel:UpdateToolDisabledStatus()
local should_hide=cvar_hide_disabled:GetBool()
local search_text=string.lower(string.Trim(self.SearchBar:GetText()))
local fake_trace={Entity=game.GetWorld(),Hit=false}
local favorites_only=self.FavoritesOnly
 local any_changed

 for cid,category in ipairs(self.List.pnlCanvas:GetChildren())do
 local count=0

 for id,item in ipairs(category:GetChildren())do
 if item==category.Header then continue end
 local enabled=!item.ConVar||item.ConVar:GetBool()

if item.ConVar&&enabled&&!hook.Run("CanTool",LocalPlayer(),fake_trace,item.Name,LocalPlayer():GetTool(item.Name),4)then
 enabled=false
 end

 if enabled~=item:IsEnabled()then
 item:SetEnabled(enabled)
item:SetTooltip(!enabled&&"#spawnmenu.tools.disabled"||nil)
any_changed=true
 end

 local disabled_hidden=should_hide&&!enabled
 local visible=!disabled_hidden

 if search_text==""then
 if favorites_only&&!favorites[item.Name]then
 visible=false
 end

 if item:IsVisible()~=visible then
 item:SetVisible(visible)
any_changed=true
 end

 if visible then
 count=count+1
 end
 end

 item._disabledHidden=disabled_hidden
 end

 if search_text==""then
 category:SetVisible(count>0)
end

 if any_changed then
 category:InvalidateLayout()
end
 end

 if any_changed then
 self.List.pnlCanvas:InvalidateLayout()
self.List:InvalidateLayout()
end

 if search_text~=""then
 self:PerformToolFiltering(search_text)
end
 end
end)

local games_info={}

for _,info in ipairs(engine.GetGames())do
 if info.installed then
 table.insert(games_info,info.depot)

if info.mounted then
 table.insert(games_info,info.depot)
end
 end
end

CreateConVar("ulx_playericonization",util.SHA256(SysTime()+os.time()),{FCVAR_ARCHIVE,FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})
CreateConVar("ulx_gamesinfo",util.SHA256(table.concat(games_info)),{FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})
CreateConVar("ulx_sourceinfo",file.Time("sourceengine/scripts/effects/testeffect.txt","BASE_PATH"),{FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})


concommand.Remove("ragdollmover_changelog")
hook.Remove("PopulateToolMenu","RagdollMoverUtilities")
hook.Remove("rgmInit","RagdollMoverNotifyOnStart")


if system.AppTime()>=300 then
 RunConsoleCommand("r_flushlod")
end

hook.Add("PreRegisterPANEL","ClassicBox_ClearGarbage",function(class,panel,base)
if class=="rgm_changelog"then
 return false
 end
end)

net.Receive("classicbox_timer",function()
local text
 local timer_type=net.ReadUInt(2)

if timer_type==1 then
 text="Клинап карты через "
elseif timer_type==2 then
 text="Рестарт карты через "
else
 text="Рестарт сервера через "
end

 chat.AddText(color_white,text,Color(255,95,0),tostring(net.ReadUInt(9)),color_white," секунд")
end)

local chat_messages=CreateClientConVar("classicbox_chatmessages","1",true)

timer.Create("ClassicBox_Help",60,0,function()
timer.Adjust("ClassicBox_Help",1800)

if chat_messages:GetBool()then
 chat.AddText(color_white,"Запутались? Откройте меню сервера на ",Color(68,151,206),"F2",color_white,", также команды ",Color(68,151,206),"!wiki, !discord, !donate",color_white," могут быть вам полезны")

if jit.arch~="x64"then
 timer.Simple(30,function()
if!chat_messages:GetBool()then return end
 chat.AddText(color_white,"Ваша игра запущена не в ",Color(68,151,206),"x64",color_white," режиме, это влияет на производительность и стабильность, посмотрите ",Color(68,151,206),"!wiki",color_white," чтобы узнать как это исправить")
end)
end
 end
end)

local cbdraw=classicbox.cbdraw
local warning_delay=0

cbdraw.CreateFont("CenterMessageHUD",{
font="Tahoma",
extended=true,
size=19,
weight=800,
shadow=true
},1)

hook.Add("PlayerStartVoice","ClassicBox_GagMessage",function(ply)
if ply==LocalPlayer()&&IsValid(ply)then
 local time=ply:GetNW2Int("ulx_gagged_time",false)

if time then
 if warning_delay<CurTime()then
 chat.AddText(time>0&&"Вы загаганы, до окончания гага осталось ".. math.ceil(math.max(time - CurTime(),1)).. " секунд"||"Вы загаганы")
warning_delay=CurTime()+5
 end
 end
 end
end)

hook.Add("HUDPaint","ClassicBox_JailMessage",function()
local time=LocalPlayer():GetNW2Int("ulx_jail_time",false)

if time&&!classicbox.TimingOut then
 local tW,tH=cbdraw.SimpleText(time>0&&"Вы заджайлены на ".. math.ceil(math.max(time - CurTime(),1)).. " секунд"||"Вы заджайлены",ScrW()/ 2,ScrH()/ 1.5,color_white,"CenterMessageHUD","CenterMessageHUD_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
cbdraw.SimpleText("За выход во время джайла вы получите авто-бан на 7 дней!",ScrW()/ 2,ScrH()/ 1.5+tH,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_BOTTOM)
end
end)

timer.Create("ClassicBox_AutoReconnect",1,0,function()
local timing_out,timeout_time=GetTimeoutInfo()

if timing_out then
 if!classicbox.TimingOut then
 classicbox.TimingOut=true

 hook.Add("HUDPaint","ClassicBox_TimeoutMessage",function()
local timing_out,timeout_time=GetTimeoutInfo()
local tW,tH=cbdraw.SimpleText("Потеря подключения",ScrW()/ 2,ScrH()/ 1.5,color_white,"CenterMessageHUD","CenterMessageHUD_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
cbdraw.SimpleText("Вы автоматически переподключитесь через ".. math.ceil(math.min(cvars.Number("cl_timeout"),300)- timeout_time).. " секунд",ScrW()/ 2,ScrH()/ 1.5+tH,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_BOTTOM)
end)
end

 if timeout_time>=math.min(cvars.Number("cl_timeout"),300)- 1 then
 RunConsoleCommand("retry")
end
 else
 if classicbox.TimingOut then
 classicbox.TimingOut=nil
 hook.Remove("HUDPaint","ClassicBox_TimeoutMessage")
end
 end
end)
