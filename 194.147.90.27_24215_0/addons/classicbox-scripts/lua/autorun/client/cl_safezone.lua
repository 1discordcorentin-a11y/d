-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_safezone.lua
local cbdraw=classicbox.cbdraw

cbdraw.CreateFont("SafezoneHUD",{
font="Roboto",
extended=true,
size=32,
weight=800,
shadow=true
},1)

cbdraw.CreateFont("SafezoneHUDSmall",{
font="Roboto",
extended=true,
size=22,
weight=800,
shadow=true
},1)

hook.Add("HUDPaint","Safezone_HUD",function()
local safetime=LocalPlayer():GetCBFloat("safezone_time",false)
if!safetime then return end

 local w,h=cbdraw.SimpleText("Зеленая зона",ScrW()*0.5,ScrH()*0.075,color_white,"SafezoneHUD","SafezoneHUD_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

local text=safetime<=CurTime()&&"Вы в полной безопасности"||"Вы будете в безопасности через: ".. math.ceil(safetime - CurTime())
cbdraw.SimpleText(text,ScrW()*0.5,ScrH()*0.075+h,color_white,"SafezoneHUDSmall","SafezoneHUDSmall_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_BOTTOM)
end)
