-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/base_compound.lua
-- Base compound stat object. It cannot be changed directly by calling :Set
-- However it can be changed by setting its factors.
-- All factors will be calculated into a resulting value which however
-- can ge obtained by using :Get()

AddCSLuaFile()

C.Name = "base_compound"
C.Base = "base_float"

-- Options:
C.base_amount = 0  -- amount to start off
C.b_recalculate_on_change = true

-- Replication:
C.b_replicate_factors = true          -- to owner
C.b_replicate_factors_others = false  -- to other players

if SERVER then
	local function copyFactors(stat, factors)
		local copy, count = {}, 0
		for name, amount in pairs(stat:StateTable(factors)) do
			count = count + 1
			assert(count <= 256, "Too many stat factors")
			assert(type(name) == "string" and #name > 0 and #name <= 128
				and name:match("^[%w_ .:%-]+$") and not tonumber(name), "Invalid factor key")
			copy[name] = stat:StateNumber(amount)
		end
		return copy
	end

	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base_float").CaptureState(self, now)
		data._factors = copyFactors(self, self._factors)
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base_float").RestoreState(self, data, now)
		self._factors = copyFactors(self, data._factors)
	end

	function C:Initialize()
		self._factors = {}
	end

--///////////////////////////////////////////////////////////////////////////
-- Serverside methods
--///////////////////////////////////////////////////////////////////////////

	-- Set factor by name
	-- name: string    name of that factor
	-- value: number   amount to set
	function C:SetFactor( name, value )
		if self._isolationFrozen then return end

		self._factors[ name ] = value
		if self.b_recalculate_on_change then
			self:Recalculate()
		end
	end

	-- Get factor amount by name
	-- name: string    factor name
	-- returns: number factor
	function C:GetFactor( name )
		return self._factors[ name ] or 0
	end

	-- Recalcule value basing of factors
	function C:Recalculate()
		local amt = self.base_amount
		for k,v in pairs( self._factors ) do
			amt = amt + v
		end
		self:Set( amt )
	end

	-- returns: table with all the factors
	function C:GetFactors()
		return self._factors
	end
end

