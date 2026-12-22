-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/pp_disguise.lua
local module = "pp/equipment/modules/disguise/"

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile(module .. "sh_disguise.lua")
	AddCSLuaFile(module .. "cl_disguise.lua")
end

local disguise = include(module .. "sh_disguise.lua")
if SERVER then include(module .. "sv_disguise.lua") else include(module .. "cl_disguise.lua") end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Kit de déguisement"
SWEP.Author = "Projet Patate"
SWEP.Category = "Projet Patate"
SWEP.Instructions = "Clic gauche sur un corps pour prendre son identité, ou dans le vide pour la remettre. "
	.. "Clic droit pour la retirer."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.IconOverride = "entities/pp_disguise.png"
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.DrawAmmo = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 5
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:DrawWorldModel() end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if SERVER then disguise.Use(self) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)
	if SERVER then disguise.Remove(self) end
end

function SWEP:OnDrop()
	if SERVER then disguise.Detach(self) end
end

function SWEP:OwnerChanged()
	if SERVER then disguise.Detach(self) end
end

function SWEP:OnRemove()
	if SERVER then disguise.Detach(self) end
end

