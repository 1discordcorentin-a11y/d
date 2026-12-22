-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/client_bundle_05.lua
return [================[+ math.floor(now * CRT.NOISE_FREQ))
            a = a * (1 - CRT.NOISE_AMP * catNoise)
        end

        -- Calcul de l'offset d'éjection pendant le DYING (le panneau s'envole
        -- radialement vers l'extérieur avec une légère accélération).
        local pOffset
        if state == self.STATE_DYING and p.dyingDir then
            local elapsed = now - self.deathStartTime
            -- Accélération : position = vitesse * t * (1 + t * 2)
            pOffset = p.dyingDir * p.dyingSpeed * elapsed * (1 + elapsed * 2)
        end

        p.renderR = r
        p.renderG = g
        p.renderB = b
        p.renderA = a
        p.offset = pOffset  -- nil si pas en DYING (= pas d'offset à appliquer)
        p.effStress = effStress
        -- Profondeur de creux (enfoncement) pilotée par le STRESS LOCAL uniquement
        -- (pas le stress global de fin de batterie) → seules les zones touchées plient.
        p.dent = p.stress * IMPACT_MARK.DENT_MAX_DEPTH
        p.isVisibleNow = (a > 0.5)
    end

    if tSec then tSec = HexaCoreProfLap("dt_update", tSec) end

    -- ========================================
    -- PASS #0 : RÉFRACTION (déforme l'arrière-plan, avant les panneaux)
    -- ========================================
    if state == self.STATE_ACTIVE and not inRT then
        -- La distorsion suit l'ASSEMBLAGE DES PANNEAUX (phase 2), pas la phase
        -- colonne : panelProgress reste à 0 tant que les triangles n'apparaissent
        -- pas, puis monte de 0 → plein en même temps qu'eux.
        local panelProgress = math.Clamp((deployProgress - DEPLOY.PHASE_CONE_END) / (1 - DEPLOY.PHASE_CONE_END), 0, 1)
        self:DrawRefraction(origin, now, ratio * panelProgress * self.PPShieldVisibility)
    end

    if tSec then tSec = HexaCoreProfLap("dt_refract", tSec) end

    -- ========================================
    -- PASS #1 : FILL DES PANNEAUX (3 triangles vers le centre = creux possible)
    -- ========================================
    -- Chaque panneau est subdivisé en 3 triangles convergeant vers son centre.
    -- Sans stress, le centre est sur la surface (panneau plat). Avec du stress
    -- local (zone touchée), le centre s'enfonce vers l'intérieur → la zone "plie"
    -- comme une membrane sous le feu, puis se relâche quand le stress décroît.
    -- Reset the render state before the two-sided fill. This pass is additive,
    -- so even a stale state from another translucent effect cannot turn it black.
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
    render.SetMaterial(SHIELD_MAT)

    -- Chemin rapide (0.258 -> 0.130 ms/image). Le barycentre de chaque panneau
    -- et sa normale sont constants, seule leur profondeur d'enfoncement varie.
    -- Avec la matrice de translation, qui evite les "origin + v" repetes, un
    -- panneau au repos ne coute plus aucune allocation contre une douzaine.
    -- Condition unique : hors STATE_DYING, ou p.offset est nil partout.
    if self.fxCV.geom:GetBool() and state ~= self.STATE_DYING then
        local mtx = Matrix()
        mtx:SetTranslation(origin)
        cam.PushModelMatrix(mtx)
        mesh.Begin(MATERIAL_TRIANGLES, #self.panels * 3)
        for _, p in ipairs(self.panels) do
            if p.isVisibleNow then
                local r, g, b, a = p.renderR, p.renderG, p.renderB, p.renderA

                local bary = p.baryBase
                if not bary then
                    bary = (p.v1 + p.v2 + p.v3) * (1 / 3)
                    p.baryBase = bary
                    p.baryNorm = bary:GetNormalized()
                end

                -- cen reste le barycentre tant que le panneau n'est pas creuse.
                -- On ne cree un vecteur que dans le cas contraire, et jamais on
                -- ne modifie p.baryBase, qui est partage entre les images.
                local cen = bary
                local dent = p.dent or 0
                if dent > 0.1 then cen = bary - p.baryNorm * dent end

                local v1, v2, v3 = p.v1, p.v2, p.v3
                mesh.Color(r,g,b,a); mesh.Position(v1);  mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(v2);  mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(cen); mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(v2);  mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(v3);  mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(cen); mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(v3);  mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(v1);  mesh.AdvanceVertex()
                mesh.Color(r,g,b,a); mesh.Position(cen); mesh.AdvanceVertex()
            else
                for _ = 1, 9 do
                    mesh.Color(0,0,0,0); mesh.Position(vector_origin); mesh.AdvanceVertex()
                end
            end
        end
        mesh.End()
        cam.PopModelMatrix()
    else

    mesh.Begin(MATERIAL_TRIANGLES, #self.panels * 3)
    for _, p in ipairs(self.panels) do
        if p.isVisibleNow then
            local off = p.offset or vector_origin
            local r, g, b, a = p.renderR, p.renderG, p.renderB, p.renderA
            local v1 = origin + p.v1 + off
            local v2 = origin + p.v2 + off
            local v3 = origin + p.v3 + off
            -- Centre du panneau, enfoncé vers l'intérieur selon le creux (p.dent)
            local bary = (p.v1 + p.v2 + p.v3) * (1 / 3)
            local dent = p.dent or 0
            if dent > 0.1 then
                bary = bary - bary:GetNormalized() * dent
            end
            local cen = origin + bary + off
            -- 3 triangles : (v1,v2,cen) (v2,v3,cen) (v3,v1,cen)
            mesh.Color(r,g,b,a); mesh.Position(v1);  mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(v2);  mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(cen); mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(v2);  mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(v3);  mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(cen); mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(v3);  mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(v1);  mesh.AdvanceVertex()
            mesh.Color(r,g,b,a); mesh.Position(cen); mesh.AdvanceVertex()
        else
            -- 3 triangles dégénérés (invisibles)
            for _ = 1, 9 do
                mesh.Color(0,0,0,0); mesh.Position(origin); mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
    end

    if tSec then tSec = HexaCoreProfLap("dt_fill", tSec) end

    -- ========================================
    -- PASS #2 : ARÊTES DES PANNEAUX (beams 3D épais)
    -- ========================================
    -- On utilise render.DrawBeam pour avoir une vraie épaisseur visible (les
    -- MATERIAL_LINES sont à 1 pixel et donnent un look trop fragile).
    -- Chaque arête fait EDGE.BEAM_WIDTH unités d'épaisseur ; les panneaux
    -- voisins paraissent ainsi visuellement "séparés" par leurs bords épais.
    -- Les 240 rubans (80 panneaux x 3 aretes) sont fusionnes en UN maillage.
    if self.fxCV.edges:GetBool() then
        -- Aretes regroupees en UN SEUL maillage. render.DrawBeam construit en
        -- interne un ruban oriente vers la camera ; on fait la meme chose a la
        -- main, ce qui permet d'envoyer les 240 rubans en un seul appel de
        -- dessin au lieu de 240. Rendu identique.
        local nVis = 0
        for _, p in ipairs(self.panels) do
            if p.isVisibleNow then nVis = nVis + 1 end
        end

        if nVis > 0 and self.fxCV.geom:GetBool() and state ~= self.STATE_DYING then
            -- Chemin rapide des aretes (0.672 -> 0.473 ms/image). La geometrie
            -- n'est pas cachable : perp depend de EyePos, ces rubans s'orientent
            -- vers la camera pour garder une epaisseur constante a l'ecran.
            -- On ne supprime que les grandeurs constantes recalculees a chaque
            -- image -- vecteur de chaque arete et son milieu -- et les
            -- "origin + v", repris par la matrice. L'oeil passe une fois par
            -- image en repere local au lieu de trois fois par panneau.
            local eyeL  = EyePos() - origin
            local halfW = EDGE.BEAM_WIDTH * 0.5

            local mtx = Matrix()
            mtx:SetTranslation(origin)
            cam.PushModelMatrix(mtx)

            local function ribbonL(q1, q2, dir, mid, cr, cg, cb, ca)
                local perp = dir:Cross(mid - eyeL)
                if perp:LengthSqr() < 0.0001 then
                    perp = Vector(0, 0, halfW)
                else
                    perp:Normalize()
                    perp:Mul(halfW)
                end
                mesh.Color(cr, cg, cb, ca); mesh.Position(q1 - perp); mesh.AdvanceVertex()
                mesh.Color(cr, cg, cb, ca); mesh.Position(q2 - perp); mesh.AdvanceVertex()
                mesh.Color(cr, cg, cb, ca); mesh.Position(q2 + perp); mesh.AdvanceVertex()
                mesh.Color(cr, cg, cb, ca); mesh.Position(q1 + perp); mesh.AdvanceVertex()
            end

            render.SetMaterial(SHIELD_MAT)
            mesh.Begin(MATERIAL_QUADS, nVis * 3)
            for _, p in ipairs(self.panels) do
                if p.isVisibleNow then
                    local stressMul = 1 + p.effStress * EDGE.STRESS_BOOST
                    local er = math.floor(math.min(255, EDGE.COL_R * EDGE.BRIGHTNESS * stressMul))
                    local eg = math.floor(math.min(255, EDGE.COL_G * EDGE.BRIGHTNESS * stressMul))
                    local eb = math.floor(math.min(255, EDGE.COL_B * EDGE.BRIGHTNESS * stressMul))
                    local ea = math.floor(math.min(255, p.renderA + (EDGE.ALPHA_BONUS + p.effStress * EDGE.STRESS_ALPHA) * self.PPShieldVisibility))
                    if ea < 0 then ea = 0 end

                    local geo = p.edgeGeo
                    if not geo then
                        local a1, a2, a3 = p.v1, p.v2, p.v3
                        geo = { a2 - a1, (a1 + a2) * 0.5,
                                a3 - a2, (a2 + a3) * 0.5,
                                a1 - a3, (a3 + a1) * 0.5 }
                        p.edgeGeo = geo
                    end

                    ribbonL(p.v1, p.v2, geo[1], geo[2], er, eg, eb, ea)
                    ribbonL(p.v2, p.v3, geo[3], geo[4], er, eg, eb, ea)
                    ribbonL(p.v3, p.v1, geo[5], geo[6], er, eg, eb, ea)
                end
            end
            mesh.End()
            cam.PopModelMatrix()

        elseif nVis > 0 then
            local eyeP = EyePos()
            local halfW = EDGE.BEAM_WIDTH * 0.5

            local function ribbon(q1, q2, cr, cg, cb, ca)
                local perp = (q2 - q1):Cross((q1 + q2) * 0.5 - eyeP)
                if perp:LengthSqr() < 0.0001 then
                    perp = Vector(0, 0, halfW)
                else
                    perp:Normalize()
                    perp:Mul(halfW)
                end
                mesh.Color(cr, cg, cb, ca); mesh.Position(q1 - perp); mesh.AdvanceVertex()
                mesh.Color(cr, cg, cb, ca); mesh.Position(q2 - perp); mesh.AdvanceVertex()
                mesh.Color(cr, cg, cb, ca); mesh.Position(q2 + perp); mesh.AdvanceVertex()
                mesh.Color(cr, cg, cb, ca); mesh.Position(q1 + perp); mesh.AdvanceVertex()
            end

            render.SetMaterial(SHIELD_MAT)
            mesh.Begin(MATERIAL_QUADS, nVis * 3)
            for _, p in ipairs(self.panels) do
                if p.isVisibleNow then
                    local stressMul = 1 + p.effStress * EDGE.STRESS_BOOST
                    -- Couleur d'arete DECORRELEE des panneaux : bleu pale fixe.
                    local er = math.floor(math.min(255, EDGE.COL_R * EDGE.BRIGHTNESS * stressMul))
                    local eg = math.floor(math.min(255, EDGE.COL_G * EDGE.BRIGHTNESS * stressMul))
                    local eb = math.floor(math.min(255, EDGE.COL_B * EDGE.BRIGHTNESS * stressMul))
                    local ea = math.floor(math.min(255, p.renderA + (EDGE.ALPHA_BONUS + p.effStress * EDGE.STRESS_ALPHA) * self.PPShieldVisibility))
                    if ea < 0 then ea = 0 end
                    local off = p.offset or vector_origin

                    local p1 = origin + p.v1 + off
                    local p2 = origin + p.v2 + off
                    local p3 = origin + p.v3 + off

                    ribbon(p1, p2, er, eg, eb, ea)
                    ribbon(p2, p3, er, eg, eb, ea)
                    ribbon(p3, p1, er, eg, eb, ea)
                end
            end
            mesh.End()
        end
    end

    if tSec then tSec = HexaCoreProfLap("dt_edges", tSec) end

    -- ========================================
    -- PASS #2b : MOSAIQUE DE 16 PETITS TRIANGLES (look panneau electronique)
    -- ========================================
    -- Chaque grand triangle contient 4 sous-triangles, chacun shrinké
    -- individuellement vers son propre centre → mini-gap entre eux.
    -- Effet : mosaïque "panneau électronique" plutôt que subdivision contiguë.
    -- MOSAIC_SUBS petits triangles/panneau x 3 aretes (lignes fines).
    -- Contours des petits triangles en QUADS epais (au lieu de lignes 1px) : pour
    -- chaque arete, un fin rectangle dans le plan du panneau. Couleur eclaircie +
    -- opacite renforcee (MOSAIC.LINE_*). Materiau additif -> les contours "glow".
    local lineHW = self.mosLineHW
    local lineBright = self.mosLineBright
    local lineAlpha = self.mosLineAlpha * self.PPShieldVisibility
    if self.fxCV.outlines:GetBool() and self.fxCV.q.level < 2 then
        render.SetMaterial(SHIELD_MAT)

        -- Chemin rapide : positions precalculees, couleurs toujours calculees
        -- par panneau a chaque image. Seule condition, l'absence d'offset, qui
        -- n'apparait qu'a la destruction du dome : hors STATE_DYING, p.offset
        -- vaut nil pour tous les panneaux, donc un simple test d'etat suffit
        -- et evite de parcourir les 80 panneaux pour le verifier.
        local mosGeo = self.fxCV.mosaic:GetBool() and state ~= self.STATE_DYING
                       and self:BuildMosaicGeo() or nil
        if mosGeo then
            local mtx = Matrix()
            mtx:SetTranslation(origin)
            cam.PushModelMatrix(mtx)
            mesh.Begin(MATERIAL_TRIANGLES, #self.panels * (MOSAIC_SUBS * 6))
            for pi = 1, #self.panels do
                local p = self.panels[pi]
                local verts = mosGeo[pi]
                if p.isVisibleNow and verts then
                    local sa = math.min(255, p.renderA + lineAlpha)
                    local sR = math.min(255, p.renderR + lineBright)
                    local sG = math.min(255, p.renderG + lineBright)
                    local sB = math.min(255, p.renderB + lineBright)
                    for k = 1, #verts do
                        mesh.Color(sR, sG, sB, sa); mesh.Position(verts[k]); mesh.AdvanceVertex()
                    end
                else
                    -- Sommets degeneres, comme dans le chemin d'origine : le
                    -- compte annonce a mesh.Begin doit etre respecte.
                    -- vector_origin et non origin : on est en repere local.
                    for _ = 1, MOSAIC_SUBS * 18 do
                        mesh.Color(0, 0, 0, 0); mesh.Position(vector_origin); mesh.AdvanceVertex()
                    end
                end
            end
            mesh.End()
            cam.PopModelMatrix()
        else

        mesh.Begin(MATERIAL_TRIANGLES, #self.panels * (MOSAIC_SUBS * 6))
        for _, p in ipairs(self.panels) do
            if p.isVisibleNow then
                local sa = math.min(255, p.renderA + lineAlpha)
                local off = p.offset or vector_origin
                local sR = math.min(255, p.renderR + lineBright)
                local sG = math.min(255, p.renderG + lineBright)
                local sB = math.min(255, p.renderB + lineBright)
                for _, tri in ipairs(p.subTris) do
                    local a = origin + tri[1] + off
                    local b = origin + tri[2] + off
                    local c = origin + tri[3] + off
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
                        mesh.Color(sR, sG, sB, sa); mesh.Position(e1 - perp); mesh.AdvanceVertex()
                        mesh.Color(sR, sG, sB, sa); mesh.Position(e1 + perp); mesh.AdvanceVertex()
                        mesh.Color(sR, sG, sB, sa); mesh.Position(e2 + perp); mesh.AdvanceVertex()
                        mesh.Color(sR, sG, sB, sa); mesh.Position(e1 - perp); mesh.AdvanceVertex()
                        mesh.Color(sR, sG, sB, sa); mesh.Position(e2 + perp); mesh.AdvanceVertex()
                        mesh.Color(sR, sG, sB, sa); mesh.Position(e2 - perp); mesh.AdvanceVertex()
                    end
                end
            else
                for _ = 1, MOSAIC_SUBS * 18 do
                    mesh.Color(0, 0, 0, 0); mesh.Position(origin); mesh.AdvanceVertex()
                end
            end
        end
        mesh.End()
        end
    end

    -- Grain de points sur la coque (texture plaquee, par-dessus les panneaux)
    if state == self.STATE_ACTIVE and not inRT
       and self.fxCV.grain:GetBool() and self.fxCV.q.level < 1 then
        self:DrawDomeDots(origin, now, ratio)
    end

    if tSec then tSec = HexaCoreProfLap("dt_mosaic", tSec) end

    -- ========================================
    -- PASS #3 : FAISCEAU D'ÉNERGIE VERTICAL
    -- ========================================
    -- Beam fin (style laser) tiré de la grenade vers le sommet du shield.
    -- En cours de déploiement, sa hauteur grandit pendant la phase 1 jusqu'à
    -- DEPLOY.PHASE_CONE_END, puis reste pleine longueur. Sa largeur pulse
    -- légèrement en cadence avec le breathing global.
    if ratio > 0 then
        local beamFullHeight = self.SHIELD_RADIUS * COLUMN.TOP_FRAC
        local beamProgress = math.min(1, deployProgress / DEPLOY.PHASE_CONE_END)
        local beamHeight = beamFullHeight * beamProgress
        -- La colonne n'est visible que depuis l'INTERIEUR du dome : fondu
        -- progressif en approchant la paroi, invisible dehors (zero cout).
        local cMul = math.Clamp(
            (self.SHIELD_RADIUS - EyePos():Distance(origin)) / COLUMN.FADE_BAND, 0, 1)
        if beamHeight > 1 and cMul > 0.01 then
            local topPos = origin + Vector(0, 0, beamHeight)
            local beamBatteryScale = 0.4 + 0.6 * ratio   -- 0.4..1.0
            local flk = 0.82 + 0.18 * PseudoRand(math.floor(now * 24))
            local twoPi = 2 * math.pi
            render.SetMaterial(BEAM_MAT)

            -- (1) Coeur de la colonne : jet central epais + gaine de halo.
            -- Le corps volumetrique est porte par le pulse AR2 ; cone et volutes retires.
            local cw = Color(255, 246, 228, math.min(255, COLUMN.CORE_A * flk * cMul * (1 + sg)))
            render.DrawBeam(fxOrigin, topPos, COLUMN.FIL_GLOW_W * beamBatteryScale * (1 + sg), 0, 1,
                Color(br, bg, bb, COLUMN.FIL_GLOW_A * (0.7 + 0.3 * pulse) * cMul * (1 + sg)))
            render.DrawBeam(fxOrigin, topPos, COLUMN.FIL_W * beamBatteryScale * (1 + sg * 0.6), 0, 1, cw)

            -- (3) Noeuds de flux
            render.SetMaterial(IMPACT_MAT)
            for n2 = 1, COLUMN.NODE_N do
                local tf = ((now * COLUMN.NODE_SPEED + n2 / COLUMN.NODE_N) % 1)
                local np = origin + Vector(0, 0, beamHeight * tf)
                local ns = COLUMN.NODE_SIZE * (0.8 + 0.4 * PseudoRand(math.floor(now * 16) + n2 * 7))
                render.DrawSprite(np, ns, ns,
                    Color(255, 240, 215, COLUMN.NODE_A * (1 - 0.35 * tf) * cMul))
            end

            -- (4) Amas au zenith + jets desordonnes
            local ts = COLUMN.TOP_SIZE * (0.85 + 0.3 * pulse)
            render.DrawSprite(topPos, ts, ts, Color(255, 240, 210, COLUMN.TOP_A * cMul))
            render.SetMaterial(BEAM_MAT)
            local jseed = math.floor(now * 13)
            for j2 = 1, COLUMN.TOP_JETS do
                local ja = PseudoRand(jseed + j2 * 17) * twoPi
                local jl = COLUMN.TOP_JET_LEN * (0.5 + PseudoRand(jseed * 3 + j2 * 29))
                local jz = (PseudoRand(jseed + j2 * 41) - 0.7) * 0.8
                local jd = Vector(math.cos(ja), math.sin(ja), jz):GetNormalized()
                render.DrawBeam(topPos, topPos + jd * jl, COLUMN.TOP_JET_W, 0, 1,
                    Color(br, bg, bb, COLUMN.TOP_JET_A * cMul))
            end

            -- (5) Glow a la base (aura lumineuse au pied du generateur)
            render.SetMaterial(IMPACT_MAT)
            render.DrawSprite(origin + Vector(0, 0, 2), COLUMN.BASE_SIZE, COLUMN.BASE_SIZE,
                Color(255, 242, 220, COLUMN.BASE_A * (0.8 + 0.2 * pulse) * cMul * (1 + sg)))

            -- Coeur AR2Explosion : DESORMAIS emis depuis le SERVEUR (timer dans
            -- init.lua DeployShield) -> fiable, fini le souci de precache client.

            -- (6) Braises (emises seulement bien a l'interieur)
            if self.particleEmitter and not inRT and cMul > 0.5 and self.fxCV.particles:GetBool() then
                self.lastEmberTime = self.lastEmberTime or now
                local nE = math.floor((now - self.lastEmberTime) * COLUMN.EMBER_RATE)
                if nE > 0 then
                    self.lastEmberTime = now
                    for _ = 1, math.min(nE, 3) do
                        local pp = self.particleEmitter:Add("coral_shield/particle_glow",
                            origin + Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(2, beamHeight * 0.35)))
                        if pp then
                            pp:SetVelocity(Vector(math.Rand(-1, 1) * COLUMN.EMBER_DRIFT,
                                math.Rand(-1, 1) * COLUMN.EMBER_DRIFT,
                                COLUMN.EMBER_RISE * math.Rand(0.7, 1.3)))
                            pp:SetDieTime(COLUMN.EMBER_LIFE)
                            pp:SetStartAlpha(200); pp:SetEndAlpha(0)
                            pp:SetStartSize(COLUMN.EMBER_SIZE); pp:SetEndSize(0)
                            pp:SetColor(br, bg, bb)
                            pp:SetAirResistance(20)
                        end
                    end
                end
            end

            -- (6b) Flux volumetrique : meurt au sommet courant, sans depasser
            if self.particleEmitter and not inRT and cMul > 0.5 and self.fxCV.particles:GetBool() then
                self.lastFlowTime = self.lastFlowTime or now
                local nF = math.floor((now - self.lastFlowTime) * COLUMN.FLOW_RATE)
                if nF > 0 then
                    self.lastFlowTime = now
                    for f2 = 1, math.min(nF, 4) do
                        local fa = math.Rand(0, twoPi)
                        local fr = math.Rand(0, COLUMN.FLOW_R0)
                        local z0 = math.Rand(0, 6)
                        local pp = self.particleEmitter:Add("coral_shield/particle_glow",
                            origin + Vector(math.cos(fa) * fr, math.sin(fa) * fr, z0))
                        if pp then
                            local vz = COLUMN.FLOW_RISE * math.Rand(0.85, 1.2)
                            pp:SetVelocity(Vector(math.Rand(-1, 1) * COLUMN.FLOW_DRIFT,
                                math.Rand(-1, 1) * COLUMN.FLOW_DRIFT, vz))
                            pp:SetDieTime(math.min(COLUMN.FLOW_LIFE, (beamHeight - z0) / vz))
                            pp:SetStartAlpha(190); pp:SetEndAlpha(0)
                            pp:SetStartSize(COLUMN.FLOW_SIZE0); pp:SetEndSize(COLUMN.FLOW_SIZE1)
                            if f2 % 3 == 0 then pp:SetColor(255, 246, 228)
                            else pp:SetColor(br, bg, bb) end
                            pp:SetAirResistance(0)
                        end
                    end
                end
            end

            -- Une onde d'energie montait ici. Retiree du prototype : ses trois
            -- anneaux plats, vus en plongee, apparaissaient comme des cercles
            -- au sol. Le code a ete supprime, pas mis en sommeil.
        end
    end

    -- Onde de déploiement : balaie le dôme du sommet vers la base (one-shot)
    if isDeploying then
        self:DrawDeployWave(origin, deployProgress, now)
    end

    -- Pulsation permanente : éclat qui monte la colonne puis anneau qui descend
    if state == self.STATE_ACTIVE and not inRT and not isDeploying and self.fxCV.halo:GetBool() then
        self:DrawColumnRise(origin, now, ratio, fxOrigin)
    end

    if tSec then tSec = HexaCoreProfLap("dt_column", tSec) end

    -- ========================================
    -- PASS #4 : PARTICULES (deux émetteurs)
    -- ========================================
    -- (a) Particules de montée : émises depuis la grenade, dispersion latérale
    --     très faible (style "particules dans un faisceau laser").
    -- (b) Particules de dispersion : émises au sommet du shield, vélocité
    --     latérale forte, s'éparpillent autour du dôme.
    -- Les deux ensemble forment l'image "le générateur projette des particules
    -- vers le haut, qui explosent au sommet et arrosent la sphère".
    if ratio > 0 and self.particleEmitter and not inRT and self.fxCV.particles:GetBool() then
        -- Ajustement global de la fréquence selon le niveau de batterie.
        -- ratio=1 → rateMul=1.0 (rythme plein) | ratio=0 → rateMul=0.3 (rythme faible)
        -- Effet : le shield "souffle" de moins en moins fort quand la batterie meurt.
        local rateMul = 0.3 + 0.7 * ratio

        -- Hauteur max où les particules peuvent monter (limite pendant le déploiement)
        local maxRiseHeight = self.SHIELD_RADIUS
        if deployProgress < DEPLOY.PHASE_CONE_END then
            maxRiseHeight = self.SHIELD_RADIUS * (deployProgress / DEPLOY.PHASE_CONE_END)
        end

        ----------------------------------------------------------------
        -- (a) MONTÉE depuis la grenade
        ----------------------------------------------------------------
        local riseRate = PARTICLE.BEAM_RATE * rateMul
        local timeSinceRise = now - self.lastParticleTime
        local toEmitRise = math.floor(timeSinceRise * riseRate)
        if toEmitRise > 0 then
            self.lastParticleTime = now
            local velZ = math.min(PARTICLE.BEAM_VEL_Z, maxRiseHeight / PARTICLE.BEAM_LIFE)
            for _ = 1, toEmitRise do
                local p = self.particleEmitter:Add("coral_shield/particle_glow", fxOrigin)
                if p then
                    p:SetVelocity(Vector(
                        math.Rand(-PARTICLE.BEAM_VEL_XY, PARTICLE.BEAM_VEL_XY),
                        math.Rand(-PARTICLE.BEAM_VEL_XY, PARTICLE.BEAM_VEL_XY),
                        math.Rand(velZ * 0.85, velZ * 1.15)
                    ))
                    p:SetDieTime(PARTICLE.BEAM_LIFE)
                    p:SetStartSize(math.Rand(2, 4))
                    p:SetEndSize(0)
                    p:SetColor(br, bg, bb)
                    p:SetStartAlpha(math.min(255, ba + 80))
                    p:SetEndAlpha(0)
                    p:SetGravity(Vector(0, 0, 0))
                    p:SetAirResistance(20)
                end
            end
        end

        ----------------------------------------------------------------
        -- (b) DISPERSION au sommet du shield
        ----------------------------------------------------------------
        -- Seulement quand le faisceau est suffisamment monté (>= 90% de sa hauteur)
        if maxRiseHeight >= self.SHIELD_RADIUS * PARTICLE.TOP_HEIGHT_FRAC then
            self.lastTopParticleTime = self.lastTopParticleTime or now
            local topRate = PARTICLE.TOP_RATE * rateMul
            local timeSinceTop = now - self.lastTopParticleTime
            local toEmitTop = math.floor(timeSinceTop * topRate)
            if toEmitTop > 0 then
                self.lastTopParticleTime = now
                local topPos = origin + Vector(0, 0, self.SHIELD_RADIUS * PARTICLE.TOP_HEIGHT_FRAC)
                for _ = 1, toEmitTop do
                    local p = self.particleEmitter:Add("coral_shield/particle_glow", topPos)
                    if p then
                        -- Direction latérale aléatoire avec légère composante verticale
                        local angle = math.Rand(0, 2 * math.pi)
                        local speed = PARTICLE.TOP_SPEED * math.Rand(0.7, 1.2)
                        p:SetVelocity(Vector(
                            math.cos(angle) * speed,
                            math.sin(angle) * speed,
                            math.Rand(-15, 25)
                        ))
                        p:SetDieTime(PARTICLE.TOP_LIFE)
                        p:SetStartSize(math.Rand(3, 5))
                        p:SetEndSize(0)
                        p:SetColor(br, bg, bb)
                        p:SetStartAlpha(math.min(255, ba + 80))
                        p:SetEndAlpha(0)
                        -- Légère gravité pour qu'elles retombent doucement le long du dôme
                        p:SetGravity(Vector(0, 0, -40))
                        p:SetAirResistance(15)
                    end
                end
            end
        end
    end

    if tSec then tSec = HexaCoreProfLap("dt_particles", tSec) end

    -- ========================================
    -- PASS #5 : MARQUES D'IMPACT PERSISTANTES (effet "pare-balles")
    -- ========================================
    -- Sprites additifs jaune-corail qui apparaissent là où ça tape,
    -- grandissent et fadent en IMPACT_MARK.LIFETIME secondes.
    if self.impacts and #self.impacts > 0 then
        render.SetMaterial(IMPACT_MAT)
        for i = #self.impacts, 1, -1 do
            local imp = self.impacts[i]
            local age = now - imp.time
            if age > IMPACT_MARK.LIFETIME then
                table.remove(self.impacts, i)
            else
                local t      = age / IMPACT_MARK.LIFETIME              -- 0 = frais, 1 = mort
                local size   = Lerp(t, IMPACT_MARK.SIZE_START, IMPACT_MARK.SIZE_END)
                local alpha  = IMPACT_MARK.ALPHA_START * (1 - t)
                -- Normale au shield au point d'impact (face caméra-friendly)
                local normal = (imp.pos - origin):GetNormalized()
                -- On dessine légèrement en avant de la surface pour éviter z-fighting
                local drawPos = imp.pos + normal * 1
                render.DrawQuadEasy(
                    drawPos, normal, size, size,
                    Color(IMPACT_MARK.COLOR.r, IMPACT_MARK.COLOR.g, IMPACT_MARK.COLOR.b, alpha),
                    0
                )
            end
        end

        -- Faisceau projeté de la grenade vers le point d'impact réel de la balle
        -- (la grenade "projette aussi un rayon" sur chaque impact, en plus des
        -- filaments des sommets). Fade rapide sur IMPACT_BEAM_DURATION.
        render.SetMaterial(BEAM_MAT)
        for _, imp in ipairs(self.impacts) do
            local bage = now - imp.time
            if bage < PLASMA.IMPACT_BEAM_DURATION then
                local bfade = 1 - (bage / PLASMA.IMPACT_BEAM_DURATION)
                render.DrawBeam(fxOrigin, imp.pos, PLASMA.IMPACT_BEAM_WIDTH, 0, 1,
                    Color(PLASMA.COLOR.r, PLASMA.COLOR.g, PLASMA.COLOR.b, 255 * bfade))
            end
        end
    end

    -- Des fissures se propageaient ici sur les panneaux touches. Retirees du
    -- prototype : le rendu n'etait pas assez naturel. Le code a ete supprime.

    if tSec then tSec = HexaCoreProfLap("dt_impacts", tSec) end

    -- ========================================
    -- PASS #5b : PLASMA DE SUPPORT (filaments qui rampent sur les arêtes)
    -- ========================================
    -- Style lampe à plasma : filaments d'énergie partant de la grenade, rampant
    -- le long des arêtes. Continu (discret) + jaillissements à l'impact.
    -- Plus des "promeneurs" qui glissent en continu sur les arêtes (circuit).
    if state == self.STATE_ACTIVE and not inRT then
        if self.fxCV.plasma:GetBool() then
            self:DrawPlasma(origin, now, ratio, fxOrigin)
        end
        self:DrawRunners(origin, now)
        self:DrawDamageEffects(origin, now, fxOrigin)
        self:DrawDangerBanner(origin, now, ratio)
    end

    if tSec then tSec = HexaCoreProfLap("dt_plasma", tSec) end

    -- ========================================
    -- PASS #6 : BEAMS DE RECHARGE (style medigun TF2)
    -- ========================================
    -- Le faisceau est reserve aux membres de la meme escouade qui ont besoin
    -- d'armure, selon les memes controles que le serveur.
    -- La Palissade ne recharge personne : pas de faisceaux non plus. Test via
    -- self, aucune variable de fichier -- cette fonction est a 60/60 upvalues.
    if state == self.STATE_ACTIVE and not inRT and not self:IsReactorMode()
       and self:GetRechargeReservoir() > 0 then
        local owner = self:GetShieldOwner()
        if IsValid(owner) then
            local radiusSqr = self.SHIELD_RADIUS * self.SHIELD_RADIUS
            for _, ply in ipairs(player.GetAll()) do
                local maximum = self:GetPlayerArmorLimit(ply)
                if IsValid(ply) and ply:Alive()
                   and self:IsShieldSquadMember(ply)
                   and ply:Armor() < maximum
                   and ply:GetPos():DistToSqr(origin) <= radiusSqr then
                    -- Cibler le torse du joueur, pas ses pieds
                    local targetPos = ply:GetPos() + Vector(0, 0, RECHARGE.TGT_Z)
                    DrawMedigunBeam(origin + Vector(0, 0, RECHARGE.SRC_Z), targetPos, RECHARGE.COLOR, now)
                end
            end
        end
    end

    if tSec then tSec = HexaCoreProfLap("dt_beams", tSec) end

    -- ========================================
    -- PASS #7 : LOGOS D'AVERTISSEMENT GRÉSILLANTS
    -- ========================================
    -- Signal de detresse : un warning rouge gresillant se pose sur chaque
    -- panneau qui se brise (voir bloc des breches : cand.warningEnd = cand.breachEnd).
    -- Il vit le temps que le trou s'ouvre puis se repare. Ici on ne fait que
    -- collecter les alertes actives et les dessiner. [Option A : plus d'aleatoire]
    if state == self.STATE_ACTIVE then

        -- Collecter les panneaux avec un warning actif
        local activeWarnings = {}
        for _, p in ipairs(self.panels) do
            if p.warningEnd and p.warningEnd > now then
                activeWarnings[#activeWarnings + 1] = p
            end
        end

        if #activeWarnings > 0 then
            -- Garder les plus récents si trop nombreux
            if #activeWarnings > WARNING.MAX then
                table.sort(activeWarnings, function(a, b) return a.warningEnd > b.warningEnd end)
                for i = #activeWarnings, WARNING.MAX + 1, -1 do
                    activeWarnings[i] = nil
                end
            end

            -- Angle billboard : le plan 3D2D fait face à la caméra
            local camAng = LocalPlayer():EyeAngles()
            camAng:RotateAroundAxis(camAng:Forward(), 90)
            camAng:RotateAroundAxis(camAng:Right(), 90)

            -- Le texte d'alerte n'est dessiné QUE pour le joueur à l'intérieur du
            -- dôme (dehors, la bannière s'en charge ; lui ne la voit pas). Le mot
            -- escalade de CAUTION à DANGER quand la batterie devient critique.
            local R2         = self.SHIELD_RADIUS * self.SHIELD_RADIUS
            local insideDome = EyePos():DistToSqr(origin) < R2
            local alertWord  = (ratio < WARNING.DANGER_THR) and "DANGER" or "CAUTION"

            for _, p in ipairs(activeWarnings) do
                local off = p.offset or vector_origin
                -- Position légèrement vers l'extérieur de la surface
                local worldPos = origin + p.center * 1.04 + off

                if PP and PP.UI then
                    PP.UI.World.ShieldPanelWarning(worldPos,camAng,self.SHIELD_RADIUS/self.BASE_RADIUS,
                        (p.warningEnd-now)/WARNING.DURATION,now,p.warningSeed or 0,
                        insideDome and alertWord or nil)
                end
            end
        end
    end

    if tSec then tSec = HexaCoreProfLap("dt_warn", tSec) end

    -- ÉCRAN HOLOGRAPHIQUE (toujours en dernier : 3D2D hors de tout mesh)
    if state == self.STATE_ACTIVE then
        if self.fxCV.hud:GetBool() and not inRT then
            -- Meme panneau pour les deux, simplement reduit en mode reacteur :
            -- moins de code qu'un affichage separe, et le rendu reste coherent.
            self:DrawHologramHUD(origin, now, ratio)
        end
    end
end

-- ============================================================
-- ENT:OnImpact : flash du panneau touché + ajout de stress local
-- ============================================================
function ENT:OnImpact(hitPos)
    local localHit = hitPos - self:GetPos()

    local sorted = {}
    for i, p in ipairs(self.panels) do
        sorted[i] = {index = i, dist = p.center:DistToSqr(localHit)}
    end
    table.sort(sorted, function(a, b) return a.dist < b.dist end)

    local now = CurTime()

    -- Panneau central : flash plein + gros stress
    local central = self.panels[sorted[1].index]
    central.flashEnd = now + FLASH.DURATION
    central.flashIntensity = 1.0
    central.stress = math.min(STRESS_MAX, central.stress + STRESS_CENTRAL_HIT)
    central.lastHitPos = Vector(hitPos)  -- point d'impact monde : origine des fissures

    -- Compteur d'impacts directs avec oubli progressif (decay calcule a
    -- l'impact : aucun cout par frame). Au-dela du seuil, le panneau part en
    -- reparation forcee complete, avec son alerte. Si le panneau est DEJA en
    -- reparation, chaque impact direct la PROLONGE : les effets tiennent tant
    -- que les degats continuent et ne s'estompent qu'au retour au calme.
    if central.breachEnd and central.breachEnd > now then
        central.breachEnd  = math.max(central.breachEnd, now + BREACH.REPAIR_EXTEND)
        central.warningEnd = central.breachEnd
    else
        local elapsed = now - (central.lastDirectHit or now)
        central.dmgAccum = math.max(0, (central.dmgAccum or 0) - BREACH.HITS_DECAY * elapsed) + 1
        if central.dmgAccum >= BREACH.HITS_FOR_REPAIR then
            central.breachStart = now
            central.breachEnd   = now + BREACH.OPEN_DUR + BREACH.REPAIR_DUR
            central.warningEnd  = central.breachEnd
            self.stressBreachSeed = (self.stressBreachSeed or 0) + 1
            central.warningSeed = math.floor(PseudoRand(self.stressBreachSeed * 23.7 + 11) * 10000)
            central.dmgAccum = 0
            central.stress   = 0
        end
    end
    central.lastDirectHit = now

    -- Voisins : flash atténué + petit stress
    for i = 2, NEIGHBOR_COUNT + 1 do
        local s = sorted[i]
        if s then
            local n = self.panels[s.index]
            n.flashEnd = now + FLASH.DURATION
            n.flashIntensity = NEIGHBOR_FALLOFF
            n.stress = math.min(STRESS_MAX, n.stress + STRESS_NEIGHBOR_HIT)
        end
    end

    -- Marque d'impact persistante (effet "pare-balles" visible sur la coque
    -- Marque d'impact persistante (effet "pare-balles") + index du panneau touché.
    self.impacts = self.impacts or {}
    table.insert(self.impacts, { pos = hitPos, time = now, panelIndex = sorted[1].index })
    while #self.impacts > IMPACT_MAX_COUNT do
        table.remove(self.impacts, 1)
    end

    -- Note : les effets de stabilisation sont rendus en continu dans
    -- DrawDamageEffects, piloté par p.heat. Chauffe d'impact -> scan seul
    -- (refroidissement) ; reparation de breche / deploiement -> les 3 effets.

    -- Particules qui filent de la grenade vers l'impact (effet projecteur).
    if self.particleEmitter then
        local startPos = self:GetPos()
        -- Sur la Palissade, ce point tombe dans le corps de l'appareil : le jet
        -- semblait sortir de sa carrosserie. Meme releve que les autres effets.
        if self:IsReactorMode() then
            startPos = startPos + Vector(0, 0, self.REACTOR_FX_Z)
        end
        for _ = 1, PLASMA.PARTICLE_COUNT do
            local pp = self.particleEmitter:Add("coral_shield/particle_glow", startPos)
            if pp then
                local dir = (hitPos - startPos):GetNormalized()
                pp:SetVelocity(dir * math.Rand(180, 280))
                pp:SetDieTime(0.45)
                pp:SetStartSize(math.Rand(2, 4))
                pp:SetEndSize(0)
                pp:SetColor(PLASMA.COLOR.r, PLASMA.COLOR.g, PLASMA.COLOR.b)
                pp:SetStartAlpha(220)
                pp:SetEndAlpha(0)
                pp:SetAirResistance(20)
            end
        end
    end
end

-- ============================================================
-- net.Receive : message d'impact serveur -> OnImpact local
-- ============================================================
-- Le message porte tous les points touches d'une meme frame serveur, precedes
-- de leur nombre. La largeur du compte est capturee ici, au chargement, depuis
-- la table de classe : lire ENT a l'execution designerait une autre entite, et
-- ecrire le nombre en dur le ferait diverger du serveur au premier changement.
local IMPACT_BATCH_BITS = ENT.IMPACT_BATCH_BITS

-- Les vecteurs sont lus jusqu'au bout meme quand le bouclier n'est plus valide :
-- sortir en cours de lecture laisserait le flux dans un etat incoherent.
net.Receive("CoralShield_Impact", function()
    local shield = net.ReadEntity()
    local count  = net.ReadUInt(IMPACT_BATCH_BITS)
    local valid  = IsValid(shield) and shield.O]================]

