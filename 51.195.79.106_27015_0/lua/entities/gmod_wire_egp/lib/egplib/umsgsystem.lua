-- oink.industries
-- lua source: lua/entities/gmod_wire_egp/lib/egplib/umsgsystem.lua
--------------------------------------------------------
-- Custom umsg System
--------------------------------------------------------
local EGP = E2Lib.EGP

local CurSender = NULL
local currentScreen
local startedAt
--[[ Transmit Sizes:
	Angle = 12
	Bool = 1
	Char = 1
	Entity = 2
	Float = 4
	Long = 4
	Short = 2
	String = string length
	Vector = 12
	VectorNormal = 12
]]

EGP.umsg = {}

function EGP.umsg.Start(name, sender, ent)
	if not IsValid(sender) or not IsValid(ent) then return false end
	if CurSender:IsValid() and CurTime() - startedAt < 1 then
		ErrorNoHalt("[EGP] Another EGP message is already being written.\n")
		return false
	end

	-- Starting a new net message discards any stale, partially written packet.
	net.Start(name)
	CurSender, currentScreen, startedAt = sender, ent, CurTime()
	return true
end

function EGP.IsSubscribed(ent, pl)
	if ent.Users and ent.Users[pl] then return true end
	return not ent.IsEGPHUD and ent.Subscribers and table.iHasValue(ent.Subscribers, pl)
end

function EGP.umsg.End()
	local sender, ent = CurSender, currentScreen
	CurSender, currentScreen = NULL, nil
	local bytes = net.BytesWritten()
	if not bytes then
		ErrorNoHalt("Tried to end EGP net message outside of net context?")
		return
	end

	if not IsValid(sender) or not IsValid(ent) then
		net.Abort()
		return
	end
	local interval = EGP.IntervalCheck[sender]
	if not interval then
		interval = { bytes = 0, time = 0 }
		EGP.IntervalCheck[sender] = interval
	end
	interval.bytes = interval.bytes + bytes

	local recipients = RecipientFilter()
	if not ent.IsEGPHUD and ent.Subscribers then
		for _, pl in ipairs(ent.Subscribers) do
			if IsValid(pl) then recipients:AddPlayer(pl) end
		end
	end
	if ent.Users then
		for pl in pairs(ent.Users) do
			if IsValid(pl) then recipients:AddPlayer(pl) end
		end
	end
	net.Send(recipients)
end

