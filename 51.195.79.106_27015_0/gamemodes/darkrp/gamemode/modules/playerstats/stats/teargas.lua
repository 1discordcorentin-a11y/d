-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/teargas.lua
AddCSLuaFile()

C.Name = "teargas"
C.Base = "base_float"
C.PrintName = "Tear Gas"
C.b_replicate = true
C.csinterp_time = .2

function C:Initialize()
	self.lastUpdate = CurTime()
	self.exposedUntil = 0
	self.nextCough = 0
	self._interpbase = 0
end

if SERVER then
	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base_float").CaptureState(self, now)
		data.lastUpdate = self:SaveClock(self.lastUpdate, now)
		data.exposedUntil = self:SaveClock(self.exposedUntil, now)
		data.nextCough = self:SaveClock(self.nextCough, now)
		if self._interpbase ~= nil then data._interpbase = self:StateNumber(self._interpbase) end
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base_float").RestoreState(self, data, now)
		self.lastUpdate = self:ReadClock(data.lastUpdate, now)
		self.exposedUntil = self:ReadClock(data.exposedUntil, now)
		self.nextCough = self:ReadClock(data.nextCough, now)
		self._interpbase = data._interpbase ~= nil and self:StateNumber(data._interpbase) or nil
	end

	function C:ShiftTime(elapsed)
		playerstats.classes:FindClassTable("base_float").ShiftTime(self, elapsed)
		self:ShiftClock("lastUpdate", elapsed)
		self:ShiftClock("exposedUntil", elapsed)
		self:ShiftClock("nextCough", elapsed)
	end

	function C:Expose()
		if self._isolationFrozen then return end

		-- Refresh exposure instead of stacking doses from overlapping clouds.
		self.exposedUntil = CurTime() + .2
	end

	function C:Think()
		local now = CurTime()
		local delta = now - self.lastUpdate
		self.lastUpdate = now

		if not self.player:Alive() then
			self:Set(0)
			self.exposedUntil = 0
			return now + .1
		end

		local exposedTime = math.Clamp(self.exposedUntil - (now - delta), 0, delta)
		self:Add(exposedTime * 20 - (delta - exposedTime) * 10)

		if self.exposedUntil > now and self:Get() >= 20 and now >= self.nextCough then
			self.player:EmitSound("ambient/voices/cough" .. math.random(1, 4) .. ".wav")
			self.nextCough = now + 1
		end

		return now + .1
	end

	return
end

local function blindFactor()
	local pl = LocalPlayer()

	if not IsValid(pl) or not pl:Alive() or not pl.FindStat then return 0 end
	if pl:GetNWBool("playerstats_isolated") then return 0 end

	local stat = pl:FindStat("teargas")
	return stat and stat:Get() / stat.max_value or 0
end

hook.Add("AdjustMouseSensitivity", "TearGas", function()
	local factor = blindFactor()

	if factor <= 0 then return end

	return 1 - .35 * factor
end)

local view = {}

hook.Add("CalcView", "TearGas", function(pl, pos, ang)
	local factor = blindFactor()

	if factor <= 1e-3 then return end

	view.angles = ang + Angle(
		math.cos(RealTime()) * math.sin(-RealTime()),
		math.sin(RealTime()),
		math.cos(RealTime()) / 15
	) * 20 * factor
	return view
end)

local colorModify = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
}

hook.Add("RenderScreenspaceEffects", "TearGas", function()
	local factor = blindFactor()

	if factor <= 0 then return end

	colorModify["$pp_colour_addr"] = 5.1 * factor
	colorModify["$pp_colour_brightness"] = .6 * factor
	DrawColorModify(colorModify)
end)

