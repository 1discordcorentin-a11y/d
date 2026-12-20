-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/pg-1.lua
ITEM.Name = "PG-1 Defender"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_pist_fiveseven.mdl"
ITEM.WeaponClass = "pg-1"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/cstrike/c_pist_fiveseven.mdl"
ITEM.WorldModel = "models/weapons/w_pist_fiveseven.mdl"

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

