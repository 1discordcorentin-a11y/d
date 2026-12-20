-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/pickaxe_gold.lua
AddCSLuaFile()

SWEP.Author                     = "Roast"
SWEP.Category                   = "Roast's SWEPs"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false

SWEP.Base = "pickaxe"
SWEP.PrintName 		            = "Gold Pickaxe"
SWEP.DamageMin = 12
SWEP.DamageMax = 22
SWEP.Delay = 0.55

SWEP.Material = "models/shiny"
local gold = Color(255, 215, 0, 255)

function SWEP:PreDrawViewModel(vm)
	vm:SetMaterial(self.Material)
	render.SetColorModulation(gold.r / 255, gold.g / 255, gold.b / 255)
end

function SWEP:ViewModelDrawn(vm)
	render.SetColorModulation(1, 1, 1)
	if !IsValid(vm) then return end
	vm:SetMaterial("")
end

function SWEP:DrawWorldModel()
	self:SetMaterial(self.Material)
	render.SetColorModulation(gold.r / 255, gold.g / 255, gold.b / 255)
	self:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

