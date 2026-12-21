-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/breath.lua
AddCSLuaFile()

C.Name = "breath"
C.Base = "base_float"
C.PrintName = "Breath"
C.b_replicate = true
C.b_csinterp = false

C.debug_barcolor = Color(128,192,192)

function C:IsExhausted()
	return self.exhausted == true
end

function C:OnChange()
	if self:Get() <= 0 then
		self.exhausted = true
	elseif self:Get() >= 50 then
		self.exhausted = nil
	end
end

if SERVER then
	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base_float").CaptureState(self, now)
		data.exhausted = self.exhausted
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base_float").RestoreState(self, data, now)
		assert(data.exhausted == nil or type(data.exhausted) == "boolean", "Invalid breath exhaustion")
		self.exhausted = data.exhausted
	end

	function C:NetSend()
		net.WriteFloat(self:Get())
		net.WriteBool(self:IsExhausted())
	end

	function C:Initialize()
		self:Set( 100 )
	end

	function C:Think()
		if self.player:WaterLevel() < 3 then -- can breath
			local weapon = self.player:GetActiveWeapon()
			local holding = IsValid(weapon) and weapon.GetHoldingBreath and weapon:GetHoldingBreath()
			if not holding then self:Add(10) end
		else
			self:Add( -5 )
		end

		if self:Get() == 0 then
			self.player:GetStat"drowning":Add( 10 )
		end

		return CurTime() + 2
	end
else
	function C:NetReceive()
		self:Set(net.ReadFloat(), true)
		self.exhausted = net.ReadBool() or nil
	end
end

