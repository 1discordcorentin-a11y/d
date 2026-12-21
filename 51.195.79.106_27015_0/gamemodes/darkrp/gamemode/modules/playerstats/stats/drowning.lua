-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/drowning.lua
AddCSLuaFile()

C.Base = "starve" -- starve by oxygen
C.Name = "drowning"
C.PrintName = "Drowning"
C.HUDLetter = "o"

C.debug_barcolor = Color(0,32,192)

C.hurt_bias = 10
C.hurt_multiplier = 0.1
C.hurt_dmg_type = DMG_DROWN
C.wipeout_by = 30
C.wipeout_time = 0
C.hurt_downlimit = 0

C.b_replicate = true

if SERVER then

	function C:Think()
		if self.player:WaterLevel() < 3 then -- can breath
			self:WipeOut()
		else
			self:Damage()
		end
		return CurTime() + 1
	end

else -- CLIENT
	function C:IsVisible()
		return self:Get() > 0
	end

	local clr = Color(255,255,255,255)

	function C:GetText()
		return DarkRP.getPhrase("stat_drowning")
	end

	--[[function C:GetColor()
		local val = self:Get()/100
		clr.r = 64
		clr.g = 255 - val*192
		clr.b = 255
		return clr
	end]]
	function C:GetColor()
		return self:ColorLerp(50 - self:Get(),0,50)
	end
end

