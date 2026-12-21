-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/break.lua
AddCSLuaFile()

C.Name = "break"
C.Base = "base_float"
C.ActiveDuringIsolation = true
C.PrintName = "Break"
C.HUDLetter = "B"

C.b_replicate = true
C.b_replicate_others = true

C.reduce_bias = 10
C.reduce_multiplier = 1
C.min_healtime = 50
C.max_healtime = 50--400
C.healby = 10
C.pain_delay = 2
C.min_pain_speed = 150
C.pain_bais = 10
C.pain_multiplier = 0.3

C.debug_barcolor = Color(128,128,128)

local bone_list = { -- bones that will break
	"ValveBiped.Bip01_L_Calf",
	"ValveBiped.Bip01_R_Calf",
	"ValveBiped.Bip01_L_Foot",
	"ValveBiped.Bip01_R_Foot",
	"ValveBiped.Bip01_L_Toe0",
	"ValveBiped.Bip01_R_Toe0"
}

if SERVER then

	local function copyBones(self, pattern, capture)
		local copy, count = {}, 0
		for key, amount in pairs(self:StateTable(pattern)) do
			count = count + 1
			assert(count <= 256, "Too many bone pattern entries")
			local bone = tonumber(key)
			assert(bone and bone >= 0 and bone <= 255 and bone % 1 == 0
				and tostring(bone) == tostring(key), "Invalid bone key")
			assert(self:StateNumber(amount) >= 1 and amount <= 100, "Invalid bone pattern")
			copy[capture and tostring(bone) or bone] = amount
		end
		return copy
	end

	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base_float").CaptureState(self, now)
		if self.bonepat ~= nil then data.bonepat = copyBones(self, self.bonepat, true) end
		if self.nextheal ~= nil then data.nextheal = self:SaveClock(self.nextheal, now) end
		if self.nextpain ~= nil then data.nextpain = self:SaveClock(self.nextpain, now) end
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base_float").RestoreState(self, data, now)
		self.bonepat = data.bonepat ~= nil and copyBones(self, data.bonepat, false) or nil
		self.nextheal = data.nextheal ~= nil and self:ReadClock(data.nextheal, now) or nil
		self.nextpain = data.nextpain ~= nil and self:ReadClock(data.nextpain, now) or nil
	end

	function C:ShiftTime(elapsed)
		playerstats.classes:FindClassTable("base_float").ShiftTime(self, elapsed)
		self:ShiftClock("nextheal", elapsed)
		self:ShiftClock("nextpain", elapsed)
	end

	function C:OnStateRestored(restoreMovement)
		if restoreMovement then return end

		local nextheal, bonepat = self.nextheal, self.bonepat
		self:OnChange(0, 0)
		self.nextheal, self.bonepat = nextheal, bonepat
	end

	function C:Break( amt )
		self:GetBonePattern()
		self:Add( amt )
	end

	function C:Think()
		if not self.player:Alive() then return end

		if self:Get() > 0 then
			if self.player:IsOnGround() then
				local speed = self.player:GetVelocity():Length()
				if (speed > self.min_pain_speed) and (not self.nextpain or self.nextpain < CurTime()) then
					self.nextpain = CurTime() + self.pain_delay
					self.player:GetStat"pain":Add( self.pain_bais + self:Get() * self.pain_multiplier)
					self.player:GetStat"stamina":Add(-math.max(5,self:Get()*0.5))
				end
			end
			if self.nextheal and self.nextheal < CurTime() and
				self.player:GetStat"luck":LuckyRoll( 8, 10 )
			then
				self:Add( - self.healby )
				self:SetNextHealTime()
			end
		end
	end

	function C:OnDamage( dmg )
		if not self.player:Alive() then return end

		if dmg:IsDamageType(DMG_FALL) then
			local basedmg = dmg:GetDamage()
			local luck = self.player:GetStat"luck"
			if luck:LuckyRoll( 1, 10 ) then return end -- you have a chance to not break your legs at all
			self:Break(basedmg * ( luck:UnluckyRoll(1,3) and 1.2 or 0.3 ) )
		end
	end

	function C:SetNextHealTime()
		self.nextheal = CurTime() + math.random(self.min_healtime, self.max_healtime)
	end

	function C:OnChange()
		local amt = self:Get()
		if amt == 0 then self.bonepat = nil end -- rearrange pattern when healed up
		self:SetNextHealTime()
		local speed = self.player:GetStat"speed"
		if speed then
			speed:SetFactor( "break", -math.max(0,(amt-self.reduce_bias) * self.reduce_multiplier ) )
		end
	end

	function C:GetBonePattern()
		--print"looking up bones"
		local bonepat = self.bonepat
		if not bonepat then -- fill bone break pattern
			bonepat = {}
			-- one of bones must have 1 level to be seen as possible
			local thefirstone = math.random(#bone_list)
			for i,bname in pairs( bone_list ) do
				local b = self.player:LookupBone( bname )
				if b then
					bonepat[ b ] = i == thefirstone and 1 or math.random( 100 )
				else
					print("Unable to lookup bone ".. bname .. " of ".. tostring(self.player) )
				end
			end
--			print("Found ".. table.Count(bonepat) .." bones of " .. #bone_list )
			self.bonepat = bonepat
		end
		return bonepat
	end

else -- CLIENT
	function C:IsVisible()
		return self:Get() > 0
	end

	function C:GetText()
		local val = self:Get()
		if val < 30 then
			return DarkRP.getPhrase("stat_break_low")
		elseif val < 60 then
			return DarkRP.getPhrase("stat_break_med")
		else
			return DarkRP.getPhrase("stat_break_hi")
		end
	end

	function C:GetColor()
		return self:ColorLerp(100-self:Get(),0,100)
	end
end

