-- oink.industries
-- lua source: addons/pulse_anonyme/lua/autorun/sh_pulse_phone.lua
--[[---------------------------------------------------------
    PULSE - Téléphone (config + fonctions partagées)
-----------------------------------------------------------]]

AddCSLuaFile()

PulsePhone = PulsePhone or {}

PulsePhone.Config = {
    -- Classe du SWEP "Téléphone"
    SWEPClass = "weapon_pulse_phone",

    -- Numéro : 555-[EEEE]-[RRR]
    --   EEEE = chiffres que le joueur peut changer (EditableDigits)
    --   RRR  = chiffres aléatoires, uniques par joueur, NON modifiables (LockedDigits)
    NumberPrefix   = "555",
    EditableDigits = 4,
    LockedDigits   = 3,       -- 3 chiffres = 1000 joueurs max (mets 4 si ton serveur en a plus)

    NumberChangeCooldown = 30, -- secondes entre 2 changements de numéro

    CallRingTime = 45,         -- secondes de sonnerie avant "pas de réponse"

    -- AirDrop : distance max (unités Source, ~75 unités = 1 mètre)
    AirdropDistance = 300,
    AirdropTimeout  = 30,      -- secondes pour accepter

    -- Commande lancée par l'app Services (elle ouvre ton menu d'appel Police)
    ServiceCommand = "/911",

    MaxMessageLength = 300,
    MaxNameLength    = 24,
    MaxContacts      = 100,
    MaxMessagesPerConv = 60,

    -- Donner automatiquement le téléphone à chaque spawn ?
    GiveOnSpawn = false,

    -- Fonds d'écran (modifiables). Format dégradé : colors = { Color, Color, ... }
    -- Format image : { name = "Mon fond", material = "materials/chemin/image.png" }
    Wallpapers = {
        { name = "Océan",    colors = { Color(20, 30, 90),  Color(40, 110, 190), Color(120, 200, 230) } },
        { name = "Crépuscule", colors = { Color(255, 94, 98), Color(255, 153, 102), Color(255, 206, 114) } },
        { name = "Nuit",     colors = { Color(10, 10, 30),  Color(35, 25, 80),   Color(70, 40, 120) } },
        { name = "Forêt",    colors = { Color(10, 50, 40),  Color(25, 110, 80),  Color(110, 190, 120) } },
        { name = "Rose",     colors = { Color(255, 120, 170), Color(190, 90, 230), Color(90, 80, 220) } },
        { name = "Graphite", colors = { Color(28, 28, 32),  Color(60, 62, 70),   Color(25, 25, 28) } },
    },
}

local cfg = PulsePhone.Config

-- Le joueur possède-t-il le téléphone ?
-- Si ton serveur utilise un inventaire (item), remplace le contenu de cette fonction.
function PulsePhone.HasPhone(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:HasWeapon(cfg.SWEPClass)
end

-- Le joueur tient-il le téléphone en main ? (sert à fermer l'interface si on range le tél)
function PulsePhone.IsHolding(ply)
    if not IsValid(ply) then return false end
    local wep = ply:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == cfg.SWEPClass
end

function PulsePhone.FormatNumber(edit, lock)
    return cfg.NumberPrefix .. "-" .. edit .. "-" .. lock
end

