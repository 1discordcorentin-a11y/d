-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/oil_recycler/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Переработка нефти"
ENT.Category = "Нефтянник"

ENT.Spawnable = true

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 1, "Start" )
	self:NetworkVar( "Int", 2, "End" )
end

nw.Register("PlayerFuel")
	:Write(net.WriteUInt, 4)
	:Read(net.ReadUInt, 4)
	:SetPlayer()
