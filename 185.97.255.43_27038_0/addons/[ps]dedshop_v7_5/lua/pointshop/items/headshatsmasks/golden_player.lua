-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/headshatsmasks/golden_player.lua

ITEM.Name = "Золотой игрок"
ITEM.Price = 4000
ITEM.Model = "models/props_lab/huladoll.mdl"
function ITEM:OnEquip(ply)
    ply:SetMaterial("models/shiny")
    ply:SetColor(Color(255,215,0))
end
function ITEM:OnHolster(ply)
    ply:SetMaterial("")
    ply:SetColor(Color(255,255,255))
end

