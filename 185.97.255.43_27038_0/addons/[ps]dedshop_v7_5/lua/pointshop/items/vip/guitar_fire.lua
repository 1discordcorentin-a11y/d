-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/guitar_fire.lua
ITEM.Name = 'Гитара Возмездия'
ITEM.Price = 5000000
ITEM.Model = 'models/props_phx/misc/fender.mdl'
ITEM.WeaponClass = 'weapon_guitar_fire'
ITEM.SingleUse = false

function ITEM:OnBuy(ply)
    ply:Give(self.WeaponClass)
    ply:SelectWeapon(self.WeaponClass)
end

function ITEM:OnSell(ply)
    ply:StripWeapon(self.WeaponClass)
end

function ITEM:OnEquip(ply)
    ply:Give(self.WeaponClass)
    ply:SelectWeapon(self.WeaponClass)
end

function ITEM:OnHolster(ply)
    ply:StripWeapon(self.WeaponClass)
end
