-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/client_bundle_06.lua
return [================[nImpact ~= nil

    for _ = 1, count do
        local hitPos = net.ReadVector()
        if valid then
            shield:OnImpact(hitPos)
        end
    end
end)

-- ============================================================
-- PULSES AR2 DU COEUR DE COLONNE
-- ============================================================
-- Un seul hook pour tous les domes, au lieu d'un timer.Create par entite.
-- Chaque bouclier garde sa propre echeance (ar2NextPulse), donc la cadence de
-- CORAL_AR2_INTERVAL est preservee a l'identique, independamment du framerate.
--
-- Trois filtres, aucun n'existait : un dome a 3 000 unites derriere le joueur
-- emettait autant que celui sous lequel il se tenait.
--
--   1. Dormance. IsDormant est vrai quand le client ne recoit plus l'entite.
--      Test fiable et gratuit, la ou un cone de vue couperait a tort un dome
--      dont seul le sommet depasse a l'ecran.
--   2. Distance, proportionnelle au rayon comme pour les lumieres.
--   3. Qualite : intervalle double en niveau reduit, aucun pulse en minimal.
--
-- Zero allocation par pulse. L'ancien code en faisait cinq -- un EffectData,
-- trois Vector et un Vector(0,0,1) reconstruit alors que c'est une constante --
-- vingt fois par seconde et par dome.
local AR2_CULL_MUL = 6        -- portee utile, en multiples du rayon du dome
local AR2_UP       = Vector(0, 0, 1)   -- normal constante, jamais reallouee
local ar2Effect    = nil               -- EffectData reutilise, cree au premier pulse
local ar2Pos       = Vector()          -- position de tir, reecrite a chaque pulse

hook.Add("Think", "CoralShield_AR2Pulses", function()
    if not CV_FX_CORE:GetBool() then return end

    local level = QUALITY.level
    if level >= Q_MAX_LEVEL then return end

    -- Niveau reduit : moitie moins de pulses. L'effet reste lisible, son cout
    -- est divise par deux.
    local interval = (level > 0) and (CORAL_AR2_INTERVAL * 2) or CORAL_AR2_INTERVAL

    local now = CurTime()
    local eye = EyePos()

    for ent in pairs(CORAL_SHIELD_REGISTRY) do
        if not IsValid(ent) then
            CORAL_SHIELD_REGISTRY[ent] = nil
        elseif not ent:IsDormant()
           and ent.GetShieldState and ent:GetShieldState() == ent.STATE_ACTIVE
           and (ent.ar2NextPulse or 0) <= now then

            local radius = ent.SHIELD_RADIUS
            local cull   = radius * AR2_CULL_MUL
            local center = ent:GetPos()

            if eye:DistToSqr(center) < cull * cull then
                -- Generateur en mouvement : on saute le pulse. Les particules
                -- AR2 restent figees dans le monde et laisseraient une trainee
                -- derriere un vehicule.
                local prev = ent.ar2LastPos
                ent.ar2LastPos = center
                if not prev or center:DistToSqr(prev) <= CORAL_AR2_MOVE_TOL_SQR then
                    ar2Effect = ar2Effect or EffectData()

                    -- En mode reacteur, la colonne part de la lentille et non de
                    -- la base : l'emetteur est plus haut que celui du jetable.
                    local zOff = ent:IsReactorMode() and CORAL_AR2_Z_REACTOR or CORAL_AR2_Z
                    ar2Pos.x = center.x
                    ar2Pos.y = center.y
                    ar2Pos.z = center.z + zOff

                    ar2Effect:SetOrigin(ar2Pos)
                    ar2Effect:SetNormal(AR2_UP)
                    ar2Effect:SetRadius(CORAL_AR2_SCALE * 4)
                    util.Effect("AR2Explosion", ar2Effect)
                end
            else
                -- Hors de portee : on note quand meme la position, sinon le
                -- premier pulse au retour croirait a un deplacement brutal et
                -- serait saute.
                ent.ar2LastPos = center
            end

            -- L'echeance avance depuis la PRECEDENTE, pas depuis maintenant :
            -- `now + interval` ferait deriver la cadence des que le framerate
            -- n'est pas un multiple de l'intervalle. A 30 fps, l'ecart reel
            -- passait de 0,05 a 0,067 s, soit 15 pulses par seconde au lieu de
            -- 20 -- une perte de densite invisible dans le code et bien reelle
            -- a l'ecran, sur les machines justement les plus modestes.
            -- Le math.max empeche le rattrapage en rafale apres un gel : on
            -- reprend la grille au present plutot que de rejouer le retard.
            ent.ar2NextPulse = math.max(now, (ent.ar2NextPulse or 0) + interval)
        end
    end
end)

-- ============================================================
-- LUMIERES DYNAMIQUES DES DOMES
-- ============================================================
-- Une DynamicLight centrale par dome, allumee pour les N domes les PLUS PROCHES
-- du joueur seulement. Trois garde-fous, aucun n'existait :
--
--   1. Plafond (hexashield_max_lights). Source gere mal beaucoup de lumieres
--      dynamiques simultanees, et au-dela de quelques sources qui se recouvrent
--      l'oeil ne distingue plus laquelle vient d'ou.
--   2. Distance. Au-dela de LIGHT_CULL_MUL fois son rayon, un dome n'eclaire
--      plus rien de perceptible. Le seuil suit le rayon : un grand dome porte
--      plus loin, ce qui compte depuis que le rayon est reglable.
--   3. Qualite. Le plafond diminue avec QUALITY.level et tombe a zero en
--      minimal, ou le brief demande que les couts continus cessent vraiment.
--
-- Ce hook tourne a CHAQUE FRAME chez chaque joueur : il ne doit rien allouer.
-- Les positions et le classement des candidats reutilisent des tables creees
-- une seule fois, et le Vector de position est pris dans un pool -- un par
-- emplacement de lumiere, jamais partage entre deux lumieres vivantes.
local CV_MAX_LIGHTS = CreateClientConVar("hexashield_max_lights", "4", true, false,
    "How many shield domes may cast a dynamic light at once. 0 disables them.", 0, 16)

local LIGHT_CULL_MUL = 8      -- portee utile, en multiples du rayon du dome

-- Buffers reutilises d'une frame a l'autre. Tables paralleles plutot qu'une
-- table de paires : une paire par dome et par frame serait exactement le genre
-- d'allocation que ce hook doit eviter.
local litEnts, litDists, litPos = {}, {}, {}

hook.Add("Think", "CoralShield_DynamicLight", function()
    if LIGHT_BRIGHTNESS <= 0 then return end

    -- Budget du moment. Niveau 0 = plafond entier, 1 = moitie, 2 = aucune.
    local budget = CV_MAX_LIGHTS:GetInt()

    -- Sortie immediate quand le joueur a coupe les lumieres, AVANT le plancher
    -- de la qualite reduite : sans cela, max(1, 0) en rallumerait une chez
    -- quelqu'un qui a explicitement demande zero.
    if budget <= 0 then return end

    local level = QUALITY.level
    if level >= Q_MAX_LEVEL then
        return
    elseif level > 0 then
        budget = math.max(1, math.floor(budget / 2))
    end

    local eye   = EyePos()
    local found = 0

    for ent in pairs(CORAL_SHIELD_REGISTRY) do
        if not IsValid(ent) then
            -- Nettoyage defensif : une entite peut devenir NULL sans passer par
            -- OnRemove. Retirer une cle pendant un pairs est autorise en Lua.
            CORAL_SHIELD_REGISTRY[ent] = nil
        elseif ent.GetShieldState and ent:GetShieldState() == ent.STATE_ACTIVE then
            -- Lumieres uniquement pendant l'etat ACTIVE : pendant le DYING, le
            -- bouclier est mort et son eclairage s'eteint avec lui.
            local radius = ent.SHIELD_RADIUS
            local cull   = radius * LIGHT_CULL_MUL
            local d      = eye:DistToSqr(ent:GetPos())

            -- Le classement n'accepte que s'il reste de la place, ou si ce dome
            -- est plus proche que le dernier retenu. Sans cette garde, un dome
            -- plus lointain que tous les autres evincait quand meme le dernier
            -- du classement en s'ecrivant a sa place.
            if d < cull * cull and (found < budget or d < litDists[budget]) then
                -- Insertion triee dans un classement borne au budget. Avec une
                -- poignee de domes, cela coute moins qu'un tri complet et
                -- n'alloue rien.
                local slot = math.min(found + 1, budget)
                while slot > 1 and litDists[slot - 1] > d do
                    litEnts[slot], litDists[slot] = litEnts[slot - 1], litDists[slot - 1]
                    slot = slot - 1
                end
                litEnts[slot], litDists[slot] = ent, d
                if found < budget then found = found + 1 end
            end
        end
    end

    local now = CurTime()
    for i = 1, found do
        local ent = litEnts[i]
        local dl  = DynamicLight(ent:EntIndex())
        if dl then
            local center = ent:GetPos()
            -- Un Vector par emplacement, cree une fois puis reecrit. Deux
            -- lumieres vivantes n'en partagent jamais un : si GMod conservait
            -- la reference au lieu de copier, elles se retrouveraient au meme
            -- endroit.
            local pos = litPos[i]
            if not pos then
                pos = Vector()
                litPos[i] = pos
            end
            pos.x = center.x
            pos.y = center.y
            pos.z = center.z + ent.SHIELD_RADIUS * 0.4

            -- IMPORTANT : les champs DynamicLight sont en MINUSCULES
            -- (pos, r, g, b, brightness, size, decay, dietime, style).
            -- En majuscules ils sont ignores -> lumiere non configuree.
            dl.pos = pos
            dl.r = 255
            dl.g = 150
            dl.b = 60
            dl.brightness = LIGHT_BRIGHTNESS * math.max(0.35, ent:GetShieldHP() / ent:GetShieldCapacityValue())
            dl.size = ent.SHIELD_RADIUS * LIGHT_RADIUS_MUL
            dl.decay = 1000
            dl.dietime = now + 0.1
            dl.style = 0
        end
    end
    -- Les buffers ne sont pas vides entre deux frames, et c'est voulu : les
    -- entrees au-dela de `found` ne sont jamais lues -- l'insertion ne compare
    -- que des cases ecrites pendant la frame en cours -- et les remettre a nil
    -- ne ferait que du travail pour rien a chaque image.
end)
]================]

