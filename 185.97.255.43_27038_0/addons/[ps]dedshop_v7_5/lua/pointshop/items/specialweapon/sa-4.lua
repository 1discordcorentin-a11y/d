-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/sa-4.lua
ITEM.Name = "SA-4 Foxtrot"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_rif_m4a1.mdl"
ITEM.WeaponClass = "sa-4"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/cstrike/c_rif_m4a1.mdl"
ITEM.WorldModel = "models/weapons/w_rif_m4a1.mdl"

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

