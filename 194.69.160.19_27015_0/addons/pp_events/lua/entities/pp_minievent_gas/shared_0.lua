-- oink.industries
-- lua source: addons/pp_events/lua/entities/pp_minievent_gas/shared.lua
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Bombe chimique"
ENT.Spawnable=false
ENT.RenderGroup=RENDERGROUP_OPAQUE
function ENT:SetupDataTables()
    self:NetworkVar("Float",0,"GasRadius")
    self:NetworkVar("Float",1,"RepairProgress")
    self:NetworkVar("String",0,"GasZone")
end

