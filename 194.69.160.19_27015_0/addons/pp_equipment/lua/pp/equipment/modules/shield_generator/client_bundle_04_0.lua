-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/client_bundle_04.lua
return [================[-- ============================================================
-- ENT:Draw : rend UNIQUEMENT le modèle (grenade, opaque).
-- ============================================================
-- Le rendu du shield (translucide/additif) est délibérément placé dans
-- ENT:DrawTranslucent, PAS ici. Raison : un rendu additif exécuté dans la passe
-- opaque est ré-capturé par la passe de projection de la lampe torche (projected
-- texture), qui le re-projette décalé et agrandi → bug du "dôme fantôme".
-- En le mettant dans la passe translucide, la lampe torche ne le ré-rend plus.
function ENT:Draw()
    self:DrawShadow(false)
    -- Le reacteur fournit son propre modele : on ne superpose pas le petit
    -- emetteur a l'interieur.
    if CORAL_HEXA_CORE and CORAL_HEXA_CORE.DrawEntity and not self:IsReactorMode() then
        CORAL_HEXA_CORE.DrawEntity(self)
    end
end

-- ============================================================
-- ENT:DrawTranslucent : rendu du shield (fill, arêtes, plasma, impacts, etc.)
-- ============================================================
-- GRAIN DE POINTS sur la coque : une TEXTURE de petits points reguliers
-- (materials/coral_shield/dome_dots) plaquee sur la coque via une projection
-- TRIPLANAIRE (UV en coordonnees monde -> trame reguliere, taille constante sur
-- toute la sphere, facon perforation de plafond). Maillage UV bati UNE fois.
-- Reglages : DOTS.TILE (densite), DOTS.ALPHA (opacite), DOTS.DARK (teinte).
-- ============================================================
local DOT_MAT = Material("coral_shield/dome_dots")
local DOTS = {
    TILE  = 30,    -- unites monde par tuile de texture (PETIT = trame plus fine/dense)
    LIFT  = 0.5,   -- leger decollement vers l'exterieur (anti z-fighting)
    ALPHA = 0.85,  -- opacite globale du grain (0..1)
    DARK  = 1.0,   -- modulation de couleur (1 = texture telle quelle ; <1 = plus sombre)
    INSET = 0.97,  -- retrait des points vers le bord du panneau (1 = bord a bord ;
                   -- plus PETIT = marge propre plus large pres des aretes)
}

function ENT:BuildDotGeo()
    -- Points sur tout le panneau SAUF dans les petits triangles : pour chaque tuile
    -- on remplit l'ANNEAU entre sa cellule (avant shrink) et la tuile, plus un
    -- ANNEAU EXTERIEUR (frontiere mosaique -> bord du panneau) pour garder les
    -- points jusque pres des aretes dorees. Les tuiles restent vides (fenetres).
    if self.dotGeo then return end
    if not self.panels then return end
    local tile, lift = DOTS.TILE, DOTS.LIFT
    local invShrink = 1 / MOSAIC.SHRINK
    local margin, inset = MOSAIC.MARGIN, DOTS.INSET
    local geo = {}
    for pi, p in ipairs(self.panels) do
        local v1, v2, v3 = p.v1, p.v2, p.v3
        local nrm = (v2 - v1):Cross(v3 - v1); nrm:Normalize()
        local mid = (v1 + v2 + v3) * (1 / 3)
        if nrm:Dot(mid) < 0 then nrm = nrm * -1 end
        local tang = (v2 - v1); tang:Normalize()
        local bito = nrm:Cross(tang); bito:Normalize()
        local o = nrm * lift
        local function mk(pp)
            local lp = pp + o
            local dv = lp - mid
            return { lp, dv:Dot(tang) / tile, dv:Dot(bito) / tile }
        end
        local tris = {}
        for _, sub in ipairs(p.subTris) do
            local a2, b2, c2 = sub[1], sub[2], sub[3]
            local m = (a2 + b2 + c2) * (1 / 3)
            local A = mk(m + (a2 - m) * invShrink); local A2 = mk(a2)
            local B = mk(m + (b2 - m) * invShrink); local B2 = mk(b2)
            local C = mk(m + (c2 - m) * invShrink); local C2 = mk(c2)
            tris[#tris + 1] = { A, B, B2 }; tris[#tris + 1] = { A, B2, A2 }
            tris[#tris + 1] = { B, C, C2 }; tris[#tris + 1] = { B, C2, B2 }
            tris[#tris + 1] = { C, A, A2 }; tris[#tris + 1] = { C, A2, C2 }
        end
        local s1 = mk(mid + (v1 - mid) * margin); local e1 = mk(mid + (v1 - mid) * inset)
        local s2 = mk(mid + (v2 - mid) * margin); local e2 = mk(mid + (v2 - mid) * inset)
        local s3 = mk(mid + (v3 - mid) * margin); local e3 = mk(mid + (v3 - mid) * inset)
        tris[#tris + 1] = { e1, e2, s2 }; tris[#tris + 1] = { e1, s2, s1 }
        tris[#tris + 1] = { e2, e3, s3 }; tris[#tris + 1] = { e2, s3, s2 }
        tris[#tris + 1] = { e3, e1, s1 }; tris[#tris + 1] = { e3, s1, s3 }
        geo[pi] = tris
    end
    self.dotGeo = geo
end

-- ============================================================
-- GRAIN DU DOME EN GEOMETRIE MISE EN CACHE
-- ============================================================
-- 80 panneaux de 12 triangles, soit 2880 sommets et 11520 traversees Lua/C++
-- par image, pour une geometrie identique a celle de l'image precedente.
-- Mesure : 1.02 -> 0.026 ms par image.
local CV_DOTS_IMESH = CreateClientConVar("hexashield_dots_imesh", "1", true, false,
    "Dessine le grain du dome depuis une geometrie en cache au lieu de la reconstruire a chaque image.")

-- Construit une seule fois la geometrie du grain sous forme d'IMesh. Elle
-- reste cote carte graphique et se dessine ensuite en un appel.
-- L'IMesh fige l'alpha a 255 et ignore l'offset des panneaux : il n'est donc
-- valable que dans le cas nominal, verifie par DotsAreNominal.
function ENT:BuildDotIMesh()
    if self.dotMesh then return self.dotMesh end
    self:BuildDotGeo()

    local geo, panels = self.dotGeo, self.panels
    if not geo or not panels then return nil end

    local m = Mesh()
    mesh.Begin(m, MATERIAL_TRIANGLES, #panels * (MOSAIC_SUBS * 6 + 6))
    for pi = 1, #panels do
        local tris = geo[pi]
        if tris then
            for k = 1, #tris do
                local tr = tris[k]
                local g1, g2, g3 = tr[1], tr[2], tr[3]
                mesh.Color(255, 255, 255, 255); mesh.Position(g1[1]); mesh.TexCoord(0, g1[2], g1[3]); mesh.AdvanceVertex()
                mesh.Color(255, 255, 255, 255); mesh.Position(g2[1]); mesh.TexCoord(0, g2[2], g2[3]); mesh.AdvanceVertex()
                mesh.Color(255, 255, 255, 255); mesh.Position(g3[1]); mesh.TexCoord(0, g3[2], g3[3]); mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()

    self.dotMesh = m
    return m
end

-- L'alpha du grain suit la visibilite de chaque panneau et sa position leur
-- offset. Ces deux valeurs ne bougent QUE pendant le deploiement, la
-- disparition et les impacts ; le reste du temps l'IMesh convient.
-- Quatre-vingts comparaisons par image, contre 11520 appels evites.
function ENT:DotsAreNominal()
    local panels = self.panels
    if not panels then return false end

    for pi = 1, #panels do
        local p = panels[pi]
        if not p then return false end
        if not p.isVisibleNow then return false end
        -- 0.999 et non 1 : au-dela, l'alpha arrondi vaut 254 ou 255, soit un
        -- ecart de 1/255 sur un grain deja module a 0.85. Invisible.
        if (p.visFactor or 0) < 0.999 then return false end
        local off = p.offset
        if off and off:LengthSqr() > 0.0001 then return false end
    end

    return true
end

function ENT:DrawDomeDots(origin, now, ratio)
    self:BuildDotGeo()
    local geo = self.dotGeo
    if not geo then return end
    local panels = self.panels
    local perPanel = MOSAIC_SUBS * 6 + 6   -- anneaux des tuiles + anneau exterieur
    render.SetMaterial(DOT_MAT)
    render.SetColorModulation(DOTS.DARK, DOTS.DARK, DOTS.DARK)
    render.SetBlend(DOTS.ALPHA * (self.PPShieldVisibility or .4))
    local mtx = Matrix()
    mtx:SetTranslation(origin)
    cam.PushModelMatrix(mtx)
    -- Chemin rapide : geometrie deja cote carte graphique, un seul appel de
    -- dessin au lieu de la reconstruire sommet par sommet.
    local cached = CV_DOTS_IMESH:GetBool() and self:DotsAreNominal()
                   and self:BuildDotIMesh() or nil
    if cached then
        cached:Draw()
    else

    -- Points partout SAUF dans les petits triangles, alpha = VISIBILITE du panneau
    -- (apparition au deploiement, disparition a l'impact, suit p.offset).
    mesh.Begin(MATERIAL_TRIANGLES, #panels * perPanel)
    for pi = 1, #panels do
        local p = panels[pi]
        local tris = geo[pi]
        local vis = 0
        if p and p.isVisibleNow then vis = p.visFactor or 0 end
        if vis > 0.003 and tris then
            local va = math.min(255, vis * 255)
            local off = p.offset or vector_origin
            for k = 1, #tris do
                local tr = tris[k]
                local g1, g2, g3 = tr[1], tr[2], tr[3]
                mesh.Color(255, 255, 255, va); mesh.Position(g1[1] + off); mesh.TexCoord(0, g1[2], g1[3]); mesh.AdvanceVertex()
                mesh.Color(255, 255, 255, va); mesh.Position(g2[1] + off); mesh.TexCoord(0, g2[2], g2[3]); mesh.AdvanceVertex()
                mesh.Color(255, 255, 255, va); mesh.Position(g3[1] + off); mesh.TexCoord(0, g3[2], g3[3]); mesh.AdvanceVertex()
            end
        else
            for _ = 1, perPanel * 3 do
                mesh.Color(0, 0, 0, 0); mesh.Position(vector_origin); mesh.TexCoord(0, 0, 0); mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
    end

    cam.PopModelMatrix()
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
end

-- Positions de la mosaique, precalculees une fois (0.756 -> 0.242 ms/image).
-- Elles ne changent jamais hors destruction du dome, alors que le code les
-- reconstruisait a chaque image : environ 2000 Vector alloues pour retrouver
-- les memes valeurs. Meme principe que BuildDotGeo pour le grain.
--
-- Ne PAS tenter d'aller jusqu'a l'IMesh : chaque panneau a sa propre graine de
-- fremissement (p.fadeOffset), donc jamais la meme couleur qu'un autre, et un
-- IMesh fige les couleurs de sommet. Les couleurs restent calculees par
-- panneau ici, le fremissement est intact.
--
-- Repere LOCAL, sans origin ni offset : ils s'annulent dans les differences
-- (b - a, e2 - e1), donc normales et perpendiculaires sont inchangees. La
-- translation est reprise par la matrice a l'affichage.
function ENT:BuildMosaicGeo()
    if self.mosGeo then return self.mosGeo end

    local panels, lineHW = self.panels, self.mosLineHW
    if not panels or not lineHW then return nil end

    local geo = {}
    for pi, p in ipairs(panels) do
        local verts = {}
        for _, tri in ipairs(p.subTris) do
            local a, b, c = tri[1], tri[2], tri[3]
            local nrm = (b - a):Cross(c - a)
            if nrm:LengthSqr() > 0 then nrm:Normalize() end
            local e1, e2
            for edge = 1, 3 do
                if edge == 1 then e1, e2 = a, b
                elseif edge == 2 then e1, e2 = b, c
                else e1, e2 = c, a end
                local dir = e2 - e1; dir:Normalize()
                local perp = nrm:Cross(dir)
                if perp:LengthSqr() > 0 then perp:Normalize() end
                perp = perp * lineHW
                -- Quatre coins pour six sommets : les deux triangles du quad
                -- partagent deux coins, on partage donc les references.
                local c1, c2 = e1 - perp, e1 + perp
                local c3, c4 = e2 + perp, e2 - perp
                verts[#verts + 1] = c1
                verts[#verts + 1] = c2
                verts[#verts + 1] = c3
                verts[#verts + 1] = c1
                verts[#verts + 1] = c3
                verts[#verts + 1] = c4
            end
        end
        geo[pi] = verts
    end

    self.mosGeo = geo
    return geo
end

function ENT:DrawTranslucent()
    local state = self:GetShieldState()
    if state ~= self.STATE_ACTIVE and state ~= self.STATE_DYING then return end

    local now = CurTime()
    local hp = self:GetShieldHP()
    local ratio = hp / self:GetShieldCapacityValue()
    local origin = self:GetPos()
    self.PPShieldVisibility = PPShieldVisual and PPShieldVisual.Visibility(self, origin + Vector(0,0,48)) or .4

    -- Point d'emission des effets centraux. Sur la Palissade, l'origine du dome
    -- tombe dans le corps de l'appareil : les filaments et les particules en
    -- sortaient comme d'un capot. On les remonte a la lentille. Constante lue
    -- sur self, jamais en variable de fichier : cette fonction est pleine.
    local fxOrigin = origin
    if self:IsReactorMode() then
        fxOrigin = origin + Vector(0, 0, self.REACTOR_FX_Z)
    end

    -- Decoupage en sections pour le profileur : une seule variable locale, que
    -- HexaCoreProfLap fait avancer de section en section.
    local tSec = HexaCoreProfRunning and SysTime()

    -- PASSE DE RENDU SECONDAIRE (reflet et refraction de l'eau, camera, ecran).
    -- Source rejoue toute la scene dans une texture pour chacune : ce dome etait
    -- donc dessine deux a trois fois par image des qu'une etendue d'eau entrait
    -- dans le champ. Pire, les particules etant EMISES ici, il en naissait autant
    -- de fois -- le rendu n'etait pas seulement lent, il etait faux.
    -- Dans ces passes on ne garde que la coque : panneaux, aretes et mosaique.
    -- Le reflet montre donc bien un dome, sans son interface ni ses effets.
    -- Teste via le global render, donc sans nouvelle variable de fichier : cette
    -- fonction est a 60/60 upvalues.
    local inRT = render.GetRenderTarget() ~= nil

    -- (Grain de points : desormais une texture plaquee, rendue plus bas APRES
    -- les panneaux du dome -- voir self:DrawDomeDots, frontiere PASS #2b -> #3.)

    -- ============================================================
    -- DÉTECTION DU PASSAGE EN ÉTAT DYING : initialisation de l'anim de mort
    -- ============================================================
    -- Au premier frame où on voit le shield en DYING, on calcule :
    --   - Pour chaque panneau : une direction d'éjection radiale (avec bruit)
    --     et une vitesse aléatoire entre DEATH.EJECT_SPEED_MIN/MAX
    --   - Un burst de particules au centre (explosion)
    local batteryDeath = self:GetDiedFromBattery()
    if state == self.STATE_DYING and not self.deathInitialized then
        self.deathInitialized = true
        self.deathStartTime   = now

        -- Explosion réservée à la mort par TIRS (éjection radiale + burst de
        -- particules). Mort par BATTERIE : aucune éjection — les panneaux se
        -- désintègrent sur place de haut en bas (géré plus bas, dans la boucle).
        if not batteryDeath then
            for _, p in ipairs(self.panels) do
                local radialDir = p.center:GetNormalized()
                local noise = Vector(
                    math.Rand(-DEATH.DIR_NOISE, DEATH.DIR_NOISE),
                    math.Rand(-DEATH.DIR_NOISE, DEATH.DIR_NOISE),
                    math.Rand(-DEATH.DIR_NOISE, DEATH.DIR_NOISE)
                )
                p.dyingDir   = (radialDir + noise):GetNormalized()
                p.dyingSpeed = math.Rand(DEATH.EJECT_SPEED_MIN, DEATH.EJECT_SPEED_MAX)
            end

            -- Burst de particules : explosion centrale qui s'éparpille
            if self.particleEmitter then
                for _ = 1, DEATH.PARTICLE_COUNT do
                    local pp = self.particleEmitter:Add("coral_shield/particle_glow", fxOrigin)
                    if pp then
                        local dir = VectorRand():GetNormalized()
                        pp:SetVelocity(dir * math.Rand(80, 200))
                        pp:SetDieTime(0.7)
                        pp:SetStartSize(math.Rand(4, 8))
                        pp:SetEndSize(0)
                        pp:SetColor(255, 185, 110)  -- couleur palette
                        pp:SetStartAlpha(220)
                        pp:SetEndAlpha(0)
                        pp:SetGravity(Vector(0, 0, -50))
                        pp:SetAirResistance(20)
                    end
                end
            end
        end
    end

    -- Progression de l'animation de mort (0 = vivant, 1 = mort)
    -- deathAlphaMul est appliqué sur tous les rendus pendant le DYING
    local deathProgress = 0
    local deathAlphaMul = 1
    if state == self.STATE_DYING and self.deathStartTime then
        deathProgress = math.min(1, (now - self.deathStartTime) / DEATH.ANIM_DURATION)
        deathAlphaMul = 1 - deathProgress
    end
    -- Mort en cours par batterie → désintégration de haut en bas (sinon explosion)
    local dyingBattery = (state == self.STATE_DYING and batteryDeath)

    -- Delta time pour la décroissance du stress
    local dt = now - (self.lastThinkTime or now)
    self.lastThinkTime = now

    -- Progression de l'animation de déploiement
    local deployProgress = self:GetDeployProgress(now)
    local isDeploying = deployProgress < 1

    if CORAL_HEXA_CORE and CORAL_HEXA_CORE.DrawActivationGlow and not self:IsReactorMode() then
        CORAL_HEXA_CORE.DrawActivationGlow(self, math.Clamp(deployProgress / 0.22, 0, 1))
    end

    -- Pulse de respiration (commun à toutes les passes).
    -- Période qui s'allonge quand la batterie baisse : un cœur qui ralentit.
    -- ratio=1 → période 2.5s | ratio=0.2 → période 5s
    local effectivePulsePeriod = BREATH.PERIOD * (1 + (1 - ratio) * 1.0)
    local pulse = 0.5 + 0.5 * math.sin(now * (2 * math.pi / effectivePulsePeriod))

    -- Couleur de base + pulse sur alpha
    local br, bg, bb, ba = self:GetBaseColor(ratio)
    if ratio > THR.PALE then
        ba = ba + (pulse * 2 - 1) * BREATH.ALPHA_AMP
    end

    -- ========================================
    -- HOLOGRAMME : instabilité de projection énergétique
    -- ========================================
    -- Multiplicateur appliqué à l'alpha de base. MULTIPLICATIF (jamais > base),
    -- donc aucune saturation blanche possible.
    --   1. Flicker rapide irrégulier
    --   2. Dropout occasionnel (la projection "saute")
    --   3. Respiration lente
    local holoFlicker = HOLO.FLICKER_MIN
                      + (1 - HOLO.FLICKER_MIN) * PseudoRand(math.floor(now * HOLO.FLICKER_SPEED) + self:EntIndex())
    if PseudoRand(math.floor(now * HOLO.DROPOUT_SPEED) + self:EntIndex() * 7) > HOLO.DROPOUT_THR then
        holoFlicker = holoFlicker * HOLO.DROPOUT_MUL
    end
    local holoBreathe = 1 + HOLO.BREATHE_AMP * math.sin(now * (2 * math.pi / HOLO.BREATHE_PERIOD))
    local holoMul = holoFlicker * holoBreathe
    ba = ba * holoMul

    -- ========================================
    -- FALLBACK STRESS GLOBAL : si HP < THR.CRIT,
    -- on ajoute du stress à tous les panneaux pour
    -- signaler que la fin approche.
    -- ========================================
    local globalStressBoost = 0
    if ratio < THR.CRIT then
        globalStressBoost = (1 - ratio / THR.CRIT) * STRESS.GLOBAL_FALLBACK_MAX
    end

    -- ========================================
    -- AVARIE : ouverture de trous quand la batterie est basse
    -- ========================================
    -- PseudoRand (pas math.random) pour ne pas toucher au RNG du jeu.
    if ratio < BREACH.THR and state == self.STATE_ACTIVE then
        local crit = 1 - ratio / BREACH.THR
        local openCount = 0
        for _, pp in ipairs(self.panels) do
            if pp.breachEnd and pp.breachEnd > now then openCount = openCount + 1 end
        end
        local maxOpen = math.max(1, math.floor(BREACH.MAX_OPEN * crit + 0.5))
        self.nextBreach = self.nextBreach or 0
        if now >= self.nextBreach and openCount < maxOpen then
            self.breachSeed = (self.breachSeed or 0) + 1
            local sd = self.breachSeed
            local n  = #self.panels
            local i1 = (math.floor(PseudoRand(sd * 7.3) * n) % n) + 1
            local i2 = (math.floor(PseudoRand(sd * 13.7 + 5) * n) % n) + 1
            local cand  = self.panels[i1]
            local other = self.panels[i2]
            if PseudoRand(sd * 3.1 + 2) < BREACH.STRESS_BIAS
               and (other.stress or 0) > (cand.stress or 0) then
                cand = other
            end
            if not (cand.breachEnd and cand.breachEnd > now) then
                cand.breachStart = now
                cand.breachEnd   = now + BREACH.OPEN_DUR + BREACH.REPAIR_DUR
                -- [Option A] Une alerte se pose sur la breche, le temps qu'elle s'ouvre et se repare.
                cand.warningEnd  = cand.breachEnd
                cand.warningSeed = math.floor(PseudoRand(sd * 19.1 + 7) * 10000)
            end
            self.nextBreach = now + Lerp(crit, BREACH.INTERVAL_MAX, BREACH.INTERVAL_MIN)
        end
    end

    -- ========================================
    -- BOUCLE DE MISE À JOUR DE L'ÉTAT PAR PANNEAU
    -- ========================================
    -- On calcule pour chaque panneau : visibilité, intensité, etc.
    -- On stocke ces résultats dans p.renderColor pour les réutiliser dans
    -- les passes fill et edges (évite de recalculer 2x).
    -- Effets de champ : fremissement, contour Fresnel, onde de choc a l'impact,
    -- surcharge colonne. Tout via self.fieldFX (route par self : limite upvalues).
    local FX = self.fieldFX
    local eyePos = EyePos()
    local imps = self.impacts
    local nImp = imps and #imps or 0
    local pulseZF = self.fxCV.halo:GetBool() and self:GetPulseFrontZ(now) or nil
    local shimAmp = FX.SHIMMER_AMP
    local shimSpd = FX.SHIMMER_SPEED
    local shimKX, shimKY, shimKZ = FX.SHIMMER_KX, FX.SHIMMER_KY, FX.SHIMMER_KZ
    local rimInt, rimPow = FX.RIM_INTENSITY, FX.RIM_POWER
    local rimR, rimG, rimB = FX.RIM_R, FX.RIM_G, FX.RIM_B
    local colSurge = 0
    if nImp > 0 then
        for ii = 1, nImp do
            local age = now - imps[ii].time
            if age >= 0 and age < FX.SURGE_LIFE then
                local f = 1 - age / FX.SURGE_LIFE
                if f > colSurge then colSurge = f end
            end
        end
    end
    local sg = colSurge * FX.SURGE_BOOST

    for _, p in ipairs(self.panels) do
        -- Décroissance du stress local
        if p.stress > 0 then
            p.stress = math.max(0, p.stress - STRESS.DECAY_PER_S * dt)
        end
        -- Chauffe visuelle (rouge) : monte lentement vers le stress courant,
        -- puis refroidit lentement quand le feu cesse (inertie thermique).
        p.heat = p.heat or 0
        if p.stress > p.heat then
            p.heat = math.min(p.stress, p.heat + STRESS.HEAT_RISE_PER_S * dt)
        else
            p.heat = math.max(0, p.heat - STRESS.HEAT_DECAY_PER_S * dt)
        end
        -- Stress effectif : max entre local et fallback global
        local effStress = math.max(p.stress, globalStressBoost)
        -- Chauffe effective (pour le rouge) : idem mais sur le heat inertiel
        local effHeat = math.max(p.heat, globalStressBoost)

        -- Animation de déploiement
        local deployAlpha, deployFlash = 1, 0
        if isDeploying then
            deployAlpha, deployFlash = GetPanelDeployState(p.heightNorm, deployProgress)
        end

        -- Désintégration "batterie" : balayage de haut en bas (déploiement inversé).
        -- On réutilise deployFlash (=0 hors déploiement) pour piloter le flash blanc
        -- de chaque panneau au moment où il se désintègre.
        local disintAlpha = 1
        if dyingBattery then
            disintAlpha, deployFlash = GetPanelDisintegrateState(p.heightNorm, deathProgress)
        end

        -- Halo d'origine : la coque s'illumine au passage du front qui descend
        -- (apres la montee de l'eclat sur la colonne). Canal flash blanc.
        if pulseZF then
            local dzF = math.abs(p.center.z - pulseZF)
            if dzF < PULSE.GLOW_BAND then
                deployFlash = math.max(deployFlash,
                    PULSE.GLOW_BOOST * (1 - dzF / PULSE.GLOW_BAND))
            end
        end

        -- ========================================
        -- FADE PROGRESSIF lié au stress
        -- ========================================
        -- Le panneau oscille doucement entre opacité pleine et atténuée.
        -- L'amplitude de l'oscillation est proportionnelle au stress :
        --   stress 0   → pas d'oscillation
        --   stress 0.5 → ~25% d'atténuation au point bas du cycle
        --   stress 1.0 → ~50% d'atténuation au point bas du cycle
        -- Fréquence très lente (≈0.15-0.4 Hz) pour donner une "respiration"
        -- plutôt qu'un scintillement.
        -- Chaque panneau a son propre p.fadeOffset → désynchronisation organique.
        local fadeMul = 1
        if effStress > 0.01 then
            local fadeFreq = 1 + effStress * 1.5  -- 1..2.5 rad/s (~0.15-0.4 Hz)
            local fadeOsc  = math.sin(now * fadeFreq + p.fadeOffset) * 0.5 + 0.5  -- 0..1
            local fadeAmp  = effStress * 0.5      -- 50% max d'atténuation
            fadeMul = 1 - fadeAmp * (1 - fadeOsc)
        end

        -- Avarie : instabilite puis reparation. breachMul vacille pendant l'instabilite,
        -- puis remonte 0->1 pendant la reparation ; reutilise le flash blanc.
        local breachMul = 1
        local breachFlicker = 1
        if p.breachEnd and p.breachEnd > now then
            local bsince = now - p.breachStart
            if bsince < BREACH.OPEN_DUR then
                -- Instabilite violente (au lieu d'un trou) : l'opacite vacille
                -- fort et de facon erratique, avec de breves quasi-coupures.
                local fz = math.floor(now * BREACH.UNSTABLE_HZ) + (p.fxSeed or 0)
                breachMul = BREACH.UNSTABLE_MIN
                          + (1 - BREACH.UNSTABLE_MIN) * PseudoRand(fz)
                if PseudoRand(fz * 1.7 + 3) < BREACH.UNSTABLE_DROP then
                    breachMul = breachMul * 0.12
                end
            else
                breachMul = math.min(1, (bsince - BREACH.OPEN_DUR) / BREACH.REPAIR_DUR)
                deployFlash = math.max(deployFlash, (1 - breachMul) * DEPLOY.FLASH_INTENSITY)
                breachFlicker = RepairFlicker(now, p.fxSeed)
            end
        end

        -- Calcul de la couleur finale du panneau
        local r, g, b, a = br, bg, bb, ba

        -- ROUGE PROGRESSIF ("zone qui chauffe") : piloté par effHeat, qui monte
        -- lentement sous le feu et refroidit lentement → le panneau met du temps
        -- à rougir et reste rouge longtemps après les tirs.
        if effHeat > 0.01 then
            local heat = math.min(1, effHeat)
            r = Lerp(heat, r, FLASH.COL_ATTACKED.r)
            g = Lerp(heat, g, FLASH.COL_ATTACKED.g)
            b = Lerp(heat, b, FLASH.COL_ATTACKED.b)
        end

        -- Flash d'impact (touché par un projectile)
        if p.flashEnd > now then
            local progress = (p.flashEnd - now) / FLASH.DURATION
            local intensity = p.flashIntensity * progress
            r = Lerp(intensity, r, FLASH.COLOR.r)
            g = Lerp(intensity, g, FLASH.COLOR.g)
            b = Lerp(intensity, b, FLASH.COLOR.b)
            a = Lerp(intensity, a, 220)
        end

        -- Flash blanc d'apparition (déploiement)
        if deployFlash > 0 then
            r = Lerp(deployFlash, r, 255)
            g = Lerp(deployFlash, g, 255)
            b = Lerp(deployFlash, b, 255)
            a = Lerp(deployFlash, a, 200)
        end

        -- Fremissement de surface (caustique) : la brillance rampe sur la coque.
        local sh = 1 + shimAmp * math.sin(now * shimSpd
            + p.center.x * shimKX + p.center.y * shimKY + p.center.z * shimKZ)
        r = r * sh; g = g * sh; b = b * sh
        -- Contour Fresnel : facettes au bord du dome (normale ~ perpendiculaire a
        -- la vue) brillent vers la couleur de lisere.
        local cn = p.centerNorm
        if not cn then cn = p.center:GetNormalized(); p.centerNorm = cn end
        local vdx, vdy, vdz = (origin.x + p.center.x) - eyePos.x, (origin.y + p.center.y) - eyePos.y, (origin.z + p.center.z) - eyePos.z
        local vlen = math.sqrt(vdx * vdx + vdy * vdy + vdz * vdz)
        if vlen > 0.001 then
            local dotvn = math.abs((vdx * cn.x + vdy * cn.y + vdz * cn.z) / vlen)
            local rim = 1 - dotvn
            if rim > 0 then
                rim = (rim ^ rimPow) * rimInt
                r = Lerp(rim, r, rimR); g = Lerp(rim, g, rimG); b = Lerp(rim, b, rimB)
            end
        end
        if r > 255 then r = 255 end
        if g > 255 then g = 255 end
        if b > 255 then b = 255 end

        -- Application de l'alpha de déploiement (fade-in)
        a = a * deployAlpha * fadeMul * breachMul * breachFlicker * self.PPShieldVisibility

        -- Application de l'alpha de mort :
        --   batterie → balayage par panneau (désintégration de haut en bas)
        --   tirs     → fondu global uniforme (l'explosion gère le mouvement)
        if dyingBattery then
            a = a * disintAlpha
        else
            a = a * deathAlphaMul
        end

        -- Facteur de VISIBILITE du panneau (deploiement / breach / mort), sans son
        -- alpha de base ni le bruit CRT. Le grain de points l'utilise pour suivre
        -- l'etat du panneau : apparition panneau par panneau au deploiement,
        -- disparition quand le panneau est touche / s'ouvre.
        local vis = deployAlpha * fadeMul * breachMul * breachFlicker * self.PPShieldVisibility
        if dyingBattery then vis = vis * disintAlpha else vis = vis * deathAlphaMul end
        p.visFactor = vis

        -- Bruit cathodique : grésillement léger, désynchronisé par panneau
        -- (p.fadeOffset sert de graine → chaque panneau frémit indépendamment).
        if CRT.NOISE_AMP > 0 then
            local catNoise = PseudoRand((p.fadeOffset or 0) * 13.1 ]================]

