-- oink.industries
-- lua source: addons/pp_air_support/lua/autorun/sh_pp_tablet_personal_care.lua
local visualPath = "pp/air_support/modules/logistics/cl_tablet_companion_visual.lua"
local lifecyclePath = "pp/air_support/modules/logistics/sh_tablet_companion_lifecycle.lua"
if SERVER then
	AddCSLuaFile()
	AddCSLuaFile(visualPath)
	AddCSLuaFile(lifecyclePath)
	AddCSLuaFile("pp/air_support/modules/logistics/cl_tablet_companion_kit.lua")
end

local bindCare = SERVER and include("pp/air_support/modules/logistics/sv_tablet_personal_care.lua")
local bindVisual = CLIENT and include(visualPath)
local bindLifecycle = include(lifecyclePath)
local PULSE_POINT = Vector(0, 0, 18)
local PULSE_LENGTH = 0.45
local halo = CLIENT and Material("sprites/light_glow02_add")

local function declarePulse(self)
	self:NetworkVar("Float", 0, "SupportPulseAt")
	self:NetworkVar("Float", 1, "CompanionAssemblyAt")
	self:NetworkVar("Float", 2, "CareEffectAt")
	self:NetworkVar("Entity", 0, "CareTargetA")
	self:NetworkVar("Entity", 1, "CareTargetB")
	if self.CompanionMode == "guard" then
		self:NetworkVar("Entity", 3, "GuardTarget")
		self:NetworkVar("Bool", 0, "GuardLocked")
		self:NetworkVar("Float", 3, "FieldPulseAt")
		self:NetworkVar("Float", 4, "GuardCoolUntil")
		if CLIENT and PPTabletDevices and PPTabletDevices.BindGuardFX then PPTabletDevices.BindGuardFX(self) end
	end
	self:NetworkVar("Vector", 0, "CompanionAssemblyPoint")
end

local function drawPulse(self)
	local started = self:GetSupportPulseAt()
	local age = CurTime() - started
	if started == 0 or age < 0 or age > PULSE_LENGTH then return end
	local tint = self.PulseColor
	local fraction = age / PULSE_LENGTH
	local size = 10 + 16 * fraction
	render.SetMaterial(halo)
	local point = self:CompanionPresentationPoint(PULSE_POINT)
	render.DrawSprite(point, size, size, Color(tint[1], tint[2], tint[3], 210 * (1 - fraction)))
end

local function registerCare(class, name, mode, color)
	local definition = {
		Type = "anim",
		Base = "base_anim",
		PrintName = name,
		Category = "Projet Patate",
		Spawnable = false,
		AdminOnly = true,
		DoNotDuplicate = true,
		PhysgunDisabled = true,
		CompanionMode = mode,
		RenderGroup = RENDERGROUP_BOTH,
		SetupDataTables = declarePulse,
	}
	if SERVER then bindCare(definition, mode) end
	if CLIENT then bindVisual(definition, mode) end
	if CLIENT then
		definition.PulseColor = color
		local originalDraw = definition.DrawTranslucent
		function definition:DrawTranslucent()
			if originalDraw then originalDraw(self) end
			if self.CompanionDrawCare then self:CompanionDrawCare() end
			if self.PulseColor then drawPulse(self) end
			if mode == "guard" and PPTabletDevices and PPTabletDevices.DrawGuardLink then
				PPTabletDevices.DrawGuardLink(self, self.PPGuardMuzzle)
			end
		end
	end
	bindLifecycle(definition)
	scripted_ents.Register(definition, class)
end

registerCare("pp_tablet_medic_companion", "Compagnon médical", "medical")
registerCare("pp_tablet_maintenance_companion", "Compagnon de maintenance", "maintenance")
registerCare("pp_tablet_guard_companion", "Compagnon d’interception", "guard", {74, 173, 255})
registerCare("pp_tablet_filter_companion", "Compagnon chimique", "filter", {129, 223, 100})
registerCare("pp_tablet_thermal_companion", "Compagnon thermique", "thermal", {255, 138, 64})

