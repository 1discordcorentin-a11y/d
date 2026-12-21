-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/energy.lua
AddCSLuaFile()

C.Name = "energy"
C.Base = "base_float"
C.PrintName = "Energy"

C.debug_barcolor = Color(255,128,32)

C.hungerspeed = 0.25

C.b_replicate = true

if SERVER then
	function C:Initialize()
		self:Set( 100, true )
	end

	function C:Think()
		if self.player:NonRP() then return end

		if GAMEMODE.Config.hunger then
			self:Add( - self.hungerspeed * (self.player:IsPremium() and 0.25 or 1) ) -- Idle requirements

			if self:Get() > 0 and self.player:Health() < self.player:GetMaxHealth() then
				self.player:SetHealth(math.min(self.player:Health() + 1, self.player:GetMaxHealth()))
				self:Add(-2)
			end

			if self:Get() < 10 then
				self.player:GetStat"starve":Add( 2 )
			elseif self:Get() > 90 then
				self.player:GetStat"starve":Set(0)
			end
		else
			self:Set(100)
		end

		return CurTime() + 10
	end

	function C:OnChange( unclamped, clamped )
		if unclamped > 0 and clamped < unclamped then
			self.player:GetStat"wellfed":Add(unclamped - clamped)
		end
	end

end

