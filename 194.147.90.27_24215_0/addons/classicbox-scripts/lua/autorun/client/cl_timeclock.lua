-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_timeclock.lua
local enabled=CreateClientConVar("classicbox_timeclock","0",true)
local align=CreateClientConVar("classicbox_timeclock_align","1",true)
local cbdraw=classicbox.cbdraw

cbdraw.CreateFont("TimeClock",{
font="Roboto",
size=15,
shadow=true
},1)

hook.Add("HUDPaint","ClassicBox_Clock",function()
if!enabled:GetBool()then return end

 surface.SetFont("TimeClock")
local time=os.date("%X - %d/%m/%y")
local tW,tH=surface.GetTextSize(time)

local aligntype=align:GetInt()
local pW,pH=tW+10,tH+10
 local pX,pY

 if aligntype==2 then
 pX,pY=ScrW()/ 2 - pW/ 2,5
 elseif aligntype==3 then
 pX,pY=ScrW()- pW - 5,5
 else
 pX,pY=5,5
 end

 surface.SetDrawColor(0,0,0,155)
surface.DrawRect(pX,pY,pW,pH)

surface.SetDrawColor(0,0,0,155)
surface.DrawOutlinedRect(pX+1,pY+1,pW,pH,1)

surface.SetDrawColor(255,255,255)
surface.DrawOutlinedRect(pX,pY,pW,pH,1)

cbdraw.SimpleText(time,pX+pW/ 2,pY+pH/ 2,color_white,"TimeClock","TimeClock_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end)
