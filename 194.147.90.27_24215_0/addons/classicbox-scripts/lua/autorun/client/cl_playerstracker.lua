-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_playerstracker.lua
local frame
local cbdraw=classicbox.cbdraw

local function AddTrackers()
local total_count,total_pages=net.ReadUInt(32),net.ReadUInt(32)
frame:SetTitle(string.format("Трекер игроков (%i результатов, %i страниц)",total_count,total_pages))

frame.pageentry:SetMax(total_pages)
frame.pageentry:SetValue(math.min(frame.pageentry:GetValue(),total_pages))

for i=1,net.ReadUInt(16)do
 frame.scrollpanel:AddPanel(net.ReadUInt64(),net.ReadString(),net.ReadString(),net.ReadString(),net.ReadString(),net.ReadBool(),net.ReadBool(),net.ReadBool(),net.ReadBool())
end
end

net.Receive("classicbox_playerstracker",function()
if IsValid(frame)then
 for _,v in ipairs(frame.scrollpanel.players)do
 v:Remove()
end

 frame.scrollpanel.players={}
AddTrackers(frame)

return
 end

 frame=vgui.Create("CBFrame")
frame:SetTitle("Трекер игроков")

local width,height=cbdraw.ScreenScale(480),cbdraw.ScreenScaleH(378)
frame:SetSizable(true)
frame:SetMinWidth(width)
frame:SetMinHeight(height)
frame:SetSize(width,height)
frame:Center()
frame:MakePopup()

local searchbar=vgui.Create("Panel",frame)
searchbar:DockMargin(0,2,0,0)
searchbar:Dock(BOTTOM)

local textentry=vgui.Create("DTextEntry",searchbar)
textentry:SetPlaceholderText("SteamID, IP или хэши")
textentry:SetFont("DermaDefaultBold")
textentry:SetUpdateOnType(true)
textentry:DockMargin(0,2,0,2)
textentry:Dock(FILL)

local pageentry=vgui.Create("DNumberWang",searchbar)
pageentry:SetMin(1)
pageentry:SetInterval(1)
pageentry:SetValue(1)
pageentry:DockMargin(0,2,0,2)
pageentry:Dock(RIGHT)
frame.pageentry=pageentry

 function pageentry:OnValueChanged(value)
net.Start("classicbox_playerstracker")
net.WriteUInt(tonumber(value)||1,32)
net.WriteString(string.Trim(textentry:GetValue()))
net.SendToServer()
end

 function textentry:OnValueChange(value)
net.Start("classicbox_playerstracker")
net.WriteUInt(tonumber(pageentry:GetValue())||1,32)
net.WriteString(string.Trim(value))
net.SendToServer()
end

 local scrollpanel=vgui.Create("CBScrollPanel",frame)
scrollpanel:Dock(FILL)
scrollpanel.players={}
frame.scrollpanel=scrollpanel

 local tall=draw.GetFontHeight("CBFont")*3+10

 function scrollpanel:AddPanel(steamid,convarid,gamesid,sourceid,ip,match_convarid,match_gamesid,match_sourceid,match_ip)
local panel=vgui.Create("CBPanel",scrollpanel)
table.insert(scrollpanel.players,panel)
panel:DockMargin(0,0,0,2)
panel:Dock(TOP)
panel:SetHovering(true)
panel:SetChildHover(true)
panel:SetTall(tall)

local avatar=vgui.Create("AvatarImage",panel)
avatar:DockMargin(5,5,5,5)
avatar:Dock(LEFT)
avatar:SetWide(tall - 10)
avatar:SetCursor("hand")
avatar:SetSteamID(steamid,64)

function avatar:OnMousePressed(keycode)
if keycode==MOUSE_LEFT then
 gui.OpenURL("https://steamcommunity.com/profiles/".. steamid)
end
 end

 local text=vgui.Create("Panel",panel)
text:DockMargin(5,5,5,5)
text:Dock(FILL)

local total_matches=0
 if match_convarid then total_matches=total_matches+1 end
 if match_gamesid then total_matches=total_matches+1 end
 if match_sourceid then total_matches=total_matches+1 end
 if match_ip then total_matches=total_matches+1 end

 local nick="???"
local nick_text="Ник: ".. nick
 local matches_text="Совпадений: ".. total_matches .. "/4"

steamworks.RequestPlayerInfo(steamid,function(steam_nick)
nick=steam_nick
 nick_text="Ник: ".. nick
 end)

function text:Paint(w,h)
cbdraw.SimpleText(nick_text,0,h/ 2,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
cbdraw.SimpleText(matches_text,0,h/ 2,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
end

 local match_signs={}

local function AddMatchSign(matched,tooltip)
local match_sign=vgui.Create("Panel",panel)
match_sign:SetTooltip(tooltip)
match_sign:SetSize(16,16)

table.insert(match_signs,match_sign)
matched=matched&&"✓"||"✕"

function match_sign:Paint(w,h)
cbdraw.SimpleText(matched,w/ 2,h/ 2,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
 end

 AddMatchSign(match_gamesid,"Совпадение хэша игр")
AddMatchSign(match_convarid,"Совпадение хэша конваров")
AddMatchSign(match_sourceid,"Совпадение хэша файлов игры")
AddMatchSign(match_ip,"Совпадение IP адресса")

function panel:PerformLayout(w,h)
for k,match_sign in ipairs(match_signs)do
 match_sign:SetPos(w - 5 - 16*k,h/ 2 - 8)
end
 end

 function text:OnMousePressed(keycode)
if keycode==MOUSE_RIGHT then
 local menu=DermaMenu(false,self)

local button1=menu:AddOption("Скопировать имя",function()SetClipboardText(nick)end)
button1:SetIcon("icon16/user.png")

local button2=menu:AddOption("Скопировать SteamID",function()SetClipboardText(util.SteamIDFrom64(steamid))end)
button2:SetIcon("icon16/information.png")

local button3=menu:AddOption("Скопировать IP адресс",function()SetClipboardText(ip)end)
button3:SetIcon("icon16/application_osx_terminal.png")

local button4=menu:AddOption("Скопировать хэш файлов игры",function()SetClipboardText(sourceid)end)
button4:SetIcon("icon16/calendar.png")

local button5=menu:AddOption("Скопировать хэш конваров",function()SetClipboardText(convarid)end)
button5:SetIcon("icon16/application_view_icons.png")

local button6=menu:AddOption("Скопировать хэш игр",function()SetClipboardText(gamesid)end)
button6:SetIcon("icon16/joystick.png")

menu:Open()
end
 end
 end

 AddTrackers(frame)
end)
