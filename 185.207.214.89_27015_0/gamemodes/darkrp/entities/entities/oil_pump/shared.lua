-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/oil_pump/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Добыча нефти"
ENT.Category = "Нефтянник"

ENT.Spawnable = true

function ENT:SetupDataTables()

	self:NetworkVar( "Int", 0, "OilLevel" )
	self:NetworkVar( "Int", 1, "Start" )
	self:NetworkVar( "Int", 2, "End" )

end

nw.Register("PlayerOil")
	:Write(net.WriteUInt, 12)
	:Read(net.ReadUInt, 12)
	:SetPlayer()
