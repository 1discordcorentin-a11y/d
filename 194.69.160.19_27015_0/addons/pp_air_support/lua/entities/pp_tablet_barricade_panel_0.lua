-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_tablet_barricade_panel.lua
if SERVER then AddCSLuaFile() end
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
local M = include("pp/air_support/devices/sh_multidevice.lua")
D.FixedDefinition(ENT, "Panneau de barricade")

if not SERVER then return end

function ENT:Initialize()
	local index = self.PPPanelSlot
	local model = index and M.Panels[index]
	if not model or not M.ModelMounted(model) then self:Remove() return end
	D.InitFixed(self, model, 0, 500)
end

ENT.OnTakeDamage = D.DamageFixed

