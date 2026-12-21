-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/entities/farm_tree/cl_init.lua
include("shared.lua")

local cbdraw=classicbox.cbdraw

local function GetQuality(quality)
if quality>95 then
 return "Легендарное"
elseif quality>80 then
 return "Очень хорошее"
elseif quality>70 then
 return "Выше среднего"
elseif quality>60 then
 return "Чуть выше среднего"
elseif quality>50 then
 return "Обычное"
elseif quality>40 then
 return "Чуть хуже среднего"
elseif quality>30 then
 return "Ниже среднего"
elseif quality>20 then
 return "Плохое"
elseif quality>10 then
 return "Ужасное"
else
 return "Очень ужасное"
end
end

hook.Add("HUDPaint","TreesFarm",function()
local ent=LocalPlayer():GetEyeTrace().Entity
 if!ent:IsValid()||ent:GetClass()~="farm_tree"then return end


 local tW,tH=cbdraw.SimpleText("Дерево: ".. GetQuality(ent:GetQuality()),ScrW()/ 2,ScrH()/ 1.9,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
local health=ent:Health()/ ent:GetMaxHealth()
local color=Lerp(health,0,255)
cbdraw.SimpleText(math.ceil(health*100).. "%",ScrW()/ 2,ScrH()/ 1.9+tH,Color(255,color,color),"CBFont","CBFont_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
end)
