-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_power_socket/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = CLIENT and DarkRP.getPhrase("power_socket") or "Power Socket"
ENT.Category = "NxRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.DoNotDuplicate = true
ENT.Model = "models/nxserv/outlet_2x2.mdl"

-- Bodygroups 1..4, at the end of each plug's strain relief.
local wallPorts = {
	Vector(3.125, -1.375, 1.25), Vector(3.125, 1.375, 1.25),
	Vector(3.125, -1.375, -1.25), Vector(3.125, 1.375, -1.25),
}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "ConnectedDevices")
end

function ENT:CanConnectDevice(pl, device)
	if not IsValid(pl) or not pl:Alive() or pl:isCP() or DarkRP.isPrinterRestricted(pl) then
		return false, DarkRP.getPhrase("electricity_connection_denied")
	end

	if self.IsPowerStrip and not IsValid(self:GetPowerSocket()) then return false, DarkRP.getPhrase("power_strip_unplugged") end
	if not IsValid(device) then return false, DarkRP.getPhrase("electricity_incompatible_device") end

	local printer = device:GetClass() == "money_printer"
	if not printer and (self.IsPowerStrip or device:GetClass() ~= "rp_power_strip") then
		return false, DarkRP.getPhrase("electricity_incompatible_device")
	end

	if device.territoryStorage then return false, DarkRP.getPhrase("electricity_device_unavailable") end
	if not pl:CouldUse(device) then return false, DarkRP.getPhrase("electricity_move_closer") end
	if printer and (device:GetPolice() or device:GetBraindead()) then return false, DarkRP.getPhrase("electricity_device_unavailable") end

	local config = DarkRP.Config.electricity
	local ports = self.Ports or wallPorts
	local connectedDevices = SERVER and #self.connections or self:GetConnectedDevices()
	local reconnect = device:GetPowerSocket() == self
	if reconnect then connectedDevices = connectedDevices - 1 end
	if connectedDevices >= math.min(#ports, config.maxDevicesPerSocket) then return false, DarkRP.getPhrase("electricity_socket_full") end

	local connectorPos = device:LocalToWorld(device.PowerConnectorPos)

	local previous = SERVER and reconnect and device.powerConnection
	local nearest, distance = nil, config.cableLength ^ 2

	for port, anchor in ipairs(ports) do
		if self:GetBodygroup(port) == 0 or previous and previous.port == port or CLIENT and reconnect then
			local dist = self:LocalToWorld(anchor):DistToSqr(connectorPos)
			if dist < distance then nearest, distance = port, dist end
		end
	end

	if not nearest then return false, DarkRP.getPhrase("electricity_cable_out_of_range") end
	return true, nil, nearest, ports[nearest]
end

if not CLIENT then return end

local fullColor = Color(255, 0, 0)

function ENT:UseTooltip()
	if vgui.CursorVisible() then return end

	local used = self:GetConnectedDevices()
	if self.IsPowerStrip and not IsValid(self:GetPowerSocket()) then return DarkRP.getPhrase("power_strip_unplugged"), fullColor end
	local total = math.min(#(self.Ports or wallPorts), DarkRP.Config.electricity.maxDevicesPerSocket)

	if used >= total then
		return DarkRP.getPhrase("electricity_socket_full_tooltip", used, total), fullColor
	end

	return DarkRP.getPhrase("electricity_socket_connect_tooltip", used, total)
end

function ENT:Draw()
	self:DrawModel()
end

