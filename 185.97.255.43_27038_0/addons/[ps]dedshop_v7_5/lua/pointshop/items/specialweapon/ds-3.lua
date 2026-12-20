-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/ds-3.lua
ITEM.Name = "DS-3 Mercenary"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_smg_ump45.mdl"
ITEM.WeaponClass = "ds-3"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/cstrike/c_smg_ump45.mdl"
ITEM.WorldModel = "models/weapons/w_smg_ump45.mdl"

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

