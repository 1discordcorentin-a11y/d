-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/base.lua
AddCSLuaFile()

C.Name = "base"
C.PrintName = "Unnamed"
C.HUDLetter = "b"

C.b_replicate = false -- should be replicated to client side
C.b_replicate_others = false -- should be replicated to other's client side
C.Isolatable = true
C.RestoreWithoutMovement = true


function C:Initialize( player )
	self._nextthink = 0
	self._needreplication = true
	self.player = player
end

function C:Remove()
	if self._isolationFrozen then return end

	self:OnRemove()
	self._pending_remove = true
end

-- may return next think time for delay
function C:Think()

end

function C:OnRemove()

end

if SERVER then
	local transientFields = {player = true, Name = true, _needreplication = true, _isolationFrozen = true, _pending_remove = true}

	function C:StateNumber(value)
		assert(type(value) == "number" and value == value and math.abs(value) <= 1e9, "Invalid stat number")
		return value
	end

	function C:StateTable(value)
		assert(type(value) == "table" and getmetatable(value) == nil, "Expected plain stat table")
		return value
	end

	function C:SaveClock(value, now)
		value = self:StateNumber(value)
		return value == 0 and {sentinel = 0} or {remaining = self:StateNumber(value - now)}
	end

	function C:ReadClock(data, now)
		for field in pairs(self:StateTable(data)) do
			assert(field == "sentinel" or field == "remaining", "Unknown clock field")
		end

		if data.sentinel ~= nil then
			assert(data.sentinel == 0 and data.remaining == nil, "Invalid clock sentinel")
			return 0
		end

		return self:StateNumber(now + self:StateNumber(data.remaining))
	end

	function C:CopyColor(value)
		assert(type(value) == "table", "Invalid stat color")
		local copy = {}
		for _, channel in ipairs({"r", "g", "b", "a"}) do
			local amount = self:StateNumber(value[channel])
			assert(amount >= 0 and amount <= 255, "Invalid color channel")
			copy[channel] = amount
		end
		return copy
	end

	function C:ReadColor(data)
		for field in pairs(self:StateTable(data)) do
			assert(field == "r" or field == "g" or field == "b" or field == "a", "Unknown color field")
		end
		return self:CopyColor(data)
	end

	function C:CaptureState(now)
		return {Name = self.Name, _nextthink = self:SaveClock(self._nextthink, now)}
	end

	-- Actor effects belong in OnStateRestored, not object restoration.
	function C:RestoreState(data, now)
		self:StateTable(data)
		assert(data.Name == self.Name, "Stat Name mismatch")
		self._nextthink = self:ReadClock(data._nextthink, now)
		self._needreplication = true
	end

	function C:ValidateState(data, now)
		local proxy = setmetatable({}, self._mt)
		proxy:RestoreState(data, now)
		local roundtrip = proxy:CaptureState(now)
		for field in pairs(data) do
			assert(roundtrip[field] ~= nil, "Unknown stat field: " .. tostring(field))
		end

		if rawget(self, "player") ~= nil then
			for field in pairs(self) do
				assert(transientFields[field] or roundtrip[field] ~= nil, "Unsaved stat field: " .. tostring(field))
			end
		end

		return proxy
	end

	function C:ShiftClock(field, elapsed)
		local value = self[field]
		if type(value) == "number" and value > 0 then self[field] = value + elapsed end
	end

	function C:ShiftTime(elapsed)
		self:ShiftClock("_nextthink", elapsed)
	end

	function C:PauseIsolation()
		self._isolationFrozen = true
		self:OnIsolationPause()
	end

	function C:ResumeIsolation(elapsed)
		self:ShiftTime(elapsed)
		self._isolationFrozen = nil
	end

	function C:OnIsolationPause()
	end

	function C:OnStateRestored(restoreMovement)
	end

	function C:NetSend()

	end

	-- called whenever player gets damaged
	-- dmg CTakeDamageInfo
	function C:OnDamage( dmg )

	end
end

if CLIENT then
	function C:NetReceive()

	end

	-- Draw debug bar with stat info
	-- return: number, number   width and height of bar
	function C:PaintDebugBar()

	end

	-- returns: true if this stat should be drawn on hud
	function C:IsVisible()
		return false
	end

	function C:GetText()
		return self.PrintName
	end

	-- Paints status icon
	-- x, y : position to draw on screen
	-- returns: w, h numbers of status width and height
	local col_shadow = Color(0,0,0,255)
	function C:PaintHUD( x, y )
		local lttext = self.HUDLetter or "?"
		local ltcaption = self:GetText() or self.PrintName or "Unnamed"
		local color = self:GetColor() or color_white

		y = y-36
		surface.SetTextColor( col_shadow )
		surface.SetTextPos( x-5, y-4 )
		surface.SetFont"NXIconic_shadow"
		surface.DrawText( lttext )

		surface.SetTextPos( x-5, y-10 )
		surface.SetFont"NXIconic"
		surface.DrawText( lttext )
		surface.SetTextColor( color )
		surface.SetTextPos( x-5, y-10 )
		surface.DrawText( lttext )

		surface.SetTextPos(x+40, y+10)
		surface.SetFont"nx_hud_compat_shadow"
		surface.SetTextColor( col_shadow )
		surface.DrawText( ltcaption )

		surface.SetTextPos(x+40, y+6)
		surface.DrawText( ltcaption )
		surface.SetFont"nx_hud_compat"
		surface.SetTextPos(x+40, y+5)
		surface.SetTextColor( color )
		surface.DrawText( ltcaption )

		return 200, 48 -- basic stat takes that sise TODO: Change it ?
	end

	function C:GetColor()
		return color_white
	end

	local clr = Color(255,255,255,255)
	function C:ColorLerp( val, lo, hi, color)
		local i = math.max(0,math.min(1,(val-lo)/(hi-lo)))
		clr.r = math.min(1,2-i*2)*255
		clr.g = math.min(1,i*2)*255
		clr.b = 92
		return clr
	end

	function C:Tick()

	end
end

