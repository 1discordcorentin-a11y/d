-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_roulette/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Table de Roulette"
ENT.Author = "Claude"
ENT.Category = "Casino"
ENT.Spawnable = true
ENT.AdminOnly = true -- mets false si tu veux que tout le monde puisse la sortir

PULSE_ROULETTE = PULSE_ROULETTE or {}
local C = PULSE_ROULETTE

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
C.Model       = "models/models/vw_prop_casino_roulette_01.mdl"
C.MinBet      = 20      -- mise minimum par case ($)
C.MaxBet      = 50000   -- mise maximum par case ($)
C.BetTime     = 25      -- secondes pour miser (démarre à la 1ère mise)
C.SpinTime    = 8       -- durée du tour de roue
C.ResultTime  = 6       -- durée d'affichage du résultat
C.UseDistance = 200     -- distance max pour jouer
C.MaxBetSpots = 30      -- nb max de cases différentes par joueur

------------------------------------------------------------
-- REGLES (roulette européenne, 1 seul zéro)
------------------------------------------------------------
C.Wheel = {0,32,15,19,4,21,2,25,17,34,6,27,13,36,11,30,8,23,10,5,24,16,33,1,20,14,31,9,22,18,29,7,28,12,35,3,26}

C.Index = {}
for i, n in ipairs(C.Wheel) do C.Index[n] = i - 1 end

C.Reds = {}
for _, n in ipairs({1,3,5,7,9,12,14,16,18,19,21,23,25,27,30,32,34,36}) do C.Reds[n] = true end

-- gain net par type de mise (la mise est rendue en plus en cas de victoire)
C.BetTypes = {
    straight = 35, -- plein (un numéro)
    dozen    = 2,  -- douzaine 1/2/3
    column   = 2,  -- colonne 1/2/3
    red = 1, black = 1, odd = 1, even = 1, low = 1, high = 1,
}

function C.IsWin(t, v, n)
    if t == "straight" then return n == v end
    if n == 0 then return false end -- le zéro fait perdre toutes les chances simples
    if t == "red" then return C.Reds[n] == true end
    if t == "black" then return not C.Reds[n] end
    if t == "odd" then return n % 2 == 1 end
    if t == "even" then return n % 2 == 0 end
    if t == "low" then return n <= 18 end
    if t == "high" then return n >= 19 end
    if t == "dozen" then return math.ceil(n / 12) == v end
    if t == "column" then return ((n - 1) % 3) + 1 == v end
    return false
end

function C.Label(t, v)
    if t == "straight" then return "Numéro " .. v end
    if t == "dozen" then return "Douzaine " .. v end
    if t == "column" then return "Colonne " .. v end
    local l = {red = "Rouge", black = "Noir", odd = "Impair", even = "Pair", low = "Manque (1-18)", high = "Passe (19-36)"}
    return l[t] or t
end

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Phase")   -- 0 attente, 1 mises, 2 roue, 3 résultat
    self:NetworkVar("Int", 1, "Result")
    self:NetworkVar("Float", 0, "EndTime")
    self:NetworkVar("String", 0, "History")
end

