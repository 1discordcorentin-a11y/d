-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_slots/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Machine à sous"
ENT.Author = "Claude"
ENT.Category = "Casino"
ENT.Spawnable = true
ENT.AdminOnly = true -- mets false si tu veux que tout le monde puisse la sortir

PULSE_SLOTS = PULSE_SLOTS or {}
local C = PULSE_SLOTS

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
C.Model          = "models/props/slotmachine/slotmachinefinal.mdl"
C.Bets           = {20, 50, 100, 500, 1000, 5000} -- mises possibles
C.UseDistance    = 200
C.ReelStops      = {1.4, 2.0, 2.6}  -- arrêt de chaque rouleau (secondes)
C.SpinTime       = 2.6              -- durée totale du tour

C.JackpotSeed    = 5000   -- valeur de départ du jackpot après un gain
C.JackpotCut     = 0.03   -- % de chaque mise ajouté au jackpot (3 %)
C.JackpotMinBet  = 100    -- mise minimum pour gagner TOUT le jackpot
C.JackpotMult    = 100    -- en dessous de cette mise : le triple 7 paie x100

------------------------------------------------------------
-- RÈGLES
------------------------------------------------------------
-- Bande d'un rouleau (32 positions, tirage uniforme : c'est elle qui fait les probabilités)
C.Strip = {
    "bell","plum","bell","lemon","bar","lemon","bell","seven",
    "lemon","cherry","plum","seven","cherry","bell","bar","cherry",
    "bar","plum","cherry","plum","cherry","plum","lemon","cherry",
    "lemon","seven","cherry","lemon","plum","lemon","bell","cherry",
}

-- gain (multiplicateur de la mise) pour 3 symboles identiques sur la ligne
-- (seuls les triples paient : très peu de tours gagnants)
C.Pay3 = {cherry = 20, lemon = 10, plum = 16, bell = 30, bar = 80}
C.PayCherry2 = 0   -- 2 cerises   (0 = ne paie pas)
C.PayCherry1 = 0   -- 1 cerise    (0 = ne paie pas)
C.PaySeven2  = 0   -- 2 sept      (0 = ne paie pas)

local function Count(a, b, c, sym)
    local n = 0
    if a == sym then n = n + 1 end
    if b == sym then n = n + 1 end
    if c == sym then n = n + 1 end
    return n
end

-- retourne le multiplicateur et le type de gain
function C.Eval(a, b, c)
    if a == b and b == c then
        if a == "seven" then return C.JackpotMult, "jackpot" end
        return C.Pay3[a], "triple"
    end
    local ch = Count(a, b, c, "cherry")
    if ch == 2 then return C.PayCherry2, "cherry2" end
    if ch == 1 then return C.PayCherry1, "cherry1" end
    if Count(a, b, c, "seven") == 2 then return C.PaySeven2, "seven2" end
    return 0, "none"
end

function C.IsValidBet(b)
    for _, v in ipairs(C.Bets) do
        if v == b then return true end
    end
    return false
end

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "User")
    self:NetworkVar("Bool", 0, "Spinning")
end

