-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_tablet_barricade.lua
if SERVER then AddCSLuaFile() end
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
local M = include("pp/air_support/devices/sh_multidevice.lua")
local PANEL_CLASS = "pp_tablet_barricade_panel"
D.FixedDefinition(ENT, "Barricade mobile")
ENT.Model = M.Model.barricade
ENT.PPLVSLiveries = true

function ENT.CanPPPrint()
	if not M.ModelMounted(M.Model.barricade) then return M.Printable(M.Model.barricade) end
	for _, model in ipairs(M.Panels) do
		if not M.ModelMounted(model) then return false, "Une pièce de la barricade THE FINALS est manquante." end
	end

	return true
end

if not SERVER then return end

-- Le socle reçoit la livrée de la tablette après la création des panneaux.
function ENT:ST_SyncCamo()
	local skin = self:GetSkin()
	for panel in pairs(self.PPFinalsPanels) do
		if IsValid(panel) and panel:SkinCount() == 3 then panel:SetSkin(skin) end
	end
end

function ENT:Initialize()
	if not self.CanPPPrint() then self:Remove() return end
	self:SetModel(M.Model.barricade)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_NONE)
	self.PPFinalsPanels = {}
	local parent = self
	for index = 1, #M.Panels do
		local panel = ents.Create(PANEL_CLASS)
		if not IsValid(panel) then self:Remove() return end
		panel.PPPanelSlot = index
		panel:SetCreator(self:GetCreator())
		panel:SetPos(self:GetPos())
		panel:SetAngles(self:GetAngles())
		panel:Spawn()
		if not IsValid(panel) or panel:IsMarkedForDeletion() then self:Remove() return end
		panel:Activate()
		self.PPFinalsPanels[panel] = true
		self:DeleteOnRemove(panel)
		panel:CallOnRemove("projetpatate/barricade/panel-lost", function(removed)
			if not IsValid(parent) or parent:IsMarkedForDeletion() then return end
			parent.PPFinalsPanels[removed] = nil
			if not next(parent.PPFinalsPanels) then parent:Remove() end
		end)
	end
	if not D.Track(self) then return end
	M.PlayAt(self:WorldSpaceCenter(), "deploy", 72)
end

