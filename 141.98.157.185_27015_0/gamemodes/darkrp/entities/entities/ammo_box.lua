-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ammo_box.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Ammo Box"
ENT.Author = "roast"
ENT.Base = "base_destroyable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Model = "models/items/ammocrate_smg1.mdl"

function ENT:OnInit()
	self:SetUses(20)
end

function ENT:Use(act, caller)
	self.Used = true
	if not IsValid(caller) or not caller:IsPlayer() then return end
	if (self:GetUses() or 0) <= 0 then
		self:Remove()
		return
	end

	-- Refill most ammo types. Intentionally excludes rocket ammo.
	caller:GiveAmmo(160, "smg1")
	caller:GiveAmmo(160, "pistol")
	caller:GiveAmmo(160, "ar2")
	caller:GiveAmmo(36, "buckshot")
	caller:GiveAmmo(24, "357")
	caller:GiveAmmo(6, "SniperPenetratedRound")
	caller:GiveAmmo(4, "xbowbolt")
	self:SetUses(self:GetUses() - 1)
	if self:GetUses() <= 0 then
		self:Remove()
	end
end

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Uses")
end 

if CLIENT then
	local color_white = Color(250, 250, 250)
	local color_black = Color(0, 0, 0)
	local math_sin = math.sin
	local draw_SimpleTextOutlined = draw.SimpleTextOutlined

	function ENT:Draw()
		self:DrawModel()
		local Pos = self:GetPos()
		local Ang = self:GetAngles()
		local dist = Pos:DistToSqr(LocalPlayer():GetPos())
		if (dist > 40000) then return end
		color_white.a = (40000 - dist) / 100
		color_black.a = (40000 - dist) / 100
		Ang:RotateAroundAxis(Ang:Up(), 90)
		Ang:RotateAroundAxis(Ang:Forward(), 85)
		cam.Start3D2D((Pos + Ang:Up() * 12.62) + Ang:Right() * 4, Ang, 0.11)
			draw_SimpleTextOutlined(self:GetUses() .. "/20 Uses", "npc_overhead", 0, math_sin(CurTime() * 2) * 20 - 225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)		
		cam.End3D2D()
	end
end

if SERVER then
	hook.Add("playerBoughtCustomEntity", "AmmoBox.BlockInventory", function(ply, tblEnt, ent)
		if IsValid(ent) and ent:GetClass() == "ammo_box" then
			ent.CanPickup = function() return false end
		end
	end)
end

Inventory.RegisterItem({
	Name = "Ammo Box",
	Description = "Refills most ammo, 20 uses.",
	Class = "ammo_box",
	Model = ENT.Model,
	Stackable = false,
	Entity = "ammo_box", 
	Rarity = Loot.COMMON,
	BlockRemove = true,
	Tag = "ammo",
	Base = "base_commodity",
	ShouldSave = true 
})

Crafting.RegisterRecipe("ammo_box", {
    ["junk"] = 1,
    ["plastic"] = 1,
    ["bronze_ore"] = 4,
}, "Ammo Box", "Refills most ammo, 20 uses.", "ammo_box", "ammo_box", ENT.Model, "Entities")
