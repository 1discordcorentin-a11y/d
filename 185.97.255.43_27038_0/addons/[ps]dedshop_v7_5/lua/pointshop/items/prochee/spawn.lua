-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/prochee/spawn.lua
ITEM.Name = "Personal Spawn Pad"
ITEM.Price = 25
ITEM.Model = "models/maxofs2d/hover_plate.mdl"
ITEM.WeaponClass = "personal-spawn-pad-swep"
ITEM.SingleUse = true


function ITEM:OnBuy(ply)
    ply:Give(self.WeaponClass)
    ply:SelectWeapon(self.WeaponClass)
end


function ITEM:OnEquip(ply)
    ply:Give(self.WeaponClass)
    ply:SelectWeapon(self.WeaponClass)
end


function ITEM:OnHolster(ply)
    ply:StripWeapon(self.WeaponClass)
end


function ITEM:OnSell(ply)
    ply:StripWeapon(self.WeaponClass)
end

