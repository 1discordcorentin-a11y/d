-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/entities/farm_weedpot/shared.lua
ENT.Base="farm_item"
ENT.DisableDuplicator=true
ENT.Spawnable=true

ENT.ItemPrice=25
ENT.PrintName="Горшок (25)"
ENT.Category="#spawnmenu.category.fun_games"

function ENT:SetupDataTables()
self:NetworkVar("Int",0,"PlantType")
self:NetworkVar("Int",1,"GrowStartTime")
self:NetworkVar("Int",2,"GrowTime")
self:NetworkVar("Int",3,"RotTime")
end
