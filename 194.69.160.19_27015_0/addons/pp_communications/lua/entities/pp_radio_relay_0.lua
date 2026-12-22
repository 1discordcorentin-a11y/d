-- oink.industries
-- lua source: addons/pp_communications/lua/entities/pp_radio_relay.lua
if SERVER then AddCSLuaFile() end
local project = include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("radio_policy")
local policy = PPGM.RadioPolicy
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Relais radio"
ENT.IconOverride = "pp_ui/icons/pp_radio_relay.png"
ENT.Category = "Projet Patate"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Editable = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "RelayCamp", {KeyName = "camp", Edit = {
		type = "Combo", values = {Fondation = 1, ["Événement"] = 2, GI = 3, CMO = 4, ["Libérateurs"] = 5}, order = 1, title = "Camp",
	}})
	self:NetworkVar("Int", 1, "Capacity", {KeyName = "resistance", Edit = {
		type = "Int", min = 1, max = 100000, order = 2, title = "Points de vie maximum",
	}})
	self:NetworkVar("Int", 2, "Integrity")
	self:NetworkVar("Bool", 0, "Compromised")
end

function ENT:CanEditVariables(ply)
	return IsValid(ply) and (ply:IsAdmin() or PP_Core and PP_Core.IsStaff and PP_Core.IsStaff(ply) == true)
end

if CLIENT then
	function ENT:Draw()
		self:DrawModel()
		if self:GetPos():DistToSqr(EyePos()) > 360 ^ 2 or render.GetRenderTarget() then return end
		local world = PP and PP.UI and PP.UI.World
		if not world or not world.ServiceLabel then return end
		local title = "Relais · " .. (policy.RelayNames[self:GetRelayCamp()] or "—")
		local info = self:GetIntegrity() .. " / " .. self:GetCapacity() .. " PV"
		if self:GetIntegrity() == 0 then info = "Hors service · " .. info end
		if PPGM.EMP.Active(self) then info = "IEM · " .. info end
		if self:GetCompromised() then info = info .. " · Compromis" end
		world.ServiceLabel(self, title, "radio_relay", info)
	end

	return
end

function ENT:PPOnEMPStart()
	policy:UpdateRelay(self)
end
ENT.PPOnEMPEnd = ENT.PPOnEMPStart

function ENT:ResetAccess()
	self.PPRevision = (self.PPRevision or 0) + 1
	self.PPAccessKey = "radio:" .. self:GetCreationID() .. ":" .. self.PPRevision
	self:SetCompromised(false)
end

function ENT:SetRelayHealth(hp)
	local value = math.Clamp(math.floor(hp), 0, self:GetCapacity())
	local changed = (self:GetIntegrity() == 0) ~= (value == 0)
	self:SetIntegrity(value)
	self:SetHealth(value)
	if not changed then return end
	self:SetColor(value > 0 and color_white or Color(65, 68, 74))
	self:EmitSound(value > 0 and "buttons/button14.wav" or "ambient/energy/spark5.wav", 70)
	policy:UpdateRelay(self)
end

function ENT:Initialize()
	self:SetModel("models/props_lab/reciever01d.mdl")
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end
	self:SetRelayCamp(1)
	self:SetCapacity(500)
	self:SetMaxHealth(500)
	self:SetHealth(500)
	self:SetIntegrity(500)
	self:ResetAccess()
	policy:UpdateRelay(self)
	self:NetworkVarNotify("RelayCamp", function(ent, _, old, value)
		if old == value then return end
		ent:ResetAccess()
		timer.Simple(0, function()
			if not IsValid(ent) then return end
			if not policy.RelayNames[ent:GetRelayCamp()] then ent:SetRelayCamp(1) end
			policy:UpdateRelay(ent)
		end)
	end)
	self:NetworkVarNotify("Capacity", function(ent, _, old, value)
		if old == value then return end
		timer.Simple(0, function()
			if not IsValid(ent) then return end
			local maximum = math.Clamp(ent:GetCapacity(), 1, 100000)
			if maximum ~= ent:GetCapacity() then ent:SetCapacity(maximum) end
			local ratio = ent:GetIntegrity() / math.max(ent:GetMaxHealth(), 1)
			ent:SetMaxHealth(maximum)
			ent:SetRelayHealth(math.ceil(maximum * ratio))
		end)
	end)
end

function ENT:OnTakeDamage(info)
	if self:GetIntegrity() <= 0 or info:GetDamage() <= 0 then return end
	self:SetRelayHealth(self:GetIntegrity() - info:GetDamage())
end

function ENT:RepairRelay()
	if self:GetIntegrity() < self:GetCapacity() then
		self:SetRelayHealth(self:GetIntegrity() + math.ceil(self:GetCapacity() * 0.04))
	end
end

function ENT:OnRemove()
	policy:UpdateRelay(self, true)
end

