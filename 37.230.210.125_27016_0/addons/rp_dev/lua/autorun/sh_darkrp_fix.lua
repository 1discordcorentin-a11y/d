-- oink.industries
-- lua source: addons/rp_dev/lua/autorun/sh_darkrp_fix.lua
DarkRP = DarkRP or {}
local function attachCurrency(str)
    return "$" .. str 
end

function DarkRP.formatMoney(n)
    if not n then return attachCurrency("0") end

    if n >= 1e14 then return attachCurrency(tostring(n)) end
    if n <= -1e14 then return "-" .. attachCurrency(tostring(math.abs(n))) end

    local negative = n < 0

    n = tostring(math.abs(n))
    local sep = sep or ","
    local dp = string.find(n, "%.") or #n + 1

    for i = dp - 4, 1, -3 do
        n = n:sub(1, i) .. sep .. n:sub(i + 1)
    end

    return (negative and "-" or "") .. attachCurrency(n)
end


if SERVER then 

    local meta = FindMetaTable("Player")
    function meta:addMoney(amount)
        self:AddMoney(amount)
    end

end 

function PLAYER:IsAdmjob()
    if (self:Team() == TEAM_ADMIN) or (self:Team() == TEAM_MOD) then
        return true
    else
        return false
    end
end 
