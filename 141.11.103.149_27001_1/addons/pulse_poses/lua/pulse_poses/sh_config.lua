-- oink.industries
-- lua source: addons/pulse_poses/lua/pulse_poses/sh_config.lua
-- ============================================================
--  PULSE POSES - configuration partagée
--  Les poses sont faites en tournant les os du personnage
--  (marche avec n'importe quel playermodel ValveBiped, aucun contenu à ajouter).
--  Les angles sont des valeurs de départ : règle-les avec la commande
--  "pulse_poses_tuner" en jeu (superadmin), puis colle le code copié ici.
-- ============================================================

PulsePoses = PulsePoses or {}

PulsePoses.Config = {
    WeaponClass   = "weapon_pulse_poses",
    MenuTitle     = "Animations disponibles",
    CloseOnSelect = true,                  -- true = le menu se ferme après le choix d'une pose
    Accent        = Color(190, 50, 70),    -- rouge du bouton Fermer / barre de pose active
    Cooldown      = 0.4,                   -- délai anti-spam entre deux choix (secondes)
    CancelOnMove  = true,                  -- true = bouger (ZQSD / saut) coupe la pose
    ThirdPerson   = true,                  -- true = vue 3e personne pendant la pose
    ThirdPersonDistance = 90,              -- distance de la caméra derrière le joueur
    TunerGroups   = { superadmin = true },  -- qui peut utiliser pulse_poses_tuner
}

-- Angle de pliage des doigts (un seul réglage pour tous les poings).
-- Si les doigts plient dans le mauvais sens, change ici : Angle(0,-50,0) -> Angle(0,50,0) ou Angle(-50,0,0)...
PulsePoses.CurlAngle = Angle(0, -50, 0)

-- Angle de pliage du pouce (os Finger0 / Finger01 / Finger02), utilisé pour les poings complets (doigt d'honneur).
PulsePoses.ThumbAngles = { Angle(0, -25, 0), Angle(0, -50, 0), Angle(0, -50, 0) }

-- Angle pour redresser complètement un doigt (celui du doigt d'honneur) : si le doigt se tord, change le signe
PulsePoses.StraightAngle = Angle(0, 6, 0)

-- ---------- Noms d'os ----------
local P = "ValveBiped.Bip01_"
local RUA, RFA, RH = P .. "R_UpperArm", P .. "R_Forearm", P .. "R_Hand"
local LUA, LFA, LH = P .. "L_UpperArm", P .. "L_Forearm", P .. "L_Hand"

-- Liste des os réglables (bras, mains, doigts) : sert au reset et au tuner
PulsePoses.TunableBones = { RUA, RFA, RH, LUA, LFA, LH }
for _, side in ipairs({ "R", "L" }) do
    for f = 0, 4 do
        for _, suffix in ipairs({ "", "1", "2" }) do
            table.insert(PulsePoses.TunableBones, P .. side .. "_Finger" .. f .. suffix)
        end
    end
end

PulsePoses.AllBones = {}
for _, name in ipairs(PulsePoses.TunableBones) do PulsePoses.AllBones[name] = true end

-- ---------- Helpers pour écrire les poses ----------
local function Merge(...)
    local r = {}
    for _, t in ipairs({ ... }) do
        for k, v in pairs(t) do r[k] = v end
    end
    return r
end

-- Poing fermé (skip = { [1]=true } pour laisser l'index tendu, etc. ; 1=index 2=majeur 3=annulaire 4=auriculaire)
local function Curl(side, skip)
    local t = {}
    for f = 1, 4 do
        if not (skip and skip[f]) then
            for _, suffix in ipairs({ "", "1", "2" }) do
                t[P .. side .. "_Finger" .. f .. suffix] = PulsePoses.CurlAngle
            end
        end
    end
    return t
end

-- Plier plus fort certains doigts (list = { 3, 4 } pour annulaire + auriculaire, ang = angle par articulation)
local function CurlMore(side, list, ang)
    local t = {}
    for _, f in ipairs(list) do
        for _, suffix in ipairs({ "", "1", "2" }) do
            t[P .. side .. "_Finger" .. f .. suffix] = ang
        end
    end
    return t
end

-- Flexion progressive d'un doigt : base / milieu / bout (plus réaliste qu'un angle identique partout)
local function CurlGraded(side, f, a1, a2, a3)
    return {
        [P .. side .. "_Finger" .. f]       = Angle(0, a1, 0),
        [P .. side .. "_Finger" .. f .. "1"] = Angle(0, a2, 0),
        [P .. side .. "_Finger" .. f .. "2"] = Angle(0, a3, 0),
    }
end

-- Doigt bien tendu (f = 1 index, 2 majeur, 3 annulaire, 4 auriculaire)
local function Straight(side, f)
    local t = {}
    for _, suffix in ipairs({ "", "1", "2" }) do
        t[P .. side .. "_Finger" .. f .. suffix] = PulsePoses.StraightAngle
    end
    return t
end

-- Pouce replié (Finger0, Finger01, Finger02)
local function Thumb(side)
    local t = {}
    for i, suffix in ipairs({ "", "1", "2" }) do
        t[P .. side .. "_Finger0" .. suffix] = PulsePoses.ThumbAngles[i]
    end
    return t
end

-- ---------- Les poses ----------
-- Chaque pose : name = nom affiché, bones = { ["os"] = Angle(pitch, yaw, roll) }
PulsePoses.List = {
    {
        name = "Lever les mains",
        bones = {
            [RUA] = Angle(130, 0, 90),
            [RFA] = Angle(0, -60, 0),
            [RH]  = Angle(0, 0, 0),
            [LUA] = Angle(-130, 0, -90),
            [LFA] = Angle(0, -60, 0),
            [LH]  = Angle(0, 0, 0),
        },
    },
    {
        name = "Garde-à-vous",
        bones = {
            [RUA] = Angle(-7, 6, -6),
            [LUA] = Angle(7, 6, 6),
            [RFA] = Angle(0, 0, 0),
            [LFA] = Angle(0, 0, 0),
        },
    },
    {
        name = "Mains dans le dos",
        bones = {
            [RUA] = Angle(-8, 8, -100),
            [RFA] = Angle(0, -62, 0),
            [LUA] = Angle(8, 8, 100),
            [LFA] = Angle(0, -62, 0),
        },
    },
    {
        name = "Lever la main",
        bones = {
            [RUA] = Angle(85, -12, 90),
            [RFA] = Angle(0, -90, 0),
            [RH]  = Angle(0, 0, 0),
        },
    },
    {
        name = "Pointer du doigt",
        bones = Merge(Curl("R", { [1] = true }), {
            [RUA] = Angle(0, -85, 0),
            [RFA] = Angle(0, -5, 0),
            [RH]  = Angle(0, 0, 0),
        }),
    },
    {
        name = "Salut militaire",
        bones = {
            [RUA] = Angle(69, -105, -30),
            [RFA] = Angle(0, -125, 0),
            [RH]  = Angle(0, 0, 0),
        },
    },
    {
        name = "Doigt d'honneur",
        bones = Merge(CurlGraded("R", 1, -75, -80, -45), CurlGraded("R", 3, -85, -75, -45), CurlGraded("R", 4, -90, -75, -45), Thumb("R"), Straight("R", 2), {
            [RUA] = Angle(0, -85, 0),
            [RFA] = Angle(0, -90, 0),
            [RH]  = Angle(0, 0, 90),
        }),
    },
    {
        name = "Tendre la main (donner)",
        bones = {
            [RUA] = Angle(0, -70, 0),
            [RFA] = Angle(0, -20, 0),
            [RH]  = Angle(0, 0, 0),
        },
    },
}

-- ---------- Fonctions utilitaires (serveur + client) ----------
function PulsePoses.ResetBones(ent)
    if not IsValid(ent) then return end
    for name in pairs(PulsePoses.AllBones) do
        local b = ent:LookupBone(name)
        if b then ent:ManipulateBoneAngles(b, Angle(0, 0, 0)) end
    end
end

function PulsePoses.ApplyBones(ent, bones)
    if not IsValid(ent) then return end
    for name, ang in pairs(bones) do
        local b = ent:LookupBone(name)
        if b then ent:ManipulateBoneAngles(b, ang) end
    end
end

