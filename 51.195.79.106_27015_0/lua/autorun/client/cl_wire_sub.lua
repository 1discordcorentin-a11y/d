-- oink.industries
-- lua source: lua/autorun/client/cl_wire_sub.lua
local validClass = {
	gmod_wire_egp = true,
	--gmod_wire_egp_hud = true,
	gmod_wire_egp_emitter = true,
}

function Wire_Sub_Initialize(self)
end

local change = {}

hook.Add("NotifyShouldTransmit", "WireSub", function(ent, transmit)
	local c = ent:GetClass()

	if validClass[c] then
		change[ent] = transmit
	end
end)

timer.Create("WireSub", 0.5, 0, function()
	if not next(change) then return end

	net.Start("WireSub")
		for ent, transmit in pairs(change) do
			net.WriteBool(true)
			net.WriteEntity(ent)
			net.WriteBool(transmit)
			change[ent] = nil
		end
		net.WriteBool(false)
	net.SendToServer()
end)
