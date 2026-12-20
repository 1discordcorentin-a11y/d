-- oink.industries
-- lua source: addons/pulse_printer/lua/autorun/compact_printer_config.lua
-- ============================================================
--  COMPACT PRINTER - CONFIG
--  A placer dans : garrysmod/addons/<ton_addon>/lua/autorun/compact_printer_config.lua
-- ============================================================
AddCSLuaFile()

CompactPrinter = CompactPrinter or {}

CompactPrinter.Config = {
    -- ================== ARGENT ==================
    Interval        = 25,      -- toutes les X secondes l'imprimante genere de l'argent
    AmountPerTick   = 12,      -- argent genere a chaque intervalle
                              -- => 5$ / 1s = 300$ / minute
                              -- Exemple "par minute" : Interval = 60, AmountPerTick = 300
    MaxStored       = 5000,   -- argent max stocke dans l'imprimante (ensuite elle s'arrete)
    AutoPay         = false,  -- true = l'argent va direct au proprietaire (pas de stockage)

    -- ================== BATTERIE / ENCRE ==================
    MaxBattery      = 100,    -- capacite max (en %)
    StartBattery    = 100,    -- batterie au spawn (0 = il faut d'abord mettre une cartouche)
    DrainPerSecond  = 0.1,    -- % de batterie consomme par seconde (0.1 => ~16 min par cartouche)
    InkRefill       = 100,    -- % rendu par une cartouche (compact_printer_ink)

    -- ================== GESTION ==================
    MaxPrintersPerPlayer = 1,     -- limite par joueur (0 = illimite)
    OnlyOwnerCollect     = false, -- true = seul le proprietaire peut recuperer l'argent
    OnlyOwnerToggle      = true,  -- true = seul le proprietaire peut allumer/eteindre (SHIFT + E)
    Health               = 150,   -- points de vie de l'imprimante
    PrintSound           = true,  -- petit son a chaque impression

    -- ================== ECRAN 3D2D (a ajuster selon le modele) ==================
    -- 1 unite Source = ~1.9 cm : X = avant/arriere, Y = gauche(-)/droite(+), Z = hauteur
    -- ScreenPos = coin HAUT-GAUCHE de l'ecran (vu de face). Il recouvre l'ecran noir du printer.
    ScreenPos    = Vector(10, -13.2, 7),  -- position locale de l'ecran sur le modele
    ScreenAng    = Angle(0, 90, 90),    -- angle local de l'ecran
    ScreenScale  = 0.05,                -- taille d'un pixel
    ScreenW      = 316,                 -- largeur de l'ecran (pixels)
    ScreenH      = 122,                 -- hauteur de l'ecran (pixels)
    DrawDistance = 400,                 -- distance max d'affichage de l'ecran
}

-- Contenu workshop (modeles) telecharge automatiquement par les joueurs
if SERVER then
    resource.AddWorkshop("1472719548")
end

-- ============================================================
--  Fonctions utilitaires (serveur)
-- ============================================================
if SERVER then
    -- Donne de l'argent : compatible DarkRP, sinon hook "CompactPrinter_GiveMoney"
    function CompactPrinter.GiveMoney(ply, amount)
        if not IsValid(ply) or amount <= 0 then return end

        if ply.addMoney then                        -- DarkRP
            ply:addMoney(amount)
        elseif ply.AddMoney then                    -- autres gamemodes
            ply:AddMoney(amount)
        else
            hook.Run("CompactPrinter_GiveMoney", ply, amount)
        end
    end

    function CompactPrinter.Notify(ply, msg)
        if not IsValid(ply) then return end
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 0, 4, msg)
        else
            ply:ChatPrint(msg)
        end
    end
end

