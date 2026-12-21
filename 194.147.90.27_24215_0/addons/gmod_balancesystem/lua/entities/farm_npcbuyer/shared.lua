-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/entities/farm_npcbuyer/shared.lua
ENT.Base="base_ai"
ENT.DisableDuplicator=true
ENT.PhysgunDisabled=true

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"PriceFactor")
end
