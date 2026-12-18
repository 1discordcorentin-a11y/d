-- oink.industries
-- lua source: addons/rp_foodmode/lua/entities/hfm_kiosk/shared.lua
ENT.Type = "anim"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.PrintName = "Киоск"
ENT.Category = "Food mode"

ENT.Spawnable = false
ENT.AdminOnly = false

ENT.IsShop = true

function ENT:SetupDataTables()
	self:NetworkVar( "Entity",	0, "ShopOwner" )
	self:NetworkVar( "String",	0, "ShopName" )
	self:NetworkVar( "Int", 	0, "ConID" )
end
