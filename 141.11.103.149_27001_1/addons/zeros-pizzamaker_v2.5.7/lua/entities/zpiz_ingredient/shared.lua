-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/entities/zpiz_ingredient/shared.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PrintName = "Base Ingredient"
ENT.Author = "ClemensProduction aka Zerochain"
ENT.Information = "info"
ENT.Category = "Zeros PizzaMaker"
ENT.Model = "models/props_borealis/bluebarrel001.mdl"
ENT.AutomaticFrameAdvance = true
ENT.DisableDuplicator = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "IngredientID")

	if (SERVER) then
		self:SetIngredientID(-1)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53

