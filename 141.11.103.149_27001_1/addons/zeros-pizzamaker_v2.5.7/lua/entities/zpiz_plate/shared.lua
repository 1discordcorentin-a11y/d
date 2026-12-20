-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/entities/zpiz_plate/shared.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PrintName = "Plate"
ENT.Author = "ClemensProduction aka Zerochain"
ENT.Information = "info"
ENT.Category = "Zeros PizzaMaker"
ENT.Model = "models/maxofs2d/hover_plate.mdl"
ENT.DisableDuplicator = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "PizzaID")
	self:NetworkVar("Float", 0, "PizzaWaitTime")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

	if (SERVER) then
		self:SetPizzaID(-1)
		self:SetPizzaWaitTime(-1)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

