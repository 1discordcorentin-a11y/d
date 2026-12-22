-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/client_bundle_01.lua
return [================[-- coral_shield/lua/entities/ent_coral_shield/cl_init.lua
-- Rendu client : mesh procédural triangulaire (icosphère 80 panneaux).
-- Effets : pulse de respiration, arêtes lumineuses dynamiques, cône
-- d'énergie vertical wireframe, instabilité LOCALE par panneau (stress),
-- animation de déploiement en onde verticale, flashs d'impact, HUD AC6.

if not CORAL_HEXA_CORE then include("pp/equipment/modules/shield_generator/hexa_core_model.lua") end
if not CORAL_MATH then include("pp/equipment/modules/shield_generator/render_math.lua") end

-- Fonctions mathematiques pures, deplacees dans coral_shield/render_math.lua.
-- Aliasees en local : un alias local est un upvalue, exactement comme la
-- definition qu'il remplace, donc le compte d'upvalues de DrawTranslucent et
-- le cout d'appel restent ceux d'avant l'extraction.
local PseudoRand      = CORAL_MATH.PseudoRand
local RepairFlicker   = CORAL_MATH.RepairFlicker
local TriPerimeterPos = CORAL_MATH.TriPerimeterPos
local LerpColor       = CORAL_MATH.LerpColor

-- Constantes de rendu regroupees par domaine. Le regroupement n'est pas
-- cosmetique : ENT:DrawTranslucent les referencait une a une et plafonnait
-- a 60 upvalues sur 60, la limite de Lua 5.1, ce qui interdisait d'y ajouter
-- la moindre variable de fichier. Une table compte pour un seul upvalue.
local DEATH, THR, STRESS, DEPLOY, FLASH = {}, {}, {}, {}, {}
local EDGE, PARTICLE, IMPACT_MARK, RECHARGE, BREATH = {}, {}, {}, {}, {}

-- ============================================================
-- CONSTANTES VISUELLES
-- ============================================================
-- Subdivision de l'icosphere : 20 * 4^n faces. 1 donne 80 panneaux, 2 en donne
-- 320. Le rendu boucle sur ces panneaux, et la valeur 2 a ete MESUREE : 4,72 ms
-- par image contre 1,94, soit x2,4, plus un defaut visuel -- les facettes
-- deviennent inegales, l'icosaedre n'etant pas regulier une fois subdivise.
-- Voir la section "decisions prises" du document de passation.
local SUBDIVISIONS     = 1
FLASH.DURATION   = 0.15
FLASH.COLOR      = Color(255, 240, 205)   -- flash blanc-chaud
local NEIGHBOR_COUNT   = 3
local NEIGHBOR_FALLOFF = 0.45

-- Seuils HP pour les transitions de couleur
local THR_DESAT  = 0.5
THR.PALE   = 0.3
THR.CRIT   = 0.05  -- en dessous : fallback stress global (panique terminale)

-- Palette : orange ambré pour les panneaux (projection énergétique chaude),
-- arêtes en orange clair lumineux pour garder du contraste.
local COL_HEALTHY    = Color(255, 145, 50)
local COL_DESAT      = Color(235, 160, 90)
local COL_PALE       = Color(255, 195, 140)

-- Couleur dédiée aux arêtes (PASS #2). Orange clair lumineux.
EDGE.COL_R, EDGE.COL_G, EDGE.COL_B = 255, 190, 110

-- Couleur "zone qui chauffe" : un panneau attaqué vire progressivement au rouge
-- selon son stress (0 = orange normal, 1 = rouge vif). Refroidit quand le stress retombe.
FLASH.COL_ATTACKED = Color(255, 50, 28)

-- Couleur du beam de recharge medigun-style (PASS dédiée)
RECHARGE.COLOR = Color(255, 165, 70, 220)

-- Alpha encore baissé pour un rendu très discret
local ALPHA_HEALTHY    = 30
local ALPHA_DESAT      = 20
local ALPHA_PALE       = 15

-- Mosaique de petits triangles dans chaque grand panneau (lignes PASS #2b + grain).
-- DIV = subdivisions par cote du grand triangle -> DIV*DIV petits triangles.
local MOSAIC = {
    DIV    = 1,     -- 1=lucarne (1 seul triangle) / 2=4 / 4=16 / 6=36 (PLUS GRAND = plus fin)
    MARGIN = 0.88,  -- retrait vers le centre (1 = jusqu'aux aretes ; PLUS GRAND = plus pres du bord)
    SHRINK = 0.80,  -- shrink interne de chaque petit triangle (mini-gap entre tuiles)
    LINE_W      = 1.0,  -- epaisseur des contours des petits triangles (unites ; 0.5 = fin, 2.5 = epais)
    LINE_BRIGHT = 55,   -- eclaircissement couleur des contours (+RGB vers l'or vif ; 0 = couleur panneau)
    LINE_ALPHA  = 70,   -- bonus d'opacite des contours (ajoute a l'alpha du panneau ; avant = 30)
}
local MOSAIC_SUBS = MOSAIC.DIV * MOSAIC.DIV  -- petits triangles par panneau

-- ============================================================
-- STRESS LOCAL PAR PANNEAU
-- ============================================================
-- Chaque panneau a un compteur 0..1 qui monte aux impacts et redescend
-- avec le temps. Le blink et le glitch sont déclenchés LOCALEMENT à partir
-- de ces seuils, plus en fonction du HP global.
local STRESS_CENTRAL_HIT  = 0.55   -- gain de stress d'un panneau touché direct
local STRESS_NEIGHBOR_HIT = 0.22   -- gain pour les panneaux voisins
STRESS.DECAY_PER_S  = 0.18   -- décroissance par seconde (revient à 0 en ~3-6s)
local STRESS_MAX          = 1.0

-- CHAUFFE VISUELLE (rouge) : inertie propre, découplée de la déformation.
-- Le "heat" suit le stress mais avec une montée ET un refroidissement lents,
-- pour que la zone bombardée mette du temps à rougir et reste rouge longtemps.
STRESS.HEAT_RISE_PER_S  = 0.25   -- vitesse de montée vers le rouge sous le feu
STRESS.HEAT_DECAY_PER_S = 0.09   -- refroidissement (plus petit = reste rouge plus longtemps)
-- Profondeur max du creux (enfoncement vers l'intérieur) d'un panneau saturé de
-- stress. À 0 = DÉSACTIVÉ : les panneaux ne plient plus à l'impact (dôme lisse).
-- La chaleur/rouge, le flash et les marques d'impact restent pilotés par le stress.
-- (Remettre ~18 pour réactiver l'effet membrane.)
IMPACT_MARK.DENT_MAX_DEPTH      = 0

-- Bruit "cathodique" : léger grésillement de luminosité, désynchronisé d'un panneau
-- à l'autre (chacun sa graine via p.fadeOffset) → effet d'hologramme vivant qui
-- frémit. Subtil par défaut ; NOISE_AMP = 0 désactive complètement l'effet.
local CRT = {
    NOISE_AMP  = 0.12,   -- amplitude du grésillement (0..1 ; fraction d'alpha en moins)
    NOISE_FREQ = 14,     -- vitesse de changement du grain (Hz)
}

-- Fallback global : si HP < THR.CRIT, on monte le stress de tous les panneaux
-- progressivement pour signaler la mort imminente du shield.
STRESS.GLOBAL_FALLBACK_MAX = 0.85

-- ============================================================
-- AVARIE EN CRITIQUE : panneaux qui decrochent puis sont repares
-- ============================================================
-- Sous BREACH.THR (ratio batterie), des panneaux decrochent : opacite vers 0
-- (un trou dans le dome) un court instant, puis reparation (reapparition
-- progressive + flash blanc). Plus la batterie est basse, plus il y a de trous
-- simultanes et plus ils tardent a se refermer.
local BREACH = {
    THR          = 0.30,
    OPEN_DUR     = 0.8,
    REPAIR_DUR   = 2.5,
    INTERVAL_MAX = 0.55,
    INTERVAL_MIN = 0.12,
    MAX_OPEN     = 5,
    STRESS_BIAS  = 0.70,
    UNSTABLE_HZ   = 22,   -- frequence du vacillement pendant l'instabilite
    UNSTABLE_MIN  = 0.18, -- opacite mini pendant l'instabilite (jamais 0)
    UNSTABLE_DROP = 0.30, -- proba d'une breve quasi-coupure

    -- Reparation forcee par accumulation d'impacts directs : un panneau
    -- "extremement endommage" part en sequence complete (alerte + instabilite
    -- + reparation laser), comme une breche basse batterie.
    HITS_FOR_REPAIR = 4,   -- impacts directs rapproches avant reparation forcee
    HITS_DECAY      = 0.6, -- impacts "oublies" par seconde (sans tir recent)
    REPAIR_EXTEND   = 1.6, -- chaque impact direct prolonge la reparation (s)
    FX_FADE_IN      = 0.5, -- montee des effets de reparation (s)
    FX_FADE_OUT     = 0.9, -- fondu de sortie des effets, avant la fin (s)
}

-- ============================================================
-- PULSE DE RESPIRATION
-- ============================================================
-- BREATH.ALPHA_AMP = 0 : la pulsation n'affecte plus l'alpha des panneaux
-- (elle causait des pics blancs flashants à cause de l'addition des faces
-- avant/arrière en rendu additif). Le `pulse` reste utilisé pour la largeur
-- du beam vertical uniquement.
BREATH.PERIOD     = 2.5
BREATH.ALPHA_AMP  = 0

-- ============================================================
-- ANIMATION DE MORT (état DYING)
-- ============================================================
-- Durée pendant laquelle on joue l'animation de désintégration.
-- Doit être <= au timer côté serveur (0.85s) qui supprime l'entité.
DEATH.ANIM_DURATION  = 0.8
-- Vitesse d'éjection radiale des panneaux (unités/seconde, randomisée par panneau)
DEATH.EJECT_SPEED_MIN = 50
DEATH.EJECT_SPEED_MAX = 150
-- Bruit ajouté à la direction radiale pour que les panneaux partent pas tous
-- exactement dans l'axe (sinon ça fait trop "régulier")
DEATH.DIR_NOISE       = 0.3
-- Nombre de particules de l'explosion centrale au moment de la mort
DEATH.PARTICLE_COUNT  = 40

-- ============================================================
-- ARÊTES DES PANNEAUX
-- ============================================================
EDGE.BRIGHTNESS      = 1.0  -- pas d'amplification
EDGE.ALPHA_BONUS     = 8    -- très discret (était 15) : laisse ressortir le plasma/promeneurs
EDGE.STRESS_BOOST    = 0.5  -- brightness *= 1 + stress * boost
EDGE.STRESS_ALPHA    = 60   -- alpha bonus supplémentaire selon stress
-- Épaisseur des arêtes : très fine au repos (0.8u). L'énergie circulant le long
-- des arêtes (rayons de support) viendra les "révéler" quand le shield est touché.
EDGE.BEAM_WIDTH      = 0.8

-- ============================================================
-- FAISCEAU D'ÉNERGIE VERTICAL (anciennement cône, refonte en faisceau fin)
-- ============================================================
local BEAM_WIDTH       = 4       -- largeur fixe du faisceau (fin, style laser)

-- ============================================================
-- PARTICULES (montée + dispersion au sommet)
-- ============================================================
PARTICLE.BEAM_RATE   = 10   -- particules par seconde qui montent dans le faisceau
PARTICLE.BEAM_LIFE   = 1.2  -- secondes
PARTICLE.BEAM_VEL_Z  = 180  -- vitesse verticale initiale (ajustée pour matcher SHIELD_RADIUS / LIFE)
PARTICLE.BEAM_VEL_XY = 3    -- dispersion latérale pendant la montée (très faible : c'est un faisceau)

-- Particules de dispersion qui jaillissent au sommet
PARTICLE.TOP_RATE    = 7    -- particules par seconde
PARTICLE.TOP_LIFE    = 1.5  -- secondes (plus longues, dispersion ample)
PARTICLE.TOP_SPEED   = 110  -- vitesse latérale initiale (sortent à plat depuis le sommet)
PARTICLE.TOP_HEIGHT_FRAC = 0.92  -- hauteur d'émission (proche du sommet du shield)

-- ============================================================
-- ANIMATION DE DÉPLOIEMENT
-- ============================================================
-- Animation en deux phases pour un effet plus narratif :
--   Phase 1 (0 → DEPLOY.PHASE_CONE_END) : la colonne monte de la grenade au sommet
--   Phase 2 (DEPLOY.PHASE_CONE_END → 1)  : les panneaux apparaissent du HAUT vers le BAS
-- Cela donne l'impression que le générateur projette d'abord son faisceau,
-- puis que la coque se déverse depuis le sommet.
local DEPLOY_DURATION        = 3.0
DEPLOY.PHASE_CONE_END  = 0.4  -- fraction de DEPLOY_DURATION où la colonne arrive au sommet

-- Vague LiDAR au deploiement : pendant que le dome se construit, chaque panneau
-- recoit les 3 effets LiDAR au moment ou il apparait (le front qui descend).
local DEPLOY_WAVE = {
    INTENSITY  = 1.0,   -- intensite des effets au passage du front
    MAX_PANELS = 14,    -- nb max de panneaux traites pendant le deploiement (pic transitoire)
}
local DEPLOY_PANEL_FADE_FRAC = 0.25 -- durée du fade-in d'un panneau (en fraction de la phase panneaux)
DEPLOY.FLASH_INTENSITY = 0.8  -- flash blanc à l'apparition d'un panneau

-- ============================================================
-- MARQUES D'IMPACT PERSISTANTES
-- ============================================================
-- Quand un projectile tape la coque, on stocke un "impact" qui reste visible
-- sur le shield pendant un court instant. Effet "pare-balles" : on voit où
-- ça a tapé, ça grandit légèrement et fade.
IMPACT_MARK.LIFETIME    = 2.0   -- secondes
IMPACT_MARK.SIZE_START  = 8
IMPACT_MARK.SIZE_END    = 25
IMPACT_MARK.ALPHA_START = 110   -- réduit (le jaune vif en spam fatiguait les yeux)
local IMPACT_MAX_COUNT   = 20    -- limite pour ne pas saturer
IMPACT_MARK.COLOR       = Color(255, 200, 140)  -- orange clair (cohérent palette chaude)

-- ============================================================
-- LOGO D'AVERTISSEMENT GRÉSILLANT (sur le panneau touché)
-- ============================================================
-- Regroupé en table pour limiter le nombre d'upvalues dans ENT:Draw (max 60 en Lua 5.1).
local WARNING = {
    DURATION    = 1.2,    -- durée d'affichage (secondes)
    MAX         = 6,      -- nombre max de warnings simultanés
    BATTERY_THR = 0.3,    -- en dessous de 30% batterie : warnings de détresse aléatoires
    DANGER_THR  = 0.12,   -- en dessous : le texte intérieur passe de CAUTION à DANGER
}

-- ============================================================
-- HOLOGRAMME : instabilité de la projection énergétique
-- ============================================================
-- Multiplicateur d'alpha global (jamais > base → pas de saturation blanche).
-- Combine flicker rapide irrégulier + dropouts occasionnels + respiration lente.
local HOLO = {
    FLICKER_MIN    = 0.88,  -- alpha au pire à 88% (flicker léger)
    FLICKER_SPEED  = 20,    -- échantillons/seconde du flicker
    DROPOUT_THR    = 0.92,  -- au-delà → dropout (≈8% du temps)
    DROPOUT_MUL    = 0.55,  -- alpha pendant un dropout
    DROPOUT_SPEED  = 3,     -- échantillons/seconde des dropouts
    BREATHE_PERIOD = 3.5,   -- période de la respiration (secondes)
    BREATHE_AMP    = 0.06,  -- amplitude respiration (±6%)
}

-- ============================================================
-- PLASMA DE SUPPORT (style lampe à plasma : la grenade = électrode centrale)
-- ============================================================
-- Des filaments d'énergie partent de la grenade (centre), rejoignent la surface
-- et RAMPENT le long des arêtes des triangles (pathfinding par marche aléatoire).
-- Ils ont une vie courte puis sont régénérés ailleurs → ils dansent en permanence.
--   • En continu : quelques filaments discrets (ambiance)
--   • À l'impact : filaments plus visibles jaillissant de la zone touchée
local PLASMA = {
    AMBIENT_COUNT = 7,     -- filaments permanents maintenus en continu (était 3)
    AMBIENT_LIFE  = 0.9,   -- durée de vie d'un filament ambiant (s)
    AMBIENT_ALPHA = 45,    -- alpha discret (à peine visible, n'envahit pas)
    IMPACT_COUNT  = 3,     -- filaments générés à chaque impact
    IMPACT_LIFE   = 0.6,   -- durée de vie d'un filament d'impact (s)
    IMPACT_ALPHA  = 150,   -- plus visible (réaction marquée)
    LENGTH        = 8,     -- longueur du parcours (nombre de sommets) — long
    COLOR         = Color(255, 165, 70),  -- encore utilise par le faisceau d'impact + particules
    -- Refonte "eclair de lampe a plasma" :
    ZIGZAG_SEGS   = 6,     -- segments du tronc grenade -> coque
    ZIGZAG_AMP    = 8,     -- amplitude du zigzag (unites ; cloche, nulle aux bouts)
    ZIGZAG_HZ     = 14,    -- re-tirage des deviations par seconde (fretillement)
    WIDTH0        = 1.9,   -- epaisseur du tronc cote grenade
    WIDTH1        = 1.0,   -- epaisseur du tronc au contact de la coque
    RAMP_W        = 0.8,   -- epaisseur de la rampe sur les aretes
    TIP_SIZE      = 2.6,   -- embout lumineux au contact (0 = coupe)
    FORK_AT_MIN   = 0.4,   -- depart de la fourche : fraction min du tronc
    FORK_AT_MAX   = 0.7,   -- ... fraction max
    FORK_LEN      = 0.30,  -- longueur de la fourche (fraction du tronc)
    FORK_ALPHA    = 0.5,   -- alpha relatif de la fourche
    FADE          = 0.2,   -- portion de la vie en fondu d'entrée/sortie
    -- Particules émises dans le faisceau à l'impact (effet projecteur)
    PARTICLE_COUNT = 8,
    -- "Promeneurs" : têtes lumineuses qui glissent le long des arêtes ; chaque
    -- arête traversée s'illumine puis s'éteint derrière elles (piste de circuit).
    RUNNER_MAX       = 12,    -- plafond de promeneurs (ils NAISSENT des filaments mourants)
    RUNNER_FADE      = 1.2,   -- aretes de fondu entree/sortie d'un promeneur
    RUNNER_SPEED_MIN = 3,     -- vitesse min (arêtes par seconde)
    RUNNER_SPEED_MAX = 6,     -- vitesse max
    RUNNER_PATH_LEN  = 20,    -- longueur du chemin pré-calculé
    RUNNER_ALPHA     = 65,    -- alpha de base (la tête est plus vive)
    RUNNER_WIDTH     = 1.0,
    EDGE_GLOW_FADE   = 0.5,   -- durée d'extinction d'une arête après passage (s)
    EDGE_GLOW_ALPHA  = 140,   -- intensité d'illumination de l'arête au passage (était 110)
    EDGE_GLOW_WIDTH  = 2.0,   -- épaisseur de l'arête illuminée (était 1.5)
    RUNNER_COLOR     = Color(255, 248, 235),  -- blanc chaud : contraste avec l'orange du dôme
    -- Faisceau projeté de la grenade vers le point d'impact réel d'une balle
    IMPACT_BEAM_DURATION = 0.4,   -- durée du faisceau après impact (s)
    IMPACT_BEAM_WIDTH    = 2.5,   -- épaisseur du faisceau
}

-- ============================================================
-- EFFETS DE STABILISATION : tournent en continu sur les triangles "chauds"
-- (rouges/endommagés), pilotés par l'état du panneau, pas par l'impact.
-- ============================================================
local IMPACT_FX = {
    HEAT_THRESHOLD = 0.18,                    -- chauffe min pour déclencher les effets
    MAX_PANELS     = 6,                       -- nb max de panneaux traités en parallèle (perf)

    -- (1) Contention : 3 faisceaux grenade → périmètre qui tournent lentement
    CONTAIN_SPEED     = 0.07,                 -- tours par seconde (lent)
    CONTAIN_WIDTH     = 2.2,
    CONTAIN_TRAIL     = 0.10,                 -- traînée courte (fraction du périmètre)
    CONTAIN_TRAIL_SEG = 4,
    CONTAIN_ALPHA     = 220,
    CONTAIN_COLOR     = Color(255, 245, 230), -- blanc chaud

    -- (2) Essaim : ~15 faisceaux grenade → points aléatoires de la surface
    SWARM_RAYS    = 15,
    SWARM_SPEED   = 1.1,                      -- vitesse de la derive continue (monte = plus nerveux)
    SWARM_WIDTH   = 1.1,
    SWARM_TIP_SIZE = 2.8,  -- embout lumineux au bout de chaque tige (laser qui touche)
    SWARM_ALPHA   = 150,
    SWARM_COLOR   = Color(255, 210, 150),     -- orange clair

    -- (3) Scan LiDAR : balayage périodique (refroidissement), 1 passe / 2 s
    SCAN_INTERVAL   = 2.0,                    -- une passe toutes les 2 s tant que rouge
    SCAN_LIFE       = 1.2,                    -- durée d'une passe
    SCAN_RAYS       = 13,
    SCAN_WIDTH      = 1.0,
    SCAN_LINE_WIDTH = 2.2,
    SCAN_ALPHA      = 200,
    SCAN_COLOR      = Color(255, 235, 160),   -- jaune-orangé clair
}

-- ============================================================
-- BANDEROLE "DANGER" : anneau de texte qui tourne autour de l'équateur du dôme
-- quand le bouclier est critique (HP très bas OU plusieurs panneaux chauds).
-- Inspiré des bandes d'avertissement holographiques sci-fi militaires.
-- ============================================================
local BANNER = { HP_RAMP_START=0.30, HP_RAMP_FULL=0.10, INSIDE_ALPHA=0.12 }

-- ============================================================
-- DYNAMIC LIGHT
-- ============================================================
-- Lueur ambiante douce autour de la grenade. Ne pulse pas (contrairement à
-- l'ancienne pulsation d'alpha des panneaux qui causait le flash blanc).
local LIGHT_BRIGHTNESS = 3.0
local LIGHT_RADIUS_MUL = 2.6

-- La signalétique et ses matériaux sont fournis par PP.UI.

-- 1. SHIELD_MAT : material plat (debugwhite) — utilisé pour les ARÊTES et le BEAM
-- V4 uses one deliberately two-sided additive skin. The same safe material is
-- therefore visible from inside and outside; no dark "back" texture can be
-- exposed by the triangle winding.
local SHIELD_MAT = CreateMaterial("CoralShield_FillMat_V4", "UnlitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite",
    ["$additive"]    = "1",
    ["$vertexalpha"] = "1",
    ["$vertexcolor"] = "1",
    ["$nocull"]      = "1",
})

-- Material pour le faisceau d'énergie vertical (render.DrawBeam).
local BEAM_MAT = Material("trails/laser")

-- PseudoRand, RepairFlicker et TriPerimeterPos vivent desormais dans
-- coral_shield/render_math.lua, aliasees en haut de ce fichier.

-- ============================================================
-- BEAM DE RECHARGE (style medigun TF2)
-- ============================================================
-- Points d'accroche du faisceau qui relie le generateur aux joueurs allies
-- en cours de recharge. Le trace lui-meme est dans DrawMedigunBeam, plus bas.
-- Offset vertical par rapport au pied du joueur pour viser le torse
RECHARGE.TGT_Z    = 40
RECHARGE.SRC_Z    = 40   -- hauteur de depart (au-dessus du generateur, pour ne pas plonger sous le sol)

-- Material pour les marques d'impact (sprites additifs sur la coque).
-- light_glow02_add est un glow circulaire standard GMod, jaune-blanc additif.
local IMPACT_MAT = Material("sprites/light_glow02_add")


-- ============================================================
-- FAISCEAU MEDIGUN (texture VTF du Medigun TF2, faisceau qui pend)
-- ============================================================
-- Faisceau continu grenade -> joueur avec la texture "curl" du Medigun (des
-- anneaux d'energie qui defilent le long du trajet), un AFFAISSEMENT vers le bas
-- (le "pli" caracteristique du Medigun) et une legere ondulation. L'extremite
-- suit le joueur (recalculee chaque frame dans PASS #6).
local BEAM_MEDIGUN = Material("sprites/physbeam")
local MEDIBEAM_SEGMENTS = 18    -- segments du faisceau (PLUS = courbe plus lisse)
local MEDIBEAM_WIDTH    = 14    -- epaisseur max du halo
local MEDIBEAM_END_W    = 0.45  -- largeur relative aux extremites (taper ; 1 = pas de taper)
local MEDIBEAM_SAG      = 0.05  -- affaissement (fraction longueur ; petit -> reste au-dessus du sol)
local MEDIBEAM_WOBBLE   = 3.5   -- petite ondulation laterale (unites)
local MEDIBEAM_FREQ     = 2     -- ondulations sur le trajet
local MEDIBEAM_CORE_W   = 0.32  -- largeur du coeur brillant (fraction du halo)
local MEDIBEAM_PULSE_GAP   = 50   -- espacement des pulses d'energie (unites)
local MEDIBEAM_PULSE_SPEED = 0.55 -- vitesse des pulses le long du faisceau (longueurs/s)
local MEDIBEAM_PULSE_SIZE  = 16   -- taille des pulses (glow)
local MEDIBEAM_PULSE_COL   = Color(255, 220, 150)  -- couleur des pulses (chaud brillant)

local function DrawMedigunBeam(startPos, endPos, color, time)
    -- Faisceau LISSE qui transfere de l'energie (generateur -> joueur) : halo doux
    -- + coeur brillant le long d'un arc tres leger (reste au-dessus du sol), avec
    -- des pulses qui filent du generateur vers le joueur (effet de transfert).
    local dir = endPos - startPos
    local length = dir:Length()
    if length < 1 then return end
    local dirNorm = dir / length
    local perpA = dirNorm:Cross(Vector(0, 0, 1))
    if perpA:Length() < 0.5 then perpA = dirNorm:Cross(Vector(1, 0, 0)) end
    perpA = perpA:GetNormalized()
    local sag = length * MEDIBEAM_SAG
    local seg = MEDIBEAM_SEGMENTS
    local pos, taper = {}, {}
    for i = 0, seg do
        local t = i / seg
        local tp = math.sin(t * math.pi)
        local p = startPos + dir * t
        p = p - Vector(0, 0, sag * (4 * t * (1 - t)))   -- arc tres leger
        p = p + perpA * (math.sin(t * math.pi * MEDIBEAM_FREQ + time * 4) * MEDIBEAM_WOBBLE * tp)
        pos[i] = p
        taper[i] = tp
    end
    -- Halo doux (large), teinte du beam
    render.SetMaterial(BEAM_MEDIGUN)
    render.StartBeam(seg + 1)
    for i = 0, seg do
        local w = MEDIBEAM_WIDTH * (MEDIBEAM_END_W + (1 - MEDIBEAM_END_W) * taper[i])
        render.AddBeam(pos[i], w, i / seg, color)
    end
    render.EndBeam()
    -- Coeur brillant (fin, chaud) le long du meme trajet
    local core = Color(255, 240, 210, color.a)
    render.StartBeam(seg + 1)
    for i = 0, seg do
        local w = MEDIBEAM_WIDTH * MEDIBEAM_CORE_W * (MEDIBEAM_END_W + (1 - MEDIBEAM_END_W) * taper[i])
        render.AddBeam(pos[i], w, i / seg, core)
    end
    render.EndBeam()
    -- Pulses d'energie qui filent du generateur vers le joueur (transfert)
    render.SetMaterial(IMPACT_MAT)
    local nP = math.max(2, math.floor(length / MEDIBEAM_PULSE_GAP))
    for k = 0, nP - 1 do
        local tp = ((k / nP) + time * MEDIBEAM_PULSE_SPEED) % 1
        local fi = tp * seg
        local i0 = math.floor(fi)
        local fr = fi - i0
        local i1 = i0 + 1; if i1 > seg then i1 = seg end
        local pp = pos[i0] * (1 - fr) + pos[i1] * fr
        local sz = MEDIBEAM_PULSE_SIZE * (0.75 + 0.25 * math.sin(time * 9 + k * 1.7))
        render.DrawSprite(pp, sz, sz, MEDIBEAM_PULSE_COL)
    end
end

-- ============================================================
-- MATÉRIAU DE RÉFRACTION (distorsion de l'arrière-plan, type champ de force)
-- ============================================================
-- Shader Source "Refract" : déforme ce qui est rendu derrière la coque selon une
-- normal map. On anime l'ondulation en faisant défiler les UV (robuste, ne dépend
-- pas du support de $bumptransform). EXPÉRIMENTAL : si la normal map est absente
-- ou le rendu décevant, mettre REFRACT.AMOUNT = 0 désactive tout proprement.
local REFRACT = {
    -- Disabled by default. On some Source render paths the screen-copy used by
    -- Refract resolves as black and covers the outward-facing side of the dome.
    -- The additive shield surface already provides the intended two-sided look.
    AMOUNT     = 0.002,  -- intensite par defaut (0 = desactive)
    SCROLL_X   = 0.04,   -- vitesse de défilement UV horizontal (ondulation)
    SCROLL_Y   = 0.025,  -- vitesse de défilement UV vertical
    UV_SCALE   = 2.0,    -- répétitions de la normal map sur le dôme
}
-- ConVar client : permet de regler l'intensite en direct, ou de couper l'effet
-- si le rendu pose probleme sur une configuration graphique donnee.
local CV_REFRACT = CreateClientConVar("hexashield_refraction", "0.002", true, false,
    "Shield surface refraction strength. 0 disables it.", 0, 0.3)

local refractMat = CreateMaterial("CoralShield_Refract_V4", "Refract", {
    ["$refractamount"] = tostring(REFRACT.AMOUNT),
    ["$normalmap"]     = "models/spawn_effect_normal",
    ["$bluramount"]    = "0",
    ["$vertexcolor"]   = "1",
    ["$vertexalpha"]   = "1",
    ["$model"]         = "1",
    ["$nocull"]        = "1",
})

-- ============================================================
-- GÉNÉRATION DE L'ICOSPHÈRE (cache partagée entre instances)
-- ============================================================
local function GenerateIcosphere(subdivisions, radius)
    local t = (1 + math.sqrt(5)) / 2
    local verts = {
        Vector(-1,  t,  0), Vector( 1,  t,  0), Vector(-1, -t,  0), Vector( 1, -t,  0),
        Vector( 0, -1,  t), Vector( 0,  1,  t), Vector( 0, -1, -t), Vector( 0,  1, -t),
        Vector( t,  0, -1), Vector( t,  0,  1), Vector(-t,  0, -1), Vector(-t,  0,  1),
    }
    local faces = {
        {1,12,6}, {1,6,2}, {1,2,8}, {1,8,11}, {1,11,12},
        {2,6,10}, {6,12,5}, {12,11,3}, {11,8,7}, {8,2,9},
        {4,10,5}, {4,5,3}, {4,3,7}, {4,7,9}, {4,9,10},
        {5,10,6}, {3,5,12}, {7,3,11}, {9,7,8}, {10,9,2},
    }

    local function midpoint(a, b)
        return ((verts[a] + verts[b]) / 2):GetNormalized()
    end

    for _ = 1, subdivisions do
        local newFaces = {}
        for _, f in ipairs(faces) do
            local a, b, c = f[1], f[2], f[3]
            table.insert(verts, midpoint(a, b)); local i1 = #verts
            table.insert(verts, midpoint(b, c)); local i2 = #verts
            table.insert(verts, midpoint(c, a)); local i3 = #verts
            table.insert(newFaces, {a, i1, i3})
            table.insert(newFaces, {i1, b, i2})
            table.insert(newFaces, {i3, i2, c})
            table.insert(newFaces, {i1, i2, i3})
        end
        faces = newFaces
    end

    local panels = {}

    -- Helpers pour les UVs sphériques (lat/long)
    local function CalcSphericalUV(v, r)
        local n = v / r
        local u = math.atan2(n.z, n.x) / (2 * math.pi) + 0.5
        local vv = math.acos(math.Clamp(n.y, -1, 1)) / math.pi
        return u, vv
    end
    -- Correction de couture longitudinale : si deux vertex d'un même triangle
    -- ont des u qui diffèrent de plus de 0.5, on rapproche l'un en lui ajoutant 1
    -- pour éviter que la texture s'étire à travers la sphère.
    local function FixSeam(uA, uB)
        if math.abs(uA - uB) > 0.5 then
            if uA < uB then return uA + 1, uB end
            return uA, uB + 1
        end
        return uA, uB
    end

    for _, f in ipairs(faces) do
        local v1 = verts[f[1]]:GetNormalized() * radius
        local v2 = verts[f[2]]:GetNormalized() * radius
        local v3 = verts[f[3]]:GetNormalized() * radius
        local center = (v1 + v2 + v3) / 3
        -- Position normalisée verticale pour l'animation de déploiement (0=bas, 1=haut)
        local heightNorm = (center.z + radius) / (2 * radius)

        -- UVs sphériques + correction de couture
        local u1, vv1 = CalcSphericalUV(v1, radius)
        local u2, vv2 = CalcSphericalUV(v2, radius)
        local u3, vv3 = CalcSphericalUV(v3, radius)
        u1, u2 = FixSeam(u1, u2)
        u2, u3 = FixSeam(u2, u3)
        u1, u3 = FixSeam(u1, u3)

        -- Triangle "shrink" vers le centre (MOSAIC.MARGIN) : laisse une marge
        -- avec les aretes dorees. Subdivise en MOSAIC.DIV parts par cote ->
        -- MOSAIC.DIV*MOSAIC.DIV petits triangles (grille reguliere), chacun
        -- re-shrinke vers son centre (mini-gap = mosaique tech, lignes fines).
        local v1s = center + (v1 - center) * MOSAIC.MARGIN
        local v2s = center + (v2 - center) * MOSAIC.MARGIN
        local v3s = center + (v3 - center) * MOSAIC.MARGIN

        local N = MOSAIC.DIV
        local eB = (v2s - v1s) * (1 / N)  -- pas le long de v1s->v2s
        local eC = (v3s - v1s) * (1 / N)  -- pas le long de v1s->v3s
        local rawSubs = {}
        for i = 0, N - 1 do
            for j = 0, N - 1 - i do
                local p00 = v1s + eB * i       + eC * j
                local p10 = v1s + eB * (i + 1) + eC * j
                local p01 = v1s + eB * i       + eC * (j + 1)
                rawSubs[#rawSubs + 1] = { p00, p10, p01 }       -- triangle haut
                if i + j <= N - 2 then
                    local p11 = v1s + eB * (i + 1) + eC * (j + 1)
                    rawSubs[#rawSubs + 1] = { p10, p11, p01 }   -- triangle bas (inverse)
                end
            end
        end

        -- Shrink interne de chaque petit triangle vers son centre (mini-gap).
        local subTris = {}
        for _, tri in ipairs(rawSubs) do
            local subCenter = (tri[1] + tri[2] + tri[3]) / 3
            subTris[#subTris + 1] = {
                subCenter + (tri[1] - subCenter) * MOSAIC.SHRINK,
                subCenter + (tri[2] - subCenter) * MOSAIC.SHRINK,
                subCenter + (tri[3] - subCenter) * MOSAIC.SHRINK,
            }
        end

        table.insert(panels, {
            v1 = v1, v2 = v2, v3 = v3,
            u1 = u1, vv1 = vv1,
            u2 = u2, vv2 = vv2,
            u3 = u3, vv3 = vv3,
            subTris = subTris,  -- liste de 16 petits triangles (mosaique)
            center = center,
            heightNorm = heightNorm,
        })
    end
    return panels
end

-- Geometries partagees, indexees par rayon : TEMPLATES[r] = { panels, verts, adj }.
-- Deux domes de meme rayon reutilisent la meme entree, deux domes de rayons
-- differents ont chacun la leur. C'etaient trois singletons tant que le rayon
-- etait constant ; le premier dome pose aurait alors impose sa geometrie a tous
-- les suivants des que le rayon est devenu variable.
local TEMPLATES = {}

-- ============================================================
-- GRAPHE D'ADJACENCE POUR LE PLASMA (partagé par rayon)
-- ============================================================
-- Le mesh stocke des positions dupliquées (les milieux d'arêtes sont créés une
-- fois par face). Pour le pathfinding "lampe à plasma", on reconstruit le réseau :
-- déduplication des sommets par position, puis table d'adjacence (qui touche qui).

local function BuildPlasmaGraph(panels)
    local verts = {}
    local function findOrAdd(pos)
        for i = 1, #verts do
            if verts[i]:DistToSqr(pos) < 1 then return i end  -- tolérance 1u²
        end
        verts[#verts + 1] = pos
        return #verts
    end

    -- Annoter chaque panel avec les indices uniques de ses 3 sommets
    for _, p in ipairs(panels) do
        p.vi1 = findOrAdd(p.v1)
        p.vi2 = findOrAdd(p.v2)
        p.vi3 = findOrAdd(p.v3)
    end

    -- Adjacence depuis les arêtes des triangles
    local adj = {}
    local function addEdge(a, b)
        adj[a] = adj[a] or {}
        adj[b] = adj[b] or {}
        for _, n in ipairs(adj[a]) do if n == b then return end end
        adj[a][#adj[a] + 1] = b
        adj[b][#adj[b] + 1] = a
    end
    for _, p in ipairs(panels) do
        addEdge(p.vi1, p.vi2)
        addEdge(p.vi2, p.vi3)
        addEdge(p.vi3, p.vi1)
    end

    -- Retourne au lieu d'affecter : ces tables appartiennent a l'entree de cache
    -- de leur rayon, plus au fichier.
    return verts, adj
end

-- Entree de cache d'un rayon. Construite une seule fois par rayon distinct, puis
-- referencee par chaque instance dans Initialize (self.plasmaVerts / plasmaAdj).
local function GetPanelTemplate(radius)
    local t = TEMPLATES[radius]
    if not t then
        local panels     = GenerateIcosphere(SUBDIVISIONS, radius)
        local verts, adj = BuildPlasmaGraph(panels)
        t = { panels = panels, verts = verts, adj]================]

