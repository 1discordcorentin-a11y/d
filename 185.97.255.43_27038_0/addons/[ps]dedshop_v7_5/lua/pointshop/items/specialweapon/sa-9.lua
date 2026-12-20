-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/sa-9.lua
ITEM.Name = "SA-9 Trinity Semi-Auto"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_snip_scout.mdl"
ITEM.WeaponClass = "sa-9"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/cstrike/c_snip_scout.mdl"
ITEM.WorldModel = "models/weapons/w_snip_scout.mdl"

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

