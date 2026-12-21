-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/entities/farm_boostspeed.lua
AddCSLuaFile()

ENT.Base="farm_boost"
ENT.DisableDuplicator=true
ENT.Spawnable=true

ENT.ItemPrice=25
ENT.PrintName="Бустер скорости (25)"
ENT.Category="#spawnmenu.category.fun_games"








































hook.Add("Move","PointShop_SpeedBoost",function(ply,mv)
if ply:GetCBBool("PointShop_SpeedBoost")then
 local speed=mv:GetMaxSpeed()*1.25
 mv:SetMaxClientSpeed(speed)
mv:SetMaxSpeed(speed)
end
end)
