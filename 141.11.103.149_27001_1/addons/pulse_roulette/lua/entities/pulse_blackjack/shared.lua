-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_blackjack/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Table de Blackjack"
ENT.Author = "Claude"
ENT.Category = "Casino"
ENT.Spawnable = true
ENT.AdminOnly = true -- mets false si tu veux que tout le monde puisse la sortir

PULSE_BLACKJACK = PULSE_BLACKJACK or {}
local C = PULSE_BLACKJACK

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
C.Model        = "models/models/h4_prop_casino_blckjack_01c.mdl"
C.MinBet       = 20      -- mise minimum ($)
C.MaxBet       = 50000   -- mise maximum ($)
C.BetTime      = 15      -- secondes pour miser (démarre à la 1ère mise)
C.TurnTime     = 20      -- secondes pour jouer (tirer / rester / doubler)
C.DealerDelay  = 0.9     -- délai entre chaque carte du croupier
C.ResultTime   = 6       -- durée d'affichage du résultat
C.UseDistance  = 200     -- distance max pour jouer
C.MaxPlayers   = 6       -- joueurs max autour de la table
C.Decks        = 6       -- nombre de jeux dans le sabot
C.BlackjackPay = 1.5     -- le blackjack paie 3 pour 2

------------------------------------------------------------
-- CARTES : entier 0..51
--   rang  = c % 13 + 1   (1 = As, 11 = V, 12 = D, 13 = R)
--   couleur = floor(c / 13)  (0 pique, 1 coeur, 2 carreau, 3 trèfle)
------------------------------------------------------------
function C.Rank(c) return c % 13 + 1 end
function C.Suit(c) return math.floor(c / 13) end

-- retourne le total, et true si la main est "soft" (un As compte 11)
function C.HandValue(cards)
    local total, aces = 0, 0
    for _, c in ipairs(cards) do
        if c >= 0 then
            local r = C.Rank(c)
            if r == 1 then
                aces = aces + 1
                total = total + 11
            elseif r >= 10 then
                total = total + 10
            else
                total = total + r
            end
        end
    end
    while total > 21 and aces > 0 do
        total = total - 10
        aces = aces - 1
    end
    return total, aces > 0
end

function C.IsBlackjack(cards)
    return #cards == 2 and (C.HandValue(cards)) == 21
end

function ENT:SetupDataTables()
    -- 0 attente, 1 mises, 2 tour des joueurs, 3 croupier, 4 résultat
    self:NetworkVar("Int", 0, "Phase")
    self:NetworkVar("Float", 0, "EndTime")
end

