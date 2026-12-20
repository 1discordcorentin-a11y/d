-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/sh_variation.lua
function Inventory.ApplyVariationToModel(item, self)
	local class = item:GetClass()
	if item.Variations && item.Variations[class] then
		self:SetModel(item.Variations[class].model)
		if item.Variations[class].scale then
			self:SetModelScale(item.Variations[class].scale)
		end
		if item.Variations[class].color then
			self:SetColor(item.Variations[class].color)
		end
		item.Rarity = item.Variations[class].rarity
	elseif item:GetEntity() == "spawned_weapon" then
		local wep = weapons.GetStored(item:GetClass())
		if wep && wep.WorldModel then
			self:SetModel(wep.WorldModel)
			self:PhysicsInit(SOLID_VPHYSICS)
			item.Model = wep.WorldModel
			local phys = self:GetPhysicsObject()
			if (phys:IsValid()) then
				phys:Wake()
			end
		end
	end
end
