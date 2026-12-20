-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/hpregen.lua
local CD_ON_DAMAGE = 5

local get_identifier = function(pl)
    if not IsValid(pl) then return nil end 
    return "PS_RegenHealth_" .. pl:SteamID64()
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
        pl:SetHealth(math.min(pl:GetMaxHealth(), pl:Health() + 1))
    end)
end

ITEM.Name = "Реген ХП"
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
    if IsValid(pl) then
        pl.cd_on_regen = CurTime() + CD_ON_DAMAGE
    end
end)

