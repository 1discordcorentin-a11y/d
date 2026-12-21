-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_generator/shared.lua
ENT.Type = "anim"
ENT.Base = "rp_power_socket"
ENT.PrintName = CLIENT and DarkRP.getPhrase("rp_generator") or "Portable generator"
ENT.Spawnable = false
ENT.Model = "models/nxserv/generator.mdl"
ENT.Ports = {Vector(11.975, 3, 11.4), Vector(11.975, 7, 11.4)}

function ENT:SetupDataTables()
	self.BaseClass.SetupDataTables(self)
	self:NetworkVar("Entity", 0, "owning_ent")
	-- Match the shared Entity:GetFuel slot used by the can and inventory.
	self:NetworkVar("Float", 29, "Fuel")
	self:NetworkVar("Bool", 0, "Running")

	if SERVER then
		self:NetworkVarNotify("Running", function(ent, _, old, running)
			if old == running then return end

			if not running then
				ent:DisconnectAll()
				if ent.engineSound then ent.engineSound:FadeOut(.2) end
				return
			end

			if ent.engineSound then ent.engineSound:Stop() end
			ent.engineSound = CreateSound(ent, "ambient/machines/diesel_engine_idle1.wav")
			ent.engineSound:SetSoundLevel(75)
			ent.engineSound:PlayEx(.65, 100)
		end)
	end
end

function ENT:CanPocket()
	return not self:GetRunning() and self:GetConnectedDevices() == 0
end

function ENT:CanConnectDevice(pl, device)
	if not self:GetRunning() then return false, DarkRP.getPhrase("generator_off") end
	return self.BaseClass.CanConnectDevice(self, pl, device)
end

if not CLIENT then return end

function ENT:UseTooltip()
	if vgui.CursorVisible() then return end
	if self:GetFuel() <= 0 then return DarkRP.getPhrase("generator_empty") end
	if not self:GetRunning() then return DarkRP.getPhrase("generator_start", self:GetFuel()) end
	if LocalPlayer():KeyDown(IN_SPEED) then return DarkRP.getPhrase("generator_stop", self:GetFuel()) end

	return DarkRP.getPhrase("generator_running", self:GetFuel(), self:GetConnectedDevices(), #self.Ports)
end

