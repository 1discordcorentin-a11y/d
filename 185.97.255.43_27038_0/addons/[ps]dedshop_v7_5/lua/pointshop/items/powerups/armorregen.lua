-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/armorregen.lua
local CD_ON_DAMAGE = 3

local get_identifier = function(pl)
    if not IsValid(pl) then return nil end
    return "PS_RegenArmor_" .. pl:SteamID64()
end

local delete_regen_timer = function(pl)
    local identifier = get_identifier(pl)
    if identifier then
        timer.Remove(identifier)
    end
end

local create_regen_timer = function(pl)
    if not IsValid(pl) then return end
    local identifier = get_identifier(pl)
    if not identifier then return end

    timer.Create(identifier, 1, 0, function()
        if not IsValid(pl) then
            delete_regen_timer(pl)
            return
        end
        if (pl.cd_on_regen or 0) > CurTime() then
            return
        end
        pl:SetArmor(math.min(pl:GetMaxArmor(), pl:Armor() + 5))
    end)
end

ITEM.Name = "Реген Брони"
ITEM.Enabled = true
ITEM.Price = 150000
ITEM.Model = "models/items/battery.mdl"

ITEM.OnEquip = function(self, pl)
    if IsValid(pl) then
        create_regen_timer(pl)
    end
end

ITEM.OnHolster = function(self, pl)
    delete_regen_timer(pl)
end

ITEM.OnSell = function(self, pl)
    delete_regen_timer(pl)
end

hook.Add("EntityTakeDamage", "ps_cd_on_regen", function(pl)
    pl.cd_on_regen = CurTime() + CD_ON_DAMAGE
end)

