-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/pg-5.lua
ITEM.Name = "PG-5 Phalanx"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_shotgun.mdl"
ITEM.WeaponClass = "pg-5"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/c_shotgun.mdl"
ITEM.WorldModel = "models/weapons/w_shotgun.mdl"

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

