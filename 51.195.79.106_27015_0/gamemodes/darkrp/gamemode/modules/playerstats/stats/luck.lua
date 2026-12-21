-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/luck.lua
AddCSLuaFile()

C.Name = "luck"
C.PrintName = "Luck"
C.Base = "base_compound"
C.base_amount = 1
C.max_value = 10
C.min_value = 0

C.b_replicate = true
C.debug_barcolor = Color(128,32,128)

if SERVER then

	function C:Initialize()
		self:Recalculate()
	end

	-- Get lucky roll
	-- returns true in chance of 'amt' to 'outof'
	-- stat value 
	function C:LuckyRoll( amt, outof )
		return math.random( outof / self:Get() ) <= amt
	end

	function C:UnluckyRoll( amt, outof )
		return math.random( outof * self:Get() ) <= amt
	end


end

