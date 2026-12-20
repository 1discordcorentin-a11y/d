-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/drop_chute/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Drop Chute"
ENT.Author = "DarkRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/cg/drop_chute/drop_chute.mdl"
ENT.TunnelModel = "models/cg/drop_chute/drop_chute_tunnel.mdl"
ENT.ParcelModel = "models/cg/drop_chute/drop_chute_parcel.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "DropTime")
end
