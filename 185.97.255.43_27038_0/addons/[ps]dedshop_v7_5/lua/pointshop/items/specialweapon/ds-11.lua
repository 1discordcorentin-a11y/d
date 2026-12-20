-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/ds-11.lua
ITEM.Name = "DS-11 Aggressor"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_rocket_launcher.mdl"
ITEM.WeaponClass = "ds-11"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/c_rpg.mdl"
ITEM.WorldModel = "models/weapons/w_rocket_launcher.mdl"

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

