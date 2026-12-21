-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/base_timed.lua
AddCSLuaFile()

C.Name = "base_timed"
C.PrintName = "timed"
C.Base = "base_float"
C.max_value = 60
C.min_value = 0

C.b_replicate = true
C.b_replicate_others = false
C.debug_barcolor = Color(255,255,32)
C.remove_on_zero = true
C.always_visible = true

if SERVER then
	function C:Initialize()
		self:Set(self.max_value)
	end

	function C:Think()
		if self:Add(-1) == 0 and self.remove_on_zero then
			self:Remove()
		end
		return CurTime() + 1
	end
else -- CLIENT
	function C:IsVisible()
		return self.always_visible or self:Get()>0
	end

	function C:GetText()
		return self.Name .. string.FormattedTime(self:Get(), " %i:%02i")
	end
end
