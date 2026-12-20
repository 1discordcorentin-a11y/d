-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_poker/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Table de Poker (3 cartes)"
ENT.Author = "Claude"
ENT.Category = "Casino"
ENT.Spawnable = true
ENT.AdminOnly = true -- mets false si tu veux que tout le monde puisse la sortir

PULSE_POKER = PULSE_POKER or {}
local C = PULSE_POKER

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
C.Model         = "models/models/vw_prop_casino_3cardpoker_01.mdl"
C.MinBet        = 20      -- mise minimum (ante / pair plus) ($)
C.MaxBet        = 50000   -- mise maximum ($)
C.BetTime       = 15      -- secondes pour miser (démarre à la 1ère mise)
C.DecideTime    = 20      -- secondes pour choisir : jouer ou se coucher
C.RevealTime    = 3       -- délai avant la révélation du résultat
C.ResultTime    = 7       -- durée d'affichage du résultat
C.UseDistance   = 200     -- distance max pour jouer
C.MaxPlayers    = 6       -- joueurs max autour de la table

------------------------------------------------------------
-- CARTES : entier 0..51
--   rang  = c % 13 + 1   (1 = As, 11 = V, 12 = D, 13 = R)
--   couleur = floor(c / 13)  (0 pique, 1 coeur, 2 carreau, 3 trèfle)
------------------------------------------------------------
function C.Rank(c) return c % 13 + 1 end
function C.Suit(c) return math.floor(c / 13) end

------------------------------------------------------------
-- RÈGLES : Three Card Poker
------------------------------------------------------------
-- catégories : 0 carte haute, 1 paire, 2 couleur, 3 suite, 4 brelan, 5 quinte flush
C.HandNames = {[0] = "CARTE HAUTE", "PAIRE", "COULEUR", "SUITE", "BRELAN", "QUINTE FLUSH"}

-- bonus d'ante (payé si le joueur joue, même si le croupier gagne)
C.AnteBonus = {[3] = 1, [4] = 4, [5] = 5}

-- Pair Plus (gain net pour 1 misé, payé sur la main du joueur seule)
C.PairPlus = {[1] = 1, [2] = 4, [3] = 6, [4] = 30, [5] = 40}

local function Val(c)
    local r = C.Rank(c)
    return r == 1 and 14 or r
end

-- retourne categorie, {valeurs de départage}
function C.Eval(cards)
    local v = {Val(cards[1]), Val(cards[2]), Val(cards[3])}
    table.sort(v, function(a, b) return a > b end)

    local flush = C.Suit(cards[1]) == C.Suit(cards[2]) and C.Suit(cards[2]) == C.Suit(cards[3])
    local straight, high = false, v[1]
    if v[1] - v[2] == 1 and v[2] - v[3] == 1 then
        straight = true
    elseif v[1] == 14 and v[2] == 3 and v[3] == 2 then -- A-2-3
        straight, high = true, 3
    end

    if straight and flush then return 5, {high} end
    if v[1] == v[2] and v[2] == v[3] then return 4, {v[1]} end
    if straight then return 3, {high} end
    if flush then return 2, v end
    if v[1] == v[2] then return 1, {v[1], v[3]} end
    if v[2] == v[3] then return 1, {v[2], v[1]} end
    return 0, v
end

-- 1 si a > b, -1 si a < b, 0 si égalité
function C.Compare(a, b)
    local ca, ta = C.Eval(a)
    local cb, tb = C.Eval(b)
    if ca ~= cb then return ca > cb and 1 or -1 end
    for i = 1, math.max(#ta, #tb) do
        local x, y = ta[i] or 0, tb[i] or 0
        if x ~= y then return x > y and 1 or -1 end
    end
    return 0
end

-- le croupier se qualifie avec Dame-haute ou mieux
function C.DealerQualifies(cards)
    local cat, t = C.Eval(cards)
    return cat > 0 or t[1] >= 12
end

function ENT:SetupDataTables()
    -- 0 attente, 1 mises, 2 décision, 3 révélation, 4 résultat
    self:NetworkVar("Int", 0, "Phase")
    self:NetworkVar("Float", 0, "EndTime")
end

