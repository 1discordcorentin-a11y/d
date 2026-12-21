-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/wellfed.lua
AddCSLuaFile()

C.Name = "wellfed"
C.Base = "base_float"
C.PrintName = "Well fed"
C.HUDLetter = "h"

C.debug_barcolor = Color(128,128,96)

C.wipeout_by = 2

C.b_replicate = true

if SERVER then

	function C:OnStateRestored(restoreMovement)
		if not restoreMovement then self:OnChange(0, 0) end
	end

	function C:OnChange(amt)
		local speed = self.player:GetStat"speed"
		speed:SetFactor("fat", math.min(0, 50 - self:Get())*1.7)
	end

	function C:Think()
		self:Add( -self.wipeout_by )
		--[[
		if self:Get() > 0 then
			local pl = self.player
			pl:SetHealth( math.min( pl:Health()+1, pl:GetMaxHealth()) )
		end
		]]
		return CurTime() + 5
	end

else -- CLIENT
	function C:IsVisible()
		return self:Get() > 0
	end

	function C:GetText()
		local val = self:Get()
		if val < 30 then
			return DarkRP.getPhrase("stat_wellfed_low")
		elseif val < 60 then
			return DarkRP.getPhrase("stat_wellfed_med")
		end
		return DarkRP.getPhrase("stat_wellfed_hi")
	end

	function C:GetColor()
		return self:ColorLerp(100-self:Get(), 0, 100)
	end

end

