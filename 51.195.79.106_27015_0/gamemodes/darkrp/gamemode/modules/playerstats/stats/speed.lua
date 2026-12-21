-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/speed.lua
AddCSLuaFile()

C.Name = "speed"
C.PrintName = "Speed"
C.Base = "base_compound"
C.RestoreWithoutMovement = false
C.ActiveDuringIsolation = true

C.base_run_speed = DarkRP.Config.runspeed
C.base_walk_speed = DarkRP.Config.walkspeed
C.base_slow_walk_speed = DarkRP.Config.slowwalkspeed
C.base_amount = 100
C.base_jump_power = 200

C.max_value = 200
C.min_value = 10

C.debug_barcolor = Color(128,128,200)

if SERVER then
	function C:OnStateRestored(restoreMovement)
		if not restoreMovement then self:OnChange() end
	end

	function C:Initialize()
		self:Set(100)
	end
	
	function C:OnChange()
		local amt = self:Get() / 100 * self.base_run_speed

		self.player:SetSlowWalkSpeed( self.base_slow_walk_speed )
		self.player:SetWalkSpeed( self.base_walk_speed )
		self.player:SetRunSpeed( math.max( self.base_walk_speed, amt ) )
		self.player:SetJumpPower( self:Get() / 100 * self.base_jump_power )
	end
end

