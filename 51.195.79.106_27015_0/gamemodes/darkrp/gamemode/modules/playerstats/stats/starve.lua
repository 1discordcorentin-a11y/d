-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/starve.lua
AddCSLuaFile()

C.Name = "starve"
C.Base = "base_float"
C.PrintName = "Starve"
C.HUDLetter = "h"

C.debug_barcolor = Color(128,64,96)

C.hurt_bias = 20
C.hurt_multiplier = 0.02
-- Bypass armor without drowning sounds, including inside cars.
C.hurt_dmg_type = bit.bor(DMG_RADIATION, DMG_VEHICLE)
C.hurt_downlimit = 10

C.wipeout_time = 10
C.wipeout_by = 15

C.b_replicate = true

if SERVER then
	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base_float").CaptureState(self, now)
		if self.lastadd ~= nil then data.lastadd = self:SaveClock(self.lastadd, now) end
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base_float").RestoreState(self, data, now)
		self.lastadd = data.lastadd ~= nil and self:ReadClock(data.lastadd, now) or nil
	end

	function C:ShiftTime(elapsed)
		playerstats.classes:FindClassTable("base_float").ShiftTime(self, elapsed)
		self:ShiftClock("lastadd", elapsed)
	end

	function C:Damage()
		if self.Name == "starve" and self.player:GetStat"energy":Get() >= 20 then
			return
		end

		if self:Get() > self.hurt_bias and self.player:Health() > self.hurt_downlimit then
			local dmg = DamageInfo()

			dmg:SetDamageType( self.hurt_dmg_type )
			--dmg:SetInflictor( self.player )
			--dmg:SetAttacker( self.player )
			dmg:SetDamage( math.max(1,( self:Get() - self.hurt_bias ) * self.hurt_multiplier) )
			--print("hurting",self,self.player,dmg,dmg:GetDamage())

			self.player:TakeDamageInfo( dmg )
		end
	end

	function C:WipeOut()
		if self.lastadd and self.lastadd + self.wipeout_time < CurTime() then
			self:Add( - self.wipeout_by )
		end
	end

	function C:OnChange(amt)
		if amt > 0 then
			self.lastadd = CurTime()
		end
	end


	function C:Think()
		self:Damage()
		self:WipeOut()
		return CurTime() + 5
	end

else -- CLIENT
	function C:IsVisible()
		return self:Get() > 0
	end

	function C:GetText()
		local val = self:Get()
		if val < 20 then
			return DarkRP.getPhrase("stat_starve_low")
		elseif val < 40 then
			return DarkRP.getPhrase("stat_starve_med")
		end
		return DarkRP.getPhrase("stat_starve_hi")
	end

	function C:GetColor()
		return self:ColorLerp( 50-self:Get(), 0, 50)
	end

end

