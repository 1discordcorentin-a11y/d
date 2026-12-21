-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_motd.lua
classicbox=classicbox||{}

local cbdraw=classicbox.cbdraw
local show_motd=CreateClientConVar("classicbox_motd","1")

function classicbox.OpenMOTD()
local motd=vgui.Create("CBFrame")
motd:SetTitle("Информация и правила")

local width,height=cbdraw.ScreenScale(1248),cbdraw.ScreenScaleH(756)
motd:SetSizable(true)
motd:SetMinWidth(width)
motd:SetMinHeight(height)
motd:SetSize(width,height)
motd:MakePopup()
motd:Center()

local site=vgui.Create("CBHTML",motd)
site:OpenURL("https://classic-box.org/rules")
site:Dock(FILL)

local discordblock=vgui.Create("CBButton",motd)
discordblock:SetText("Обход блокировки дискорда")
discordblock:SetEnableShadow(true)
discordblock:DockMargin(0,1,0,0)
discordblock:Dock(BOTTOM)

function discordblock:OnMousePressed()
gui.OpenURL("https://github.com/Flowseal/zapret-discord-youtube")
end

 local discord=vgui.Create("CBButton",motd)
discord:SetText("Дискорд сервер")
discord:SetEnableShadow(true)
discord:DockMargin(0,1,0,0)
discord:Dock(BOTTOM)

function discord:OnMousePressed()
gui.OpenURL("https://discord.gg/HAYqdWFrGE")
end
end

if show_motd:GetBool()then
 hook.Add("InitPostEntity","ClassicBox_MOTD",function()
classicbox.OpenMOTD()
end)
end
