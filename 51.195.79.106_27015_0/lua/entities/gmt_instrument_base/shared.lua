-- oink.industries
-- lua source: lua/entities/gmt_instrument_base/shared.lua
ENT.Base		= "base_anim"
ENT.Type		= "anim"
ENT.PrintName	= "Instrument Base"

ENT.Model		= Model( "models/fishy/furniture/piano.mdl" )
ENT.ChairModel	= Model( "models/fishy/furniture/piano_seat.mdl" )
ENT.MaxKeys		= 4 -- how many keys can be played at once

ENT.SoundDir	= "GModTower/lobby/piano/note_"
ENT.SoundExt 	= ".wav"

--ENT.BasicKeys = {}
--ENT.AdvancedKeys = {}

local function exists(tbl, snd)
	if not tbl then return end
	for _, key in pairs(tbl) do
		if key.Sound == snd or key.Shift and key.Shift.Sound == snd then
			return true
		end
	end
end
function ENT:GetSound(snd, mode)
	if snd == nil or snd == "" then return end

	if not (exists(self.BasicKeys, snd) or exists(self.AdvancedKeys, snd)) then return end

	return self.SoundDir .. snd .. self.SoundExt
end

hook.Add("PhysgunPickup", "NoPickupInsturmentChair", function(ply, ent)
	local inst = ent:GetOwner()
	if inst:IsValid() and inst.Base == "gmt_instrument_base" then
		return false
	end
end)

