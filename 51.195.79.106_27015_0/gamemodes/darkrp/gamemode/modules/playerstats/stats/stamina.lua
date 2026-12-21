-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/stamina.lua
AddCSLuaFile()

C.Name = "stamina"
C.Base = "base_float"
C.PrintName = "Stamina"

C.HUDLetter = "s"

C.debug_barcolor = Color(200,200,96)

C.energy_per_stamina = 0.05
C.breath_on_restore = 3
C.breath_on_low = 12

C.restore_stand = 10
C.restore_sit = 10 -- unused
C.restore_delay = 2
C.speed_reduce_edge = 35
C.speed_reduce_multiplier = 1.7
C.speed_to_take_edge = 200 -- now in units
C.speed_take_bias = 150
C.speed_to_restore_edge = 200
C.speed_take_multiplier = 0.01

C.b_replicate = true

if SERVER then

	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base_float").CaptureState(self, now)
		data.restore_time = self:SaveClock(self.restore_time, now)
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base_float").RestoreState(self, data, now)
		self.restore_time = self:ReadClock(data.restore_time, now)
	end

	function C:ShiftTime(elapsed)
		playerstats.classes:FindClassTable("base_float").ShiftTime(self, elapsed)
		self:ShiftClock("restore_time", elapsed)
	end

	function C:OnStateRestored(restoreMovement)
		if not restoreMovement then self:OnChange(0, 0) end
	end

	function C:Initialize()
		self:Set(100)
		self.restore_time = 0
	end

	function C:Think()
		if not self.player:NonRP() and self.player:GetMoveType() == MOVETYPE_WALK and self.player:OnGround() then
			local speed = self.player:GetVelocity():Length()
			if speed > self.speed_to_restore_edge then
				self.restore_time = CurTime() + self.restore_delay
			end
			if speed > self.speed_to_take_edge then
				self:Add(-math.max(0,(speed-self.speed_take_bias) * self.speed_take_multiplier))
			end
		end
		--self:RestoreFromOthers()

		--[[if self.restore_time < CurTime() then
			self.restore_step = self.old_restore_step*((not self.boosttime or (self.boosttime < CurTime())) and self.restore_boost or 1)
		else]]
		local restoreamt = (self.player:GetStat"energy":Get() > 10 or self:Get() < 20) and self.restore_time <= CurTime() and self.restore_stand
		if restoreamt then
			local amt = self:Get()
			local missing_frac = math.min(self.max_value-amt, restoreamt)/restoreamt
			if missing_frac > 0 then
				self:Add( restoreamt )
				self.player:GetStat"energy":Add( -self.energy_per_stamina * restoreamt * missing_frac * (self.player:IsPremium() and 0.5 or 1) )
				self.player:GetStat"breath":Add( -( amt<33 and self.breath_on_low or self.breath_on_restore ) * missing_frac )
			end
		end

		return CurTime() + 1
	end

	function C:OnChange( amt )
		local speed = self.player:GetStat"speed"
		speed:SetFactor( "tired",
			math.min(self:Get() - self.speed_reduce_edge, 0)*self.speed_reduce_multiplier)
	end

	local jumptime = 1

	hook.Add("Move", "JumpHook", function(ply, mov)
		if ply:OnGround() and ply:GetMoveType() == MOVETYPE_WALK and (mov:KeyDown(IN_JUMP) or mov:KeyPressed(IN_JUMP)) then
			ply._jumptime = CurTime() + jumptime
		end
	end)

	hook.Add("PlayerPostThink", "JumpHook", function(ply)
		if not ply:OnGround() and ply:GetMoveType() == MOVETYPE_WALK and ply._jumptime and ply._jumptime > CurTime() then
			ply._jumptime = nil
			hook.Call("OnPlayerJump", nil, ply)
		end
	end)

	hook.Add("OnPlayerJump", "TakeStamina", function(ply)
		if ply:NonRP() then return end
		local self = ply:GetStat"stamina"
		self:Add(-3.5)
		self.restore_time = CurTime() + self.restore_delay
	end)

else -- CLIENT

	function C:IsVisible()
		return self:Get() < 50
	end

	function C:GetText()
		local val = self:Get()
		if val < 10 then
			return DarkRP.getPhrase("stat_stamina_low")
		elseif val < 25 then
			return DarkRP.getPhrase("stat_stamina_med")
		else
			return DarkRP.getPhrase("stat_stamina_hi")
		end
	end

	local color_icon = Color(255, 0, 0)
	function C:GetColor()
		return self:ColorLerp(self:Get(), 0, 50)
	end

end

