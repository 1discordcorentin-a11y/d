-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/p-5.lua
ITEM.Name = "P-5 Hurricane"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_rif_ak47.mdl"
ITEM.WeaponClass = "p-5"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/cstrike/c_rif_ak47.mdl"
ITEM.WorldModel = "models/weapons/w_rif_ak47.mdl"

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

