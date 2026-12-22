-- oink.industries
-- lua source: addons/gmodrp_return/lua/autorun/sh_return.lua
MRETURN = MRETURN or {}

MRETURN.DEBUG = false

MRETURN.AWAY_TIME = 60 * 60 * 24 * 30
MRETURN.MIN_PLAYTIME = 60 * 60 * 3
MRETURN.FUNDS = 5000
MRETURN.PLUS_TIME = 60 * 60 * 24 * 14

---@param gmodrp boolean сервер gmodrp (иначе infinity)
function MRETURN.GetAwards(gmodrp)
    return {
        {
            icon = 'daily_bonus/rubles.png',
            name = { '5.000', 'Рублей' },
        },
    }
end

---@param gmodrp boolean
---@return string
function MRETURN.PlusName(gmodrp)
    return gmodrp and 'GmodRP+' or 'Infinity+'
end

