-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/lockdown.lua
AddCSLuaFile()

C.Name = "lockdown"
C.PrintName = "Lockdown"
C.Base = "base_timed"
C.Isolatable = false
C.max_value = 180
C.min_value = 0

C.b_replicate = true
C.b_replicate_others = true
C.debug_barcolor = Color(255,32,32)
C.remove_on_zero = false

C.HUDLetter = ""

if CLIENT then
	function C:IsVisible()
		local match = DarkRP.Minigames and DarkRP.Minigames.GetActive()
		if match and match.state == "running" then return false end

		return self.always_visible or self:Get() > 0
	end

	function C:GetText()
		local val = self:Get()
		if val > 0 then
			return DarkRP.getPhrase("lockdown_timeleft", math.ceil(val))
		else
			return DarkRP.getPhrase("lockdown_timeout")
		end
	end

	local col_timeleft = Color(240,64,0)
	local col_timeout = Color(240,0,64)
	function C:GetColor()
		return self:Get() > 0 and col_timeleft or col_timeout
	end
else
	function C:Think()
		if not (self.player:GetCuffsState() and self.player:GetCuffsOwner():IsValid() and self.player:GetCuffsOwner():isCP()) and self:Add(-1) == 0 and self.remove_on_zero then
			self:Remove()
		end
		return CurTime() + 1
	end

	local function refresh(pl, reset, x, y, width, height)
		local eligible = pl:Alive() and not pl.mid_spawn and not pl:isArrested() and not pl:getJobTable().cityservice
		local stat = pl:FindStat("lockdown")
		if reset or not eligible then pl.districtLockdownRemaining = nil end

		if eligible then
			local pos = pl:GetPos()
			local inDistrict = not width or (pos.x >= x and pos.x <= x + width and pos.y >= y and pos.y <= y + height)
			eligible = inDistrict and not DarkRP.FindOwnedPropertyArea(pl, pos)
			if not eligible and stat and not reset then pl.districtLockdownRemaining = stat:Get() end
		end

		if not eligible then
			if stat then pl:RemoveStat("lockdown") end
		elseif reset or not stat then
			stat = stat or pl:GetStat("lockdown")
			stat:Set(pl.districtLockdownRemaining or stat.max_value)
			pl.districtLockdownRemaining = nil
		end
	end

	local function refreshSpawn(pl)
		if darkrp.GetLockdown() then refresh(pl, true, DarkRP.GetLockdownArea()) end
	end

	hook.Add("PlayerSpawn", "stat_lockdown", function(pl)
		-- PlayerSpawn hooks run before the gamemode finishes positioning the player.
		timer.Simple(0, function()
			if IsValid(pl) then refreshSpawn(pl) end
		end)
	end)
	hook.Add("PlayerExitedSpawnView", "stat_lockdown", refreshSpawn)
	hook.Add("playerUnArrested", "stat_lockdown", refreshSpawn)

	hook.Add("OnPlayerChangedTeam", "stat_lockdown", function(pl)
		if darkrp.GetLockdown() then refresh(pl, false, DarkRP.GetLockdownArea()) end
	end)

	hook.Add("LockdownStart", "stat_lockdown", function()
		local x, y, width, height = DarkRP.GetLockdownArea()
		for _, pl in ipairs(player.GetAll()) do
			refresh(pl, true, x, y, width, height)
		end
	end)

	timer.Create("DarkRP.DistrictLockdownStats", 1, 0, function()
		if not darkrp.GetLockdown() then return end
		local x, y, width, height = DarkRP.GetLockdownArea()
		for _, pl in ipairs(player.GetAll()) do
			refresh(pl, false, x, y, width, height)
		end
	end)

	hook.Add("LockdownEnd", "stat_lockdown", function()
		for _, pl in ipairs(player.GetAll()) do
			pl.districtLockdownRemaining = nil
			pl:RemoveStat("lockdown")
		end
	end)

	hook.Add("playerArrested", "stat_lockdown", function(pl)
		pl:RemoveStat("lockdown")
	end)
end

