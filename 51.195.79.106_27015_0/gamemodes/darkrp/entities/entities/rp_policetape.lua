-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_policetape.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Police Tape"
ENT.Category = "DarkRP"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunPickup = false
ENT.ToolgunDisabled = true
ENT.PhysicsSounds = false

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "TapeID")
	self:NetworkVar("Entity", 0, "TapeOwner")
end

if SERVER then
	function ENT:Initialize()
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		self:DrawShadow(false)
	end

	-- A chain can extend into a different PVS from its first anchor.
	function ENT:UpdateTransmitState()
		return TRANSMIT_ALWAYS
	end

	function ENT:OnRemove()
		local PoliceTape = DarkRP.PoliceTape
		table.iRemoveByValue(PoliceTape.Active, self)
		hook.Run("PoliceTape_Removed", self, self.PoliceTapeRemover, self.PoliceTapeWhy or "other")
	end

	return
end

function ENT:Initialize()
	self:DrawShadow(false)
	DarkRP.PoliceTape.OnTapeEntity(self)
end

function ENT:Draw() end

function ENT:OnRemove(fullUpdate)
	DarkRP.PoliceTape.OnTapeRemoved(self, fullUpdate)
end

-- Initialize need not run again after a client full update.
hook.Add("NotifyShouldTransmit", "DarkRP.PoliceTape", function(ent, transmitting)
	if not transmitting or ent:GetClass() ~= "rp_policetape" then return end
	local PoliceTape = DarkRP.PoliceTape
	if not PoliceTape.Tapes[ent] then PoliceTape.OnTapeEntity(ent) end
end)

