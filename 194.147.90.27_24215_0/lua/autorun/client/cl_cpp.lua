-- oink.industries
-- lua source: lua/autorun/client/cl_cpp.lua
CPP=CPP||{}
CPP.Friends={}
CPP.EntOwners={}
CPP.TouchEverything={}

function CPP.GetOwner(ent)
local index=CPP.EntOwners[ent:EntIndex()]
return index&&Entity(index)
end

net.Receive("cpp_sendowners",function(length)
for i=1,length/(MAX_EDICT_BITS+MAX_PLAYER_BITS)do
 local entindex,plyindex=net.ReadUInt(MAX_EDICT_BITS),net.ReadUInt(MAX_PLAYER_BITS)

if plyindex==0 then
 CPP.EntOwners[entindex]=nil
 else
 CPP.EntOwners[entindex]=plyindex
 end
 end
end)

net.Receive("cpp_misc",function()
local action=net.ReadUInt(2)

if action==1 then
 local plyindex=net.ReadUInt(MAX_PLAYER_BITS)

if net.ReadBool()then
 CPP.TouchEverything[plyindex]=true
 else
 CPP.TouchEverything[plyindex]=nil
 end
 elseif action==2 then
 notification.AddLegacy(net.ReadString().. " cleaned up ".. net.ReadString().. " props",NOTIFY_CLEANUP,2)
surface.PlaySound("buttons/button15.wav")
elseif action==3 then
 if net.ReadBool()then
 local steamid=net.ReadString()
CPP.Friends[steamid]=nil

 for _,friends in pairs(CPP.Friends)do
 friends[steamid]=nil
 end
 else
 local steamid=net.ReadString()
CPP.Friends[steamid]=CPP.Friends[steamid]||{}
CPP.Friends[steamid][net.ReadString()]=net.ReadBool()||nil
 end
 end
end)

local draw_hud=CreateClientConVar("cpp_drawpropowners","1",true)
local color_background=Color(0,0,0,110)
local color_green=Color(0,255,0)
local color_red=Color(255,0,0)

hook.Add("HUDPaint","CPP_InfoBox",function()
if!draw_hud:GetBool()then return end

 local ent=LocalPlayer():GetEyeTrace().Entity
 if!ent:IsValid()||ent:IsPlayer()then return end

 local owner=CPP.GetOwner(ent)
draw.WordBox(4,0,ScrH()/ 2,IsValid(owner)&&owner:Nick()||"world","Default",color_background,CPP.CanTouch(LocalPlayer(),ent)&&color_green||color_red)
end)


local clientpanel

CreateClientConVar("cpp_ignoreothersprops","0",true,true)
CreateClientConVar("cpp_ignoreworldprops","1",true,true)
CreateClientConVar("cpp_ignoreyourprops","0",true,true)

function CPP.ClientMenu(panel)
if!IsValid(clientpanel)then clientpanel=panel end
 if!IsValid(clientpanel)then return end

 clientpanel:Clear()
clientpanel:Help("Client settings:")

clientpanel:CheckBox("Draw props owners","cpp_drawpropowners")
clientpanel:CheckBox("Ignore other players props","cpp_ignoreothersprops")
clientpanel:CheckBox("Ignore world/disconnected props","cpp_ignoreworldprops")
clientpanel:CheckBox("Ignore your props","cpp_ignoreyourprops")

clientpanel:Help("Add friends:")

local players=player.GetAll()
local friends=CPP.Friends[LocalPlayer():SteamID()]
table.sort(players,function(a,b)return a:Nick()<b:Nick()end)

if#players>1 then
 local quickfilter=vgui.Create("DTextEntry",adminmenu)
quickfilter:SetPlaceholderText("#spawnmenu.quick_filter")
quickfilter:SetUpdateOnType(true)
clientpanel:AddItem(quickfilter)

local buttons={}
local checkmark=Material("icon16/accept.png")

function quickfilter:OnValueChange(value)
value=string.lower(string.Trim(value))

for _,button in ipairs(buttons)do
 local parent=button:GetParent()
local matched=string.find(string.lower(button:GetText()),value,nil,true)~=nil
 parent:SetSizeY(matched)
parent:SetTall(matched&&20||0)
parent:SetVisible(matched)
end
 end

 for _,v in ipairs(players)do
 if v==LocalPlayer()then continue end

 local steamid=v:SteamID()
local button=clientpanel:Button(v:Nick())
button.Friend=friends&&friends[steamid]~=nil
 table.insert(buttons,button)

function button:PaintOver(w,h)
if self.Friend then
 surface.SetMaterial(checkmark)
surface.SetDrawColor(255,255,255)
surface.DrawTexturedRect(5,h/ 2 - 8,16,16)
end
 end

 function button:DoClick()
local friend=!self.Friend
 self.Friend=friend

 net.Start("cpp_misc")
net.WriteString(steamid)
net.WriteBool(friend)
net.SendToServer()
end
 end
 else
 clientpanel:Help("<No players available>")
end
end

local adminmenu

function CPP.AdminMenu(panel)
if!IsValid(adminmenu)then adminmenu=panel end
 if!IsValid(adminmenu)then return end

 adminmenu:Clear()
adminmenu:Help("Cleanup players:")

local quickfilter=vgui.Create("DTextEntry",adminmenu)
quickfilter:SetPlaceholderText("#spawnmenu.quick_filter")
quickfilter:SetUpdateOnType(true)
adminmenu:AddItem(quickfilter)

local buttons={}
table.insert(buttons,adminmenu:Button("Cleanup disconnected props","CPP_Cleanup","disconnected"))

local players=player.GetAll()
table.sort(players,function(a,b)return a:Nick()<b:Nick()end)

for _,ply in ipairs(players)do
 table.insert(buttons,adminmenu:Button("Cleanup ".. ply:Nick(),"CPP_Cleanup",ply:SteamID()))
end

 function quickfilter:OnValueChange(value)
value=string.lower(string.Trim(value))

for _,button in ipairs(buttons)do
 local parent=button:GetParent()
local matched=string.find(string.lower(button:GetText()),value,nil,true)~=nil
 parent:SetSizeY(matched)
parent:SetTall(matched&&20||0)
parent:SetVisible(matched)
end
 end
end

hook.Add("SpawnMenuOpened","CPP_ToolMenu",function()
if IsValid(clientpanel)then
 CPP.ClientMenu()
end

 if IsValid(adminmenu)then
 CPP.AdminMenu()
end
end)

hook.Add("PopulateToolMenu","CPP_ToolMenu",function()
spawnmenu.AddToolMenuOption("Utilities","Prop Protection","CPP_Cleanup","Admin","","",CPP.AdminMenu)
spawnmenu.AddToolMenuOption("Utilities","Prop Protection","CPP_Friends","Client","","",CPP.ClientMenu)
end)
