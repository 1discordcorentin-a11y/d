-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/base_float.lua
AddCSLuaFile()

C.Name = "base_float"
C.PrintName = "Unnamed"
C.Base = "base"
C.HUDLetter = "b"

-- Limitations
C.max_value = 100
C.min_value = 0

-- Automatic restore params
C.restore_step = 0 -- maximal per-step restore amount
C.restore_min_level = nil -- ( nil to use max_value )
C.needs_to_restore = {} -- what stats it requires to restore self
C.takes_at_restore = {} -- what stats it will also take when restoring

-- Debug
C.debug_barcolor = Color(192,32,32)

C.b_csinterp = true -- interpolate on client
C.csinterp_time = 1 -- interpoating time


function C:Initialize( player )
	self._amount = 0
end

-- returns: stat's amount
-- Do not touch amount directly if it is not necessary
function C:Get()
	return self._amount
end

-- Set stat's power amount
-- amt: amount to set to
-- silent: do not call OnChange
-- this method calls :OnChange event
function C:Set( amt, silent )
	if self._isolationFrozen then return end

	local old = self._amount or 0
	self._amount = math.max( math.min( amt, self.restore_min_level or self.max_value ), self.min_value )
	-- callback
	if self.OnChange and not silent then self:OnChange( amt - old, self._amount - old ) end
	if old ~= self._amount then self._needreplication = true end
end

-- Add some to stat's amount
-- amt: number      Amount to add
-- silent: do not call OnChange
-- returns: number  how much actually changed
-- this method calls :OnChange event
function C:Add( amt, silent )
	if self._isolationFrozen then return 0 end

	local diff = self._amount
	self._amount = math.max( math.min( self._amount + amt, self.max_value ), self.min_value )
	-- callback
	diff = self._amount - diff
	if self.OnChange and not silent then self:OnChange( amt, diff ) end
	if diff ~= 0 then self._needreplication = true end
	return diff
end

-- removes stat from player
function C:Remove()
	if self._isolationFrozen then return end

	self:OnRemove()
	self._pending_remove = true
end


if SERVER then
	function C:CaptureState(now)
		local data = playerstats.classes:FindClassTable("base").CaptureState(self, now)
		data._amount = self:StateNumber(self._amount)
		return data
	end

	function C:RestoreState(data, now)
		playerstats.classes:FindClassTable("base").RestoreState(self, data, now)
		local amount = self:StateNumber(data._amount)
		assert(amount >= self.min_value and amount <= (self.restore_min_level or self.max_value), "Invalid stat amount")
		self._amount = amount
	end

	-- Attempts to restore ( fill ) this stat by taking amount from others
	-- returns: number   how much was restored
	-- this method may call :OnChange event
	function C:RestoreFromOthers()
		-- get as much as we need
		local avail = math.min( self.max_value - self:Get(), self.restore_step )

		local stats = self.player:GetAllStats()

		-- we'll calc minimal available power that we can restore
		-- this calcs only from.needs_to_restore
		for k,v in pairs( stats ) do
			if self.needs_to_restore[ k ] then
				avail = math.min( avail, v:Get() / self.needs_to_restore[ k ] )
			end
		end
		avail = math.max( avail, 0 ) -- safety

		-- we'll take minimal form required and optional stats to restore this one
		--.takes_at_restore will be taken also but it may be clear
		for k,v in pairs( stats ) do
			local amt = self.needs_to_restore[ k ] or self.takes_at_restore[ k ]
			if amt then
				v:Add( - amt * avail )
			end
		end

		self:Add( avail )
	end

	function C:NetSend()
		net.WriteFloat(self:Get())
	end

end

if CLIENT then

	-- Draw debug bar with stat info
	-- return: number, number   width and height of bar
	local col_bg = Color(32,32,32)
	local col_text = Color(255,255,255)
	function C:PaintDebugBar(barw, barh)
		surface.SetDrawColor( col_bg )
		surface.DrawRect(0,0, barw, barh)
		surface.SetDrawColor( self.debug_barcolor )
		surface.DrawRect(1,1, barw*self:Get()/self.max_value-2, barh-2 )
		surface.SetTextPos(2,2)
		surface.SetFont"BudgetLabel"
		surface.SetTextColor( col_text )
		surface.DrawText( string.format("%.2f",self:Get()) )
		return barw, barh
	end

	-- it's like think, but only for lerp... 👺
	function C:Tick()
		if not self._interptarget then return end
		local coeff = (RealTime()-self._interptime) / self.csinterp_time
		if coeff < 1 then
			--[[DEBUG]]--print("lerp",self.PrintName,coeff,self._interptarget)
			self:Set( coeff * self._interptarget + (1-coeff) * self._interpbase )
		else
			self:Set( self._interptarget ) -- target reached
			self._interptarget = nil
		end
	end

	-- set interpolation target
	-- amt:number - interpoation target value
	function C:SetInterpTarget( amt )
		if not self._interpbase then -- kinda if we did not interpolated anything yet ?
			self:Set( amt )
			self._interpbase = amt
		else
			self._interptarget = amt
			self._interpbase = self:Get()
			self._interptime = RealTime()
		end
	--	self._interptimetarget = RealTime() + self.csinterp_time
	end

	-- receine value as networked
	-- amt:number - amount
	function C:NetReceive()
		local amt = net.ReadFloat()
		if self.b_csinterp then
			self:SetInterpTarget(amt)
		else
			self:Set(amt)
		end
	end

end

-- Change event,
-- called whenever something changed value
-- unclamped: number    amount added to the value
-- clamped: number      how much changed
function C:OnChange( unclamped, clamped )

end

