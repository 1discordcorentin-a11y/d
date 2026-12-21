-- oink.industries
-- lua source: addons/gmod_balancesystem/lua/balancesystem/client/cl_itemslist.lua
CreateClientConVar("classicbox_armoronspawn","1",true,true)
list.Set("ContentCategoryIcons","Предметы из магазина","icon16/money_dollar.png")

local consumable_sweps={
["m9k_m79gl_temp"]=true,
["m9k_ex41_temp"]=true,
["m9k_nerve_gas_temp"]=true,
["m9k_rpg7_temp"]=true,
["m9k_matador_temp"]=true,
["m9k_m202_temp"]=true,
["m9k_milkormgl_temp"]=true,
["m9k_orbital_strike_temp"]=true,
["m9k_davy_crockett_temp"]=true
}

hook.Add("PointShop_SellItem","PointShop_ConsumableSWEPS",function(item)
if consumable_sweps[item]then
 return LocalPlayer():HasWeapon(string.sub(item,1,-6))
end
end)
