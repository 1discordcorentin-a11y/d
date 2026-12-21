-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_contextmenu_commands.lua
local function AddULXProperty(name,print_name,order,icon,extra_tab)
properties.Add(name,table.Merge({
MenuLabel=print_name,
Order=order,
MenuIcon=icon,

Filter=function(self,ent,ply)
if!ent:IsValid()||!ent:IsPlayer()then return false end
 return true
 end
},extra_tab))
end

AddULXProperty("ulx_copyname","Скопировать ник",350,"icon16/user.png",{
Action=function(self,ent)
if!ent:IsValid()then return end
 SetClipboardText(ent:Nick())
end
})

AddULXProperty("ulx_copysteamid","Скопировать SteamID",351,"icon16/information.png",{
Action=function(self,ent)
if!ent:IsValid()then return end
 SetClipboardText(ent:SteamID())
end
})

AddULXProperty("ulx_voicescale","Замутить",352,"icon16/sound.png",{
Action=function(self,ent)

end,
MenuOpen=function(self,option,ent)
local ismuted=ent:IsMuted()
function option:DoClick()if ent:IsValid()then ent:SetMuted(!ismuted)end end
 option:SetText((ismuted&&"Размутить"||"Замутить").. " (".. math.Round(ent:GetVoiceVolumeScale()*100).. "%)")
option:SetIcon(ismuted&&"icon16/sound_mute.png"||"icon16/sound.png")

function option:OnMouseWheeled(scrolldelta)
if!ent:IsValid()then return end

 local oldscale=math.floor(ent:GetVoiceVolumeScale()*100)
oldscale=math.Round(oldscale/ 5)*5

 ent:SetVoiceVolumeScale((oldscale+(scrolldelta*5))/ 100)
self:SetText((ismuted&&"Размутить"||"Замутить").. " (".. math.Round(ent:GetVoiceVolumeScale()*100).. "%)")

return true
 end
 end
})

AddULXProperty("ulx_fspectate","Наблюдать за игроком",353,"icon16/eye.png",{
PrependSpacer=true,
Action=function(self,ent)
if!ent:IsValid()then return end
 RunConsoleCommand("FSpectate",ent:UserID())
end
})

AddULXProperty("ulx_givepunish","Выдать наказание игроку",354,"icon16/shield.png",{
Action=function(self,ent)

end,
MenuOpen=function(self,option,ent)
local submenu=option:AddSubMenu("Выдать наказание игроку")
option:SetIcon("icon16/shield.png")

local bancontext=submenu:AddOption("Забанить игрока",function()
classicbox.StringRequest("Бан","Введите время бана","",function(time)
classicbox.StringRequest("Бан","Введите причину бана","",function(reason)
RunConsoleCommand("ulx","ban","$".. ent:SteamID(),time,reason)
end)
end)
end)

bancontext:SetIcon("icon16/delete.png")

local jailcontext=submenu:AddOption("Заджайлить игрока",function()
classicbox.StringRequest("Джайл","Введите время джайла","",function(time)
classicbox.StringRequest("Джайл","Введите причину джайла","",function(reason)
RunConsoleCommand("ulx","jailtp","$".. ent:SteamID(),time,reason)
end)
end)
end)

jailcontext:SetIcon("icon16/door_open.png")

local kickcontext=submenu:AddOption("Кикнуть игрока",function()
classicbox.StringRequest("Кик","Введите причину кика","",function(reason)
RunConsoleCommand("ulx","kick","$".. ent:SteamID(),reason)
end)
end)

kickcontext:SetIcon("icon16/disconnect.png")

local mutecontext=submenu:AddOption("Замутить игрока",function()
classicbox.StringRequest("Мут","Введите время мута","",function(time)
classicbox.StringRequest("Мут","Введите причину мута","",function(reason)
RunConsoleCommand("ulx","mute","$".. ent:SteamID(),time,reason)
end)
end)
end)

mutecontext:SetIcon("icon16/comment_delete.png")

local gagcontext=submenu:AddOption("Загагать игрока",function()
classicbox.StringRequest("Гаг","Введите время гага","",function(time)
classicbox.StringRequest("Гаг","Введите причину гага","",function(reason)
RunConsoleCommand("ulx","gag","$".. ent:SteamID(),time,reason)
end)
end)
end)

gagcontext:SetIcon("icon16/sound_mute.png")
end
})

AddULXProperty("ulx_goto","Телепортироваться к игроку",355,"icon16/arrow_up.png",{
Action=function(self,ent)
if!ent:IsValid()then return end
 RunConsoleCommand("ulx","goto","$".. ent:SteamID())
end
})

AddULXProperty("ulx_bring","Телепортировать игрока к себе",356,"icon16/arrow_down.png",{
Action=function(self,ent)
if!ent:IsValid()then return end
 RunConsoleCommand("ulx","bring","$".. ent:SteamID())
end
})

AddULXProperty("ulx_return","Вернуть на оригинальную позицию",357,"icon16/house.png",{
Action=function(self,ent)
if!ent:IsValid()then return end
 RunConsoleCommand("ulx","return","$".. ent:SteamID())
end
})

AddULXProperty("ulx_cleanupprops","Очистить пропы",358,"icon16/box.png",{
Action=function(self,ent)
if!ent:IsValid()then return end
 RunConsoleCommand("CPP_Cleanup",ent:SteamID())
end
})

AddULXProperty("ulx_country","Неизвестная страна",359,nil,{
PrependSpacer=true,
Action=function(self,ent)

end,
MenuOpen=function(self,option,ent)
local iso=ent:GetCBString("GeoIpCountry_ISO",false)

option:SetText(classicbox.Countries[iso]||"Неизвестная страна")
if iso then option:SetIcon("flags16/".. iso .. ".png")end
 end
})
