-- oink.industries
-- lua source: lua/entities/prop_csragdoll/shared.lua
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.Base = "base_anim"

ENT.teleport_range = 96
ENT.push_range = 10

ENT.default_model = "models/player/breen.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Frozen")
	self:NetworkVar("Bool", 1, "Held")
	self:NetworkVar("Bool", 2, "UseBodyOrigin")
	self:NetworkVar("String", 0, "RagdollModel")
	self:NetworkVar("Entity", 0, "Player")
	self:NetworkVar("Vector", 0, "InitialVelocity")
	self:NetworkVar("Vector", 1, "PlayerColor")
end

