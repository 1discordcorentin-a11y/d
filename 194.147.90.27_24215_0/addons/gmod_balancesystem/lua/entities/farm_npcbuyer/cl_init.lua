-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/entities/farm_npcbuyer/cl_init.lua
include("shared.lua")

local cbdraw=classicbox.cbdraw
ENT.WantsTranslucency=true

cbdraw.CreateFont("NPCBuyer",{
font="Roboto",
extended=true,
size=72,
shadow=true
},3)

cbdraw.CreateFont("NPCBuyerHUD",{
font="Tahoma",
extended=true,
size=19,
weight=800,
shadow=true
},1)

function ENT:Draw()
self:DrawModel()

local pos=self:GetPos()
local eyepos=EyePos()

if pos:DistToSqr(eyepos)>262144 then return end
 pos.z=pos.z+self:OBBMaxs().z+5

 local angle=(pos - eyepos):Angle()
angle:RotateAroundAxis(angle:Up(),-90)
angle:RotateAroundAxis(angle:Forward(),90)

local is_lumberjack=self:GetModel()=="models/odessa.mdl"
local headertext=is_lumberjack&&"Скупка древесины"||"Скупка травы"
local pricetext=is_lumberjack&&"Цена за кг: ".. tostring(math.Round(self:GetPriceFactor()*2.5,1)).. " поинтов"||"Цена за грамм: ".. tostring(math.Round(self:GetPriceFactor()*4,1)).. " поинтов"

cam.Start3D2D(pos,angle,0.05)
cbdraw.SimpleText(headertext,0,0,color_white,"NPCBuyer","NPCBuyer_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_BOTTOM)
cbdraw.SimpleText(pricetext,0,0,color_white,"NPCBuyer","NPCBuyer_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
cam.End3D2D()
end

hook.Add("HUDPaint","NPCBuyer_HUD",function()
local local_player=LocalPlayer()
if local_player:GetCBInt("ulx_jail_time",false)||classicbox.TimingOut then return end

 local tresscount=local_player:GetCBFloat("TreesCount",false)
local weedcount=local_player:GetCBInt("WeedCount",false)
local text

 if tresscount&&weedcount then
 text=string.format("Вы добыли %s/50 кг древесины и %s грамм травы",math.Round(tresscount,2),weedcount)
elseif tresscount then
 text=string.format("Вы добыли %s/50 кг древесины",math.Round(tresscount,2))
elseif weedcount then
 text=string.format("Вы добыли %s грамм травы",weedcount)
else
 return
 end

 local tW,tH=cbdraw.SimpleText(text,ScrW()/ 2,ScrH()/ 1.5,color_white,"NPCBuyerHUD","NPCBuyerHUD_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
cbdraw.SimpleText("Отнесите ее к точке скупки для продажи",ScrW()/ 2,ScrH()/ 1.5+tH,color_white,"CBFont","CBFont_Shadow",3,TEXT_ALIGN_CENTER,TEXT_ALIGN_BOTTOM)
end)
