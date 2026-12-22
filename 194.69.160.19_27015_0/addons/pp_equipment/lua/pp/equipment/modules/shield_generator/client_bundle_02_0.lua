-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/client_bundle_02.lua
return [================[ = adj }
        TEMPLATES[radius] = t
    end
    return t
end

-- ============================================================
-- ENT:Initialize : état client par instance
-- ============================================================
-- Coeur de colonne facon AR2 : on rejoue l'effet "AR2Explosion" en boucle cote
-- CLIENT (comme l'outil Emetteur de GMod), au centre du dome. Cle du fix : l'effet
-- lit le RADIUS, pas le Scale : passer par SetScale n'a aucun effet ici.
local CORAL_AR2_INTERVAL = 0.05  -- intervalle entre pulses (s) ; PLUS PETIT = plus dense (et + lourd)
local CORAL_AR2_SCALE    = 1.5   -- "scale" facon Emetteur ; le radius reel = scale * 4
local CORAL_AR2_Z        = 4     -- hauteur d'emission au-dessus de la base du dome
local CORAL_AR2_Z_REACTOR = 9    -- idem en mode reacteur : au niveau de la lentille
-- Tolerance de deplacement entre deux pulses (au carre). Au dela, le generateur
-- est considere en mouvement et l'effet est saute : les particules AR2 restent
-- figees dans le monde, elles laisseraient une trainee derriere un vehicule.
local CORAL_AR2_MOVE_TOL_SQR = 16   -- 4 unites

-- ============================================================
-- EFFETS DE CHAMP
-- ============================================================
-- Ambiance (toujours active, subtile) : fremissement de surface facon caustique
-- + contour Fresnel (le bord du dome vu par la camera brille). Reaction (sur
-- tirs) : onde de choc qui se propage de facette en facette depuis l'impact,
-- + surcharge de la colonne synchronisee. Valeurs par defaut a ajuster en jeu.
local FIELD_FX = {
    -- Fremissement de surface
    SHIMMER_SPEED = 1.6,
    SHIMMER_AMP   = 0.10,
    SHIMMER_KX    = 0.014,
    SHIMMER_KY    = 0.011,
    SHIMMER_KZ    = 0.018,
    -- Contour Fresnel
    RIM_INTENSITY = 0.35,
    RIM_POWER     = 2.5,
    RIM_R = 255, RIM_G = 238, RIM_B = 200,
    -- (Halo d'origine : regle par la table PULSE : GLOW_BAND / GLOW_BOOST / PERIOD)
    -- Surcharge reactive de la colonne
    SURGE_LIFE    = 0.55,
    SURGE_BOOST   = 1.0,
}

-- ============================================================
-- QUALITE DES EFFETS (ConVars client)
-- ============================================================
-- Chaque effet peut etre coupe individuellement, cote client uniquement :
-- utile pour diagnostiquer un coup de FPS, et pour les petites configurations.
-- Tout est actif par defaut : aucun changement pour qui n'y touche pas.
local CV_FX_GRAIN = CreateClientConVar("hexashield_fx_grain", "1", true, false,
    "Dotted grain on the dome shell. 0 disables it.")
local CV_FX_OUTLINES = CreateClientConVar("hexashield_fx_outlines", "1", true, false,
    "Mosaic outlines inside each panel. 0 disables them.")
local CV_FX_HALO = CreateClientConVar("hexashield_fx_halo", "1", true, false,
    "Rising column flare and descending panel glow. 0 disables them.")
local CV_FX_PARTICLES = CreateClientConVar("hexashield_fx_particles", "1", true, false,
    "Energy column particles. 0 disables them.")
local CV_FX_CORE = CreateClientConVar("hexashield_fx_core", "1", true, false,
    "AR2 energy core inside the column. 0 disables it.")
local CV_FX_PLASMA = CreateClientConVar("hexashield_fx_plasma", "1", true, false,
    "Unstable plasma filaments running across the dome. 0 disables them.")
local CV_FX_HUD = CreateClientConVar("hexashield_fx_hud", "1", true, false,
    "Floating holographic readout above the emitter. 0 disables it.")
local CV_FX_EDGES = CreateClientConVar("hexashield_fx_edges", "1", true, false,
    "Thick glowing panel edges. 0 disables them.")

-- Declare ICI, avec les autres ConVars d'effets, et non pres du code qui
-- l'utilise : il doit exister avant ENT:Initialize pour pouvoir entrer dans
-- self.fxCV. Il est lu par DrawTranslucent, qui est a 60 upvalues sur 60 et ne
-- peut referencer aucune nouvelle variable de fichier -- d'ou le passage
-- oblige par self.
-- Gain mesure en jeu : mosaique 0.759 -> 0.242 ms par image. Actif par defaut
-- depuis validation visuelle, fremissement des panneaux compris.
local CV_MOSAIC_CACHE = CreateClientConVar("hexashield_mosaic_cache", "1", true, false,
    "Reutilise les positions de la mosaique au lieu de les recalculer a chaque image.")
-- Gain mesure en jeu : remplissage 0.258 -> 0.130 ms, aretes 0.672 -> 0.473.
-- Actif par defaut depuis validation visuelle.
local CV_GEOM_CACHE = CreateClientConVar("hexashield_geom_cache", "1", true, false,
    "Reutilise les grandeurs constantes du remplissage et des aretes des panneaux.")

-- ============================================================
-- QUALITE ADAPTATIVE
-- ============================================================
-- Le client mesure son propre debit d'images et allege automatiquement les
-- effets quand ca rame. Le joueur n'a rien a faire ni a savoir : il n'aura
-- jamais a taper une commande pour que l'addon reste jouable.
--
--   niveau 0 = complet    : tous les effets
--   niveau 1 = reduit     : decorations du HUD retirees, grain retire
--   niveau 2 = minimal    : contours de mosaique retires en plus
--
-- Anti-clignotement : on descend vite, on remonte lentement, avec des seuils
-- differents dans les deux sens. Sans ca, l'addon oscillerait en boucle.
local QUALITY = { level = 0 }

local Q_DEGRADE_FPS  = 45     -- en dessous : on allege
local Q_UPGRADE_FPS  = 70     -- au dessus : on peut re-embellir
local Q_DEGRADE_HOLD = 1.0    -- secondes sous le seuil avant d'agir
local Q_UPGRADE_HOLD = 5.0    -- secondes au dessus avant de revenir (lent)
local Q_MAX_LEVEL    = 2

local CV_QUALITY = CreateClientConVar("hexashield_quality", "-1", true, false,
    "Effect quality. -1 adapts automatically to your framerate, 0 full, 1 reduced, 2 minimal.", -1, 2)

local qAvgFPS, qLowSince, qHighSince = 60, nil, nil

hook.Add("Think", "CoralShield_AdaptiveQuality", function()
    local forced = CV_QUALITY:GetInt()
    if forced >= 0 then
        QUALITY.level = math.min(forced, Q_MAX_LEVEL)
        qLowSince, qHighSince = nil, nil
        return
    end

    local ft = FrameTime()
    if ft <= 0 then return end
    -- Moyenne glissante : evite de reagir a une seule frame accidentelle.
    qAvgFPS = qAvgFPS * 0.95 + (1 / ft) * 0.05

    local now = RealTime()
    if qAvgFPS < Q_DEGRADE_FPS then
        qHighSince = nil
        qLowSince = qLowSince or now
        if now - qLowSince >= Q_DEGRADE_HOLD and QUALITY.level < Q_MAX_LEVEL then
            QUALITY.level = QUALITY.level + 1
            qLowSince = now
        end
    elseif qAvgFPS > Q_UPGRADE_FPS then
        qLowSince = nil
        qHighSince = qHighSince or now
        if now - qHighSince >= Q_UPGRADE_HOLD and QUALITY.level > 0 then
            QUALITY.level = QUALITY.level - 1
            qHighSince = now
        end
    else
        qLowSince, qHighSince = nil, nil
    end
end)

function ENT:Initialize()
    self:RegisterShield()
    self:DrawShadow(false)

    -- Rayon reseau -> champ d'instance, avant de batir la geometrie : les
    -- panneaux sont tailles pour self.SHIELD_RADIUS juste en dessous. Si la
    -- premiere mise a jour reseau n'est pas encore arrivee, ApplyRadius rend
    -- le defaut de classe et la geometrie sera celle d'un dome standard.
    -- Reconstruire la geometrie quand le rayon change apres coup releve du
    -- cache par rayon, qui n'existe pas encore : aujourd'hui aucun dome ne
    -- change de taille en cours de vie.
    self:ApplyRadius()
    self:NetworkVarNotify("ShieldRadius", function(ent) ent:ApplyRadius() end)

    -- Geometrie partagee du rayon de cette instance. Les references sont gardees
    -- sur l'entite : deux domes de rayons differents ne peuvent plus lire les
    -- sommets l'un de l'autre, ce qui arrivait avec les anciens singletons.
    local tpl = GetPanelTemplate(self.SHIELD_RADIUS)
    self.plasmaVerts = tpl.verts
    self.plasmaAdj   = tpl.adj

    self.panels = {}
    local now = CurTime()
    for i, p in ipairs(tpl.panels) do
        self.panels[i] = {
            v1 = p.v1, v2 = p.v2, v3 = p.v3,
            vi1 = p.vi1, vi2 = p.vi2, vi3 = p.vi3,  -- indices de sommets (graphe plasma)
            u1 = p.u1, vv1 = p.vv1,
            u2 = p.u2, vv2 = p.vv2,
            u3 = p.u3, vv3 = p.vv3,
            subTris = p.subTris,
            center = p.center,
            heightNorm = p.heightNorm,
            -- Animation
            flashEnd = 0,
            flashIntensity = 0,
            -- Stress (incrémenté par OnImpact, décroît avec le temps)
            stress = 0,
            -- Chauffe visuelle (rouge) : suit le stress avec inertie propre
            heat = 0,
            -- Périmètre pré-calculé (pour les effets de stabilisation / TriPerimeterPos)
            L1 = p.v1:Distance(p.v2),
            L2 = p.v2:Distance(p.v3),
            L3 = p.v3:Distance(p.v1),
            P  = p.v1:Distance(p.v2) + p.v2:Distance(p.v3) + p.v3:Distance(p.v1),
            -- Throttle du scan LiDAR (une passe toutes les X s tant que rouge)
            lastScan  = -999,
            scanStart = -999,
            -- Seed propre pour désynchroniser l'essaim aléatoire entre panneaux
            fxSeed = math.random(1, 9999),
            -- Offset aléatoire pour l'oscillation de fade (chaque panneau a
            -- sa propre phase, pour que les panneaux stressés ne fadent pas
            -- en synchronisation parfaite — effet plus organique).
            fadeOffset = math.Rand(0, math.pi * 2),
        }
    end

    -- Pour le tracking du temps écoulé (pour décroissance du stress)
    self.lastThinkTime = now

    -- Filaments de plasma (style lampe à plasma : énergie qui rampe sur les arêtes)
    self.filaments = {}
    -- Promeneurs : têtes qui glissent sur les arêtes (circuit)
    self.runners = {}
    -- Arêtes actuellement illuminées par le passage des promeneurs (avec fade)
    self.edgeGlow = {}

    -- Particules de la colonne d'énergie. Elles utilisent NOTRE sprite
    -- (coral_shield/particle_glow) et non ceux du jeu : un sprite partage
    -- peut etre remplace par un autre addon, et un remplacant non additif
    -- fait apparaitre son fond noir sous forme de carres opaques.
    -- Emetteur laisse en mode 2D VOLONTAIREMENT : les particules y sont des
    -- panneaux qui font face a la camera, ce qui est le rendu voulu. Le mode 3D
    -- leur donne une orientation fixe dans l'espace, et on les voit alors de
    -- face d'un cote, par la tranche de l'autre. Essaye, constate, ne recommence
    -- pas. Le prix a payer est un tri de profondeur approximatif, qui produit
    -- des artefacts sur certaines cartes : c'est pour ca que la quantite emise
    -- reste volontairement basse.
    self.particleEmitter = ParticleEmitter(self:GetPos())
    self.lastParticleTime = now
    -- ConVars de qualite routees via self : la grosse fonction de rendu est a
    -- la limite des 60 upvalues, on ne peut pas y referencer de nouvelles locales.
    self.fxCV = {
        grain     = CV_FX_GRAIN,
        outlines  = CV_FX_OUTLINES,
        halo      = CV_FX_HALO,
        particles = CV_FX_PARTICLES,
        hud       = CV_FX_HUD,
        edges     = CV_FX_EDGES,
        plasma    = CV_FX_PLASMA,
        mosaic    = CV_MOSAIC_CACHE,
        geom      = CV_GEOM_CACHE,
        q         = QUALITY,
    }
    self.mosLineHW     = MOSAIC.LINE_W * 0.5   -- demi-epaisseur des contours mosaique
    self.mosLineBright = MOSAIC.LINE_BRIGHT
    self.mosLineAlpha  = MOSAIC.LINE_ALPHA

    -- Echeance du prochain pulse AR2. Les pulses sont emis par un hook unique
    -- (voir CoralShield_AR2Pulses plus bas) et non plus par un timer par
    -- entite ; chaque bouclier garde simplement sa date de prochain tir, ce qui
    -- preserve exactement la cadence d'origine.
    self.ar2NextPulse = 0

    -- Marques d'impact persistantes (effet "pare-balles" sur la coque)
    self.impacts = {}
    self.fieldFX = FIELD_FX

    -- Fix frustum culling : la bbox doit englober toute la sphère (et un peu plus)
    local r = self.SHIELD_RADIUS + 20
    self:SetRenderBounds(Vector(-r, -r, -r), Vector(r, r, r))
end

-- ============================================================
-- ENT:OnRemove : cleanup du ParticleEmitter
-- ============================================================
function ENT:OnRemove()
    self:UnregisterShield()

    if self.particleEmitter then
        self.particleEmitter:Finish()
        self.particleEmitter = nil
    end
    -- Un IMesh vit en memoire video et n'est PAS ramasse par le GC de Lua.
    -- Sans ce Destroy explicite, chaque bouclier detruit laisserait sa
    -- geometrie derriere lui.
    if self.dotMesh then
        self.dotMesh:Destroy()
        self.dotMesh = nil
    end
    -- Plus de timer AR2 a retirer : les pulses viennent d'un hook unique qui
    -- parcourt le registre, et le retrait du registre suffit a les arreter.
end

-- ============================================================
-- COULEUR DE BASE selon HP global (inchangé)
-- ============================================================
-- LerpColor vit dans coral_shield/render_math.lua, aliasee en haut de ce fichier.

-- ============================================================
-- COULEUR PERSONNALISEE
-- ============================================================
-- Chaque joueur choisit la teinte de SON bouclier, et les autres la voient :
-- la preference part au serveur, qui la stocke sur le joueur ; le dome lit
-- ensuite celle de son proprietaire. Un decalage de teinte plutot qu'une
-- couleur fixe, pour que les etats de degat restent lisibles (le dome palit
-- toujours de la meme facon en perdant de la vie).
local CV_COLOR = CreateClientConVar("hexashield_color", "0", true, false,
    "Shield hue in degrees. 0 keeps the default amber.", 0, 360)
local CV_SAT = CreateClientConVar("hexashield_saturation", "100", true, false,
    "Shield colour saturation in percent. 0 gives a white shield.", 0, 100)

-- Jeu de teintes propre a la Palissade : elle se distingue ainsi du jetable au
-- premier coup d'oeil, ce qui compte quand on en pose des deux sortes.
local CV_PAL_COLOR = CreateClientConVar("hexapalisade_color", "0", true, false,
    "Palisade dome hue in degrees. 0 keeps the default amber.", 0, 360)
local CV_PAL_SAT = CreateClientConVar("hexapalisade_saturation", "100", true, false,
    "Palisade dome saturation in percent. 0 gives a white dome.", 0, 100)

local function SendColorPref()
    RunConsoleCommand("hexashield_color_set", CV_COLOR:GetInt(), CV_SAT:GetInt())
    RunConsoleCommand("hexapalisade_color_set", CV_PAL_COLOR:GetInt(), CV_PAL_SAT:GetInt())
end

cvars.AddChangeCallback("hexashield_color", function() SendColorPref() end, "HexaColorSync")
cvars.AddChangeCallback("hexashield_saturation", function() SendColorPref() end, "HexaSatSync")
cvars.AddChangeCallback("hexapalisade_color", function() SendColorPref() end, "HexaPalColorSync")
cvars.AddChangeCallback("hexapalisade_saturation", function() SendColorPref() end, "HexaPalSatSync")
hook.Add("InitPostEntity", "HexaShield_SendColorPref", function()
    timer.Simple(2, SendColorPref)
end)

-- Cache : la conversion de teinte est refaite seulement quand la couleur ou
-- l'etat changent, pas a chaque appel.
local hueCache = {}

local function ShiftHue(r, g, b, hue, satMul)
    if hue == 0 and satMul >= 1 then return r, g, b end

    local key = math.floor(satMul * 100) * 400000000 + hue * 1000000
        + math.floor(r) * 10000 + math.floor(g) * 100 + math.floor(b)
    local hit = hueCache[key]
    if hit then return hit[1], hit[2], hit[3] end

    local h, sat, val = ColorToHSV(Color(r, g, b))
    local c = HSVToColor((h + hue) % 360, math.Clamp(sat * satMul, 0, 1), val)
    hueCache[key] = { c.r, c.g, c.b }
    return c.r, c.g, c.b
end

-- Le drapeau reactorMode n'existe que cote serveur : le client le lit via le
-- reseau, sans quoi il garde le panneau complet et dessine le mauvais emetteur.
function ENT:IsReactorMode()
    if self.reactorMode then return true end
    return self:GetNW2Bool("HexaReactorMode", false)
end

function ENT:GetOwnerColorPref()
    local owner = self:GetShieldOwner()
    if IsValid(owner) and owner:IsPlayer() then
        -- Chaque generateur puise dans son propre jeu de teintes.
        if self:IsReactorMode() then
            return owner:GetNW2Int("HexaPalisadeHue", 0),
                   owner:GetNW2Int("HexaPalisadeSat", 100) / 100
        end
        return owner:GetNW2Int("HexaShieldHue", 0),
               owner:GetNW2Int("HexaShieldSat", 100) / 100
    end
    return 0, 1
end

function ENT:GetBaseColor(ratio)
    local r, g, b, a = self:GetBaseColorRaw(ratio)
    local hue, satMul = self:GetOwnerColorPref()
    if hue ~= 0 or satMul < 1 then
        r, g, b = ShiftHue(r, g, b, hue, satMul)
    end
    return r, g, b, a
end

function ENT:GetBaseColorRaw(ratio)
    if ratio > THR_DESAT then
        return COL_HEALTHY.r, COL_HEALTHY.g, COL_HEALTHY.b, ALPHA_HEALTHY
    elseif ratio > THR.PALE then
        local t = (ratio - THR.PALE) / (THR_DESAT - THR.PALE)
        local c = LerpColor(t, COL_DESAT, COL_HEALTHY)
        return c.r, c.g, c.b, Lerp(t, ALPHA_DESAT, ALPHA_HEALTHY)
    else
        local t = math.max(0, ratio) / THR.PALE
        local c = LerpColor(t, COL_PALE, COL_DESAT)
        return c.r, c.g, c.b, Lerp(t, ALPHA_PALE, ALPHA_DESAT)
    end
end

-- ============================================================
-- PROGRESSION DE DÉPLOIEMENT
-- ============================================================
-- Retourne un facteur 0..1 indiquant où on en est dans l'animation
-- de déploiement (1 = déploiement terminé).
function ENT:GetDeployProgress(now)
    local deployTime = self:GetDeployTime()
    if deployTime <= 0 then return 1 end
    local since = now - deployTime
    return math.Clamp(since / DEPLOY_DURATION, 0, 1)
end

-- Pour un panneau donné et la progression globale, retourne :
--   alpha (0..1)  -- multiplicateur d'opacité dû à l'apparition
--   flash (0..1)  -- intensité du flash blanc d'apparition (fade out)
--
-- Animation en 2 phases :
--   - Pendant la phase cône (deployProgress < DEPLOY.PHASE_CONE_END), les
--     panneaux sont invisibles (alpha=0)
--   - Pendant la phase panneaux, ils apparaissent du HAUT (heightNorm=1) vers
--     le BAS (heightNorm=0)
local function GetPanelDeployState(heightNorm, deployProgress)
    if deployProgress >= 1 then return 1, 0 end

    -- Phase 1 : la colonne monte, les panneaux n'existent pas encore
    if deployProgress < DEPLOY.PHASE_CONE_END then
        return 0, 0
    end

    -- Phase 2 : déploiement des panneaux du haut vers le bas
    -- mappedProgress va de 0 (début phase 2) à 1 (fin)
    local mappedProgress = (deployProgress - DEPLOY.PHASE_CONE_END) / (1 - DEPLOY.PHASE_CONE_END)
    -- Inversion : haut = 0 (apparaît en premier), bas = 1 (apparaît en dernier)
    local inverseHeight = 1 - heightNorm

    local panelStart = inverseHeight * (1 - DEPLOY_PANEL_FADE_FRAC)
    local panelEnd   = panelStart + DEPLOY_PANEL_FADE_FRAC

    if mappedProgress >= panelEnd then return 1, 0 end
    if mappedProgress <= panelStart then return 0, 0 end

    local t = (mappedProgress - panelStart) / DEPLOY_PANEL_FADE_FRAC
    return t, (1 - t) * DEPLOY.FLASH_INTENSITY
end

-- Miroir de GetPanelDeployState pour la MORT PAR BATTERIE : les panneaux se
-- désintègrent du HAUT (heightNorm=1) vers le BAS, c.-à-d. le déploiement joué
-- à l'envers. Pilotée par deathProgress (0→1). Retourne :
--   alpha (1→0) -- opacité restante (1 = intact, 0 = désintégré)
--   flash (0..1)-- flash blanc au moment où le front atteint le panneau
local function GetPanelDisintegrateState(heightNorm, deathProgress)
    if deathProgress <= 0 then return 1, 0 end
    -- haut = 0 (se désintègre en premier), bas = 1 (en dernier)
    local inverseHeight = 1 - heightNorm
    local panelStart = inverseHeight * (1 - DEPLOY_PANEL_FADE_FRAC)
    local panelEnd   = panelStart + DEPLOY_PANEL_FADE_FRAC
    if deathProgress <= panelStart then return 1, 0 end   -- pas encore atteint
    if deathProgress >= panelEnd   then return 0, 0 end   -- déjà désintégré
    local t = (deathProgress - panelStart) / DEPLOY_PANEL_FADE_FRAC  -- 0→1
    -- fade-out + flash blanc concentré au début de la désintégration du panneau
    return 1 - t, (1 - t) * DEPLOY.FLASH_INTENSITY
end

-- ============================================================
-- SYSTÈME PLASMA : pathfinding par marche aléatoire le long des arêtes
-- ============================================================
-- Génère un chemin de `length` sommets à partir de `startIdx`, en suivant les
-- arêtes du mesh (marche aléatoire qui évite de revenir sur ses pas).
function ENT:GenerateFilamentPath(startIdx, length)
    local adjacency = self.plasmaAdj
    if not adjacency then return { startIdx } end
    local path = { startIdx }
    local current, prev = startIdx, nil
    for _ = 2, length do
        local neighbors = adjacency[current]
        if not neighbors or #neighbors == 0 then break end
        -- Candidats = voisins sauf celui d'où on vient (pour ne pas faire demi-tour)
        local candidates = {}
        for _, n in ipairs(neighbors) do
            if n ~= prev then candidates[#candidates + 1] = n end
        end
        if #candidates == 0 then candidates = neighbors end
        local nxt = candidates[math.random(#candidates)]
        path[#path + 1] = nxt
        prev, current = current, nxt
    end
    return path
end

-- Crée un filament et l'ajoute à la liste.
function ENT:SpawnFilament(startIdx, life, alpha, ambient, now)
    self.filaments[#self.filaments + 1] = {
        path     = self:GenerateFilamentPath(startIdx, PLASMA.LENGTH),
        born     = now,
        life     = life,
        alpha    = alpha,
        ambient  = ambient,
        seed     = math.Rand(0, 1000),
        forkAt   = math.Rand(PLASMA.FORK_AT_MIN, PLASMA.FORK_AT_MAX),
        forkSide = (math.random(2) == 1) and 1 or -1,
    }
end

-- Met a jour (regenere) et rend les filaments de plasma.
-- Refonte "eclair" : tronc zigzagant grenade -> coque (amplitude en cloche,
-- accroche aux deux bouts), embout lumineux au contact, fourche sur les
-- filaments d'impact, epaisseur degressive, teinte d'etat. FUSION : a la
-- mort d'un filament, sa tete se detache et devient un promeneur -- le
-- generateur decharge, l'energie livree circule ensuite sur le reseau.
-- src : l'electrode d'ou naissent les filaments. origin reste le repere des
-- sommets de la coque, sur lesquels ils rampent. Sur la Palissade les deux
-- different ; les confondre soulevait tout le plasma au-dessus de la coque.
function ENT:DrawPlasma(origin, now, ratio, src)
    src = src or origin
    -- Mise en local en tete de fonction : le corps y accede dans trois boucles,
    -- l'acces reste aussi direct qu'avec l'ancien upvalue de fichier.
    local verts = self.plasmaVerts
    if not verts then return end
    self.filaments = self.filaments or {}
    self.runners   = self.runners or {}

    -- 1. Purger les expires : chaque mort detache un promeneur (sous plafond)
    local ambientAlive = 0
    for i = #self.filaments, 1, -1 do
        local f = self.filaments[i]
        if now - f.born > f.life then
            if #self.runners < PLASMA.RUNNER_MAX then
                self.runners[#self.runners + 1] = {
                    path  = self:GenerateFilamentPath(f.path[#f.path], PLASMA.RUNNER_PATH_LEN),
                    born  = now,
                    speed = math.Rand(PLASMA.RUNNER_SPEED_MIN, PLASMA.RUNNER_SPEED_MAX),
                }
            end
            table.remove(self.filaments, i)
        elseif f.ambient then
            ambientAlive = ambientAlive + 1
        end
    end

    -- 2. Maintenir le quota de filaments ambiants (danse permanente)
    while ambientAlive < PLASMA.AMBIENT_COUNT do
        self:SpawnFilament(
            math.random(#verts),
            PLASMA.AMBIENT_LIFE * math.Rand(0.7, 1.3),
            PLASMA.AMBIENT_ALPHA, true, now
        )
        ambientAlive = ambientAlive + 1
    end

    -- 3. Rendu : tronc zigzagant -> embout -> rampe le long des aretes
    render.SetMaterial(BEAM_MAT)
    local cr, cg, cb = self:GetBaseColor(ratio)
    local tick = math.floor(now * PLASMA.ZIGZAG_HZ)
    local tips = {}
    for _, f in ipairs(self.filaments) do
        local lifeFrac = (now - f.born) / f.life  -- 0..1
        local fade
        if lifeFrac < PLASMA.FADE then
            fade = lifeFrac / PLASMA.FADE
        elseif lifeFrac > 1 - PLASMA.FADE then
            fade = (1 - lifeFrac) / PLASMA.FADE
        else
            fade = 1
        end
        local A = f.alpha * fade
        if A >= 1 then
            local col    = Color(cr, cg, cb, A)
            local target = origin + verts[f.path[1]]
            local span   = target - src
            local dist   = span:Length()
            local dir    = span / math.max(0.001, dist)
            local u      = dir:Cross(Vector(0, 0, 1))
            if u:LengthSqr() < 0.01 then u = dir:Cross(Vector(1, 0, 0)) end
            u:Normalize()
            local v = dir:Cross(u)

            -- [A] tronc zigzagant, [E] epaisseur degressive
            local segs = PLASMA.ZIGZAG_SEGS
            local sd   = f.seed or 0
            local pts  = { src }
            for k = 1, segs - 1 do
                local fr   = k / segs
                local bell = math.sin(math.pi * fr)
                local du   = (PseudoRand(sd + k * 7.3 + tick * 0.61) - 0.5)
                           * 2 * PLASMA.ZIGZAG_AMP * bell
                local dv   = (PseudoRand(sd + k * 13.7 + tick * 0.61 + 50) - 0.5)
                           * 2 * PLASMA.ZIGZAG_AMP * bell
                pts[#pts + 1] = src + span * fr + u * du + v * dv
            end
            pts[#pts + 1] = target
            for k = 2, #pts do
                local w = Lerp((k - 1.5) / (#pts - 1), PLASMA.WIDTH0, PLASMA.WIDTH1)
                render.DrawBeam(pts[k - 1], pts[k], w, 0, 1, col)
                if not f.ambient then
                    render.DrawBeam(pts[k - 1], pts[k], w * 0.45, 0, 1,
                        Color(255, 246, 230, A * 0.55))
                end
            end

            -- [C] fourche (filaments d'impact uniquement)
            if not f.ambient then
                local fi   = math.max(2, math.floor(#pts * (f.forkAt or 0.55)))
                local fp   = pts[fi]
                local fdir = (dir * 0.5 + u * (f.forkSide or 1) * 0.85):GetNormalized()
                local flen = dist * PLASMA.FORK_LEN
                local prev = fp
                for k = 1, 3 do
                    local fr   = k / 3
                    local bell = math.sin(math.pi * fr)
                    local du   = (PseudoRand(sd * 1.7 + k * 9.1 + tick * 0.61) - 0.5)
                               * 2 * PLASMA.ZIGZAG_AMP * 0.7 * bell
                    local cur  = fp + fdir * (flen * fr) + v * du
                    render.DrawBeam(prev, cur, PLASMA.WIDTH1, 0, 1,
                        Color(cr, cg, cb, A * PLASMA.FORK_ALPHA))
                    prev = cur
                end
            end

            -- [D] rampe le long des aretes (fine, teintee)
            local prevPos = target
            for jj = 2, #f.path do
                local vpos = origin + verts[f.path[jj]]
                render.DrawBeam(prevPos, vpos, PLASMA.RAMP_W, 0, 1, col)
                prevPos = vpos
            end

            tips[#tips + 1] = { p = target, a = A, s = sd }
        end
    end

    -- 4. [B] Embouts : point d'impact lumineux au contact de la coque
    if #tips > 0 and PLASMA.TIP_SIZE > 0.05 then
        render.SetMaterial(IMPACT_MAT)
        for k = 1, #tips do
            local tp = tips[k]
            local ts = PLASMA.TIP_SIZE * (0.8 + 0.4 * PseudoRand(tp.s + tick))
            render.DrawSprite(tp.p, ts, ts,
                Color(255, 246, 230, math.min(255, tp.a * 1.3)))
        end
        render.SetMaterial(BEAM_MAT)
    end
end

-- Promeneurs : têtes lumineuses qui glissent le long des arêtes. Chaque arête
-- traversée s'illumine puis s'éteint (piste de circuit qui se charge au passage).
-- Position basée sur le temps absolu (robuste aux multiples appels de Draw/frame).
function ENT:DrawRunners(origin, now)
    -- Idem DrawPlasma : mise en local, lue par pointAt et par la boucle de rendu.
    local verts = self.plasmaVerts
    if not verts then return end
    self.runners  = self.runners or {}
    self.edgeGlow = self.edgeGlow or {}

    -- (Plus de quota automatique : les promeneurs NAISSENT des filaments
    -- mourants -- la tete detachee continue de courir sur le reseau.
    -- Voir DrawPlasma, etape 1. Plafond : PLASMA.RUNNER_MAX.)

    -- Position (continue) le long d'un chemin au paramètre p (0 = 1er sommet)
    local function pointAt(path, p)
        if not istable(path) or #path <= 0 then return vector_origin end
        p = math.max(0, tonumber(p) or 0)
        local idx = math.Clamp(math.floor(p), 0, math.max(0, #path - 1))
        local frac = math.Clamp(p - idx, 0, 1)
        local a = verts[path[math.min(idx + 1, #path)]]
        local b = verts[path[math.min(idx + 2, #path)]]
        if not isvector(a) then a = vector_origin end
        if not isvector(b) then b = a end
        return a + (b - a) * frac
    end

    -- 1. Avancer chaque promeneur + allumer l'arete qu'il traverse.
    -- Vie FINIE : arrive au bout de son chemin, le promeneur s'eteint
    -- (l'energie livree par le filament s'est dissipee dans le reseau).
    for ri = #self.runners, 1, -1 do
        local run  = self.runners[ri]
        local head = (now - run.born) * run.speed
        if head >= #run.path - 1 then
            table.remove(self.runners, ri)
        else
            run.head = head
            -- Arete courante = entre les 2 sommets encadrant head -> on l'allume
            local idx = math.floor(head)
            local va  = run.path[idx + 1]
            local vb  = run.path[math.min(idx + 2, #run.path)]
            if va and vb and va ~= vb then
                local key = (va < vb) and (va * 100 + vb) or (vb * 100 + va)
                self.edgeGlow[key] = { a = va, b = vb, t = now }
            end
        end
    end

    -- 2. Rendu des arêtes illuminées (intensité décroît après le passage)
    render.SetMaterial(BEAM_MAT)
    local cr, cg, cb = PLASMA.RUNNER_COLOR.r, PLASMA.RUNNER_COLOR.g, PLASMA.RUNNER_COLOR.b
    for key, g in pairs(self.edgeGlow) do
        local intensity = 1 - (now - g.t) / PLASMA.EDGE_GLOW_FADE
        if intensity <= 0 then
            self.edgeGlow[key] = nil
        else
            local pa = origin + verts[g.a]
            local pb = origin + verts[g.b]
            render.DrawBeam(pa, pb, PLASMA.EDGE_GLOW_WIDTH, 0, 1,
                Color(cr, cg, cb, PLASMA.EDGE_GLOW_ALPHA * intensity))
        end
    end

    -- 3. Tête vive de chaque promeneur (point lumineux qui glisse sur l'arête)
    for _, run in ipairs(self.runners) do
        local h  = run.head or 0
        local h1 = math.max(0, h - 0.12)
        local h2 = math.min(#run.path - 1, h + 0.12)
        local pt1 = origin + pointAt(run.path, h1)
        local pt2 = origin + pointAt(run.path, h2)
        local fadeR = math.Clamp(math.min(h / PLASMA.RUNNER_FADE,
            (#run.path - 1 - h) / PLASMA.RUNNER_FADE), 0, 1)
        render.DrawBeam(pt1, pt2, PLASMA.RUNNER_WIDTH * 2, 0, 1,
            Color(cr, cg, cb, math.min(255, PLASMA.RUNNER_ALPHA * 2.4 * fadeR)))
    end
end

-- ============================================================
-- EFFETS DE STABILISATION : se jouent en continu tant qu'un triangle est
-- "chaud" (rouge / endommagé). Trois sous-effets se superposent :
--   (1) CONTENTION : 3 faisceaux grenade → périmètre, tournant lentement
--   (2) ESSAIM     : ~15 faisceaux grenade → points aléatoires de la surface
--   (3) SCAN LiDAR : balayage périodique (refroidissement), une passe / 2 s
-- Intensité ∝ chauffe du panneau ; nb max de panneaux traités cappé (perf).
-- ============================================================


function ENT:DrawDamageEffects(origin, now, src)
    local panels = self.panels
    if not panels then return end
    render.SetMaterial(BEAM_MAT)
    local count = 0
    -- Vague de deploiement : les panneaux qui apparaissent (front descendant) recoivent
    -- aussi les 3 effets ; le cap est releve transitoirement pour couvrir le front.
    local deployProgress = self:GetDeployProgress(now)
    local cap = (deployProgress < 1) and DEPLOY_WAVE.MAX_PANELS or IMPACT_FX.MAX_PANELS
    for i = 1, #panels do
        local p = panels[i]
        -- Deux sources de chaleur :
        --  - impactHeat : panneau chauffe par des tirs -> simple refroidissement,
        --    SEUL le scan est joue (la zone n'est pas percee ; ~30 faisceaux
        --    economises par panneau).
        --  - eventHeat : reparation de breche ou vague de deploiement -> la zone
        --    est reellement ouverte/en construction, les 3 effets sont joues.
        local impactHeat = p.heat or 0
        local eventHeat  = 0
        if p.breachEnd and p.breachEnd > now then
            local bsince = now - (p.breachStart or now)
            if bsince >= BREACH.OPEN_DUR then
                -- Enveloppe montee / plateau / fondu : le plateau tient tant que
                -- la reparation est prolongee par de nouveaux impacts ; le fondu
                -- n'arrive qu'a l'approche de la vraie fin (retour au calme).
                local rh = math.min((bsince - BREACH.OPEN_DUR) / BREACH.FX_FADE_IN,
                                    (p.breachEnd - now) / BREACH.FX_FADE_OUT, 1)
                rh = math.Clamp(rh, 0, 1) * RepairFlicker(now, p.fxSeed)
                eventHeat = math.max(eventHeat, rh)
            end
        end
        if deployProgress < 1 then
            local da = GetPanelDeployState(p.heightNorm, deployProgress)
            eventHeat = math.max(eventHeat, math.sin(da * math.pi) * DEPLOY_WAVE.INTENSITY)
        end
        local heat = math.max(impactHeat, eventHeat)
        if heat > IMPACT_FX.HEAT_THRESHOLD then
            if eventHeat > IMPACT_FX.HEAT_THRESHOLD then
                self:FxContainment(origin, now, p, heat, src)
                self:FxSwarm(origin, now, p, heat, src)
            end
            self:FxScan(origin, now, p, heat, src)
            count = count + 1
            if count >= cap then break end
        else
            -- panneau refroidi : on réarme son scan pour la prochaine chauffe
            p.scanStart = -999
        end
    end
end

-- (1) Contention : 3 faisceaux grenade → 3 points qui tournent lentement le
-- long du périmètre du triangle (les "pinces" qui contiennent la zone).
-- src : d'ou part le faisceau qui suit la tete de course. origin reste le
-- repere du perimetre du panneau, sur lequel la trainee se dessine.
function ENT:FxContainment(origin, now, p, heat, src)
    src = src or origin
    local col   = IMPACT_FX.CONTAIN_COLOR
    local a     = IMPACT_FX.CONTAIN_ALPHA * math.min(1, heat * 1.4)
    if a < 1 then return end
    local width = IMPACT_FX.CONTAIN_WIDTH
    local trail = IMPACT_FX.CONTAIN_TRAIL
    local tseg  = IMPACT_FX.CONTAIN_TRAIL_SEG
    local baseU = now * IMPACT_FX.CONTAIN_SPEED
    for h = 0, 2 do
        local headU = baseU + h / 3
        local head  = origin + TriPerimeterPos(p, headU)
        render.DrawBeam(src, head, width, 0, 1, Color(col.r, col.g, col.b, a))
        for s = 1, tseg do
            local u0 = headU - trail * (s / tseg)
            local u1 = headU - trail * ((s - 1) / tseg)
            local at = a * (1 - (s - 1) / tseg) * 0.8
            if at > 1 then
                render.DrawBeam(origin + TriPerimeterPos(p, u0),
                                origin + TriPerimeterPos(p, u1),
                                width, 0, 1, Color(col.r, col.g, col.b, at))
            end
        end
    end
end

-- (2) Essaim : ~15 faisceaux du centre vers des points qui DERIVENT en continu
-- dans le triangle (chacun sa propre boucle) -> glisse au lieu de clignoter.
-- src : d'ou partent les tiges. Distinct d'origin, qui reste le repere des
-- sommets du panneau. Sur la Palissade les deux different : le centre du dome
-- tombe dans le corps de l'appareil, alors que les faisceaux doivent jaillir de
-- la lentille. Confondre les deux decalait les cibles avec la source.
function ENT:FxSwarm(origin, now, p, heat, src)
    src = src or origin
    local col = IMPACT_FX.SWARM_COLOR
    local a   = IMPACT_FX.SWARM_ALPHA * math.min(1, heat * 1.5)
    if a < 1 then return end
    local cc = Color(col.r, col.g, col.b, a)
    local v1 = p.v1
    local v2 = p.v2
    local v3 = p.v3
    local t  = now * IMPACT_FX.SWARM_SPEED
    local tips = {}
    for k = 1, IMPACT_FX.SWARM_RAYS do
        -- Coordonnees barycentriques animees par 3 sinus dephases ; la somme est
        -- renormalisee a 1, donc le point reste toujours dans le triangle.
        local ph = (k + p.fxSeed) * 2.399963
        local b1 = 0.5 + 0.5 * math.sin(t * 0.91 + ph)
        local b2 = 0.5 + 0.5 * math.sin(t * 1.17 + ph * 1.7 + 1.3)
        local b3 = 0.5 + 0.5 * math.sin(t * 1.39 + ph * 2.3 + 2.6)
        local inv = 1 / math.max(0.05, b1 + b2 + b3)
        b1, b2, b3 = b1 * inv, b2 * inv, b3 * inv
        local pt = origin + v1 * b1 + v2 * b2 + v3 * b3
        render.DrawBeam(src, pt, IMPACT_FX.SWARM_WIDTH, 0, 1, cc)
        tips[k] = pt
    end
    -- Embouts : point d'impact lumineux la ou chaque tige touche le panneau,
    -- comme un laser sur une surface.
    render.SetMaterial(IMPACT_MAT)
    local tc = Color(255, 246, 230, math.min(255, a * 1.25))
    for k = 1, #tips do
        render.DrawSprite(tips[k], IMPACT_FX.SWARM_TIP_SIZE, IMPACT_FX.SWARM_TIP_SIZE, tc)
    end
    render.SetMaterial(BEAM_MAT)
end

-- (3) Scan LiDAR : ligne de balayage qui descend le triangle (sommet → base),
-- accompagnée d'une gerbe de rayons fins depuis la grenade. Une passe toutes
-- les SCAN_INTERVAL secondes tant que le panneau reste chaud (refroidissement).
-- src : d'ou jaillit la gerbe de rayons. origin reste le repere du triangle
-- balaye par la ligne de scan.
function ENT:FxScan(origin, now, p, heat, src)
    src = src or origin
    -- (Re)déclenche une passe si le délai est écoulé
    if now - (p.lastScan or -999) >= IMPACT_FX.SCAN_INTERVAL then
        p.lastScan  = now
        p.scanStart = now
    end
    local ss = p.scanStart
    if not ss or ss < 0 then return end
    local age = now - ss
    if age >= IMPACT_FX.SCAN_LIFE then return end

    local col  = IMPACT_FX.SCAN_COLOR
    local prog = age / IMPACT_FX.SCAN_LIFE
    local a    = IMPACT_FX.SCAN_ALPHA * math.min(1, heat * 1.5)
    -- Balayage TOUJOURS de haut en bas : coupe du triangle par un plan
    -- horizontal qui descend. La direction est identique pour tous les
    -- panneaux, quel que soit l'ordre de leurs sommets.
    if not p.zTop then
        p.zTop = math.max(p.v1.z, p.v2.z, p.v3.z)
        p.zBot = math.min(p.v1.z, p.v2.z, p.v3.z)
    end
    local zc = p.zTop - prog * (p.zTop - p.zBot)
    local pts, np = {}, 0
    local function edge(va, vb)
        local da, db = va.z - zc, vb.z - zc
        if (da <= 0 and db > 0) or (da > 0 and db <= 0) then
            local t = da / (da - db)
            np = np + 1
            pts[np] = va + (vb - va) * t
        end
    end
    edge(p.v1, p.v2); edge(p.v2, p.v3); edge(p.v3, p.v1)
    if np < 2 then return end
    local wA = origin + pts[1]
    local wB = origin + pts[2]
    render.DrawBeam(wA, wB, IMPACT_FX.SCAN_LINE_WIDTH, 0, 1,
        Color(col.r, col.g, col.b, a))
    local cRay = Color(col.r, col.g, col.b, a * 0.30)
    local rays = IMPACT_FX.SCAN_RAYS
    for k = 0, rays do
        render.DrawBeam(src, LerpVector(k / rays, wA, wB),
            IMPACT_FX.SCAN_WIDTH, 0, 1, cRay)
    end
end

-- ============================================================
-- BANDEROLE "DANGER" : anneau de texte alarme qui tourne autour de l'équateur
-- du dôme quand la batterie est basse (~30%, comme les ⚠).
-- Style banderole holographique sci-fi militaire.
-- ============================================================
function ENT:DrawDangerBanner(origin,now,ratio)
    local dangerLevel=math.Clamp((BANNER.HP_RAMP_START-ratio)/(BANNER.HP_RAMP_START-BANNER.HP_RAMP_FULL),0,1)
    if dangerLevel<0.05 or not (PP and PP.UI) then return end
    local radius=self.SHIELD_RADIUS
    local inside=EyePos():DistToSqr(origin)<radius*radius
    PP.UI.World.ShieldDanger(origin,radius,self.BASE_RADIUS,now,dangerLevel,inside and BANNER.INSIDE_ALPHA or 1)
end

]================]

