-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_npc/shared.lua
AddCSLuaFile()

ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName = "Base nx NPC"

ENT.Editable = false
ENT.Spawnable = true
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "RPName")
	self:NetworkVar("Vector", 0, "PlayerColor")
end

ENT.phrases = {}

