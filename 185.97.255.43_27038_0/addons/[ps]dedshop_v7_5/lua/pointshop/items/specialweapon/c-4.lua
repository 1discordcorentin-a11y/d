-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/specialweapon/c-4.lua
ITEM.Name = "C-4 Rainbow"
ITEM.Price = 500000
ITEM.Model = "models/weapons/w_snip_g3sg1.mdl"
ITEM.WeaponClass = "c-4"
ITEM.SingleUse = false

-- информация о моделях оружия
ITEM.ViewModel = "models/weapons/cstrike/c_snip_g3sg1.mdl"
ITEM.WorldModel = "models/weapons/w_snip_g3sg1.mdl"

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

