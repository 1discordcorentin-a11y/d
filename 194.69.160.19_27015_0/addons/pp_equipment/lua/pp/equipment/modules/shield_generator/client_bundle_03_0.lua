-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/client_bundle_03.lua
return [================[-- ============================================================
-- COLONNE D'ENERGIE (refonte "pilier de generateur") : coeur evase
-- multicouche, volutes helicoidales turbulentes qui montent, noeuds de
-- flux, amas au zenith, glow a la base, braises. La teinte suit la
-- couleur d'etat du bouclier (via br/bg/bb de GetBaseColor).
-- ============================================================
local COLUMN = {
    FIL_W       = 4.0,   -- largeur du coeur central
    CORE_A      = 235,   -- alpha du filament central (blanc chaud)
    FIL_GLOW_W  = 9,     -- gaine de halo autour du coeur (donne l'epaisseur du jet)
    FIL_GLOW_A  = 70,    -- alpha de la gaine de halo
    FLOW_RATE   = 12,    -- petites boules de flux par seconde (quelques-unes)
    FLOW_LIFE   = 1.9,   -- duree de vie max d'une particule de flux (s)
    FLOW_RISE   = 105,   -- vitesse verticale du flux
    FLOW_R0     = 2.5,   -- rayon d'emission a la base
    FLOW_DRIFT  = 8,     -- derive laterale du flux
    FLOW_SIZE0  = 3.5,   -- taille de depart d'une particule
    FLOW_SIZE1  = 7,     -- taille a l'arrivee (grossit avec l'evasement)
    NODE_N      = 3,     -- noeuds de flux brillants qui montent
    NODE_SPEED  = 0.35,  -- cycles/s
    NODE_SIZE   = 13,
    NODE_A      = 230,
    TOP_SIZE    = 34,    -- amas lumineux au zenith (contact avec la voute)
    TOP_A       = 180,
    TOP_JETS    = 5,     -- petits jets desordonnes au zenith
    TOP_JET_LEN = 14,
    TOP_JET_W   = 1.6,
    TOP_JET_A   = 120,
    BASE_SIZE   = 26,    -- glow au pied (le generateur baigne dans la lumiere)
    BASE_A      = 200,
    EMBER_RATE  = 5,     -- braises emises par seconde
    EMBER_LIFE  = 1.4,   -- duree de vie d'une braise (s)
    EMBER_RISE  = 55,    -- vitesse verticale des braises
    EMBER_DRIFT = 14,    -- derive laterale des braises
    EMBER_SIZE  = 2.5,

    TOP_FRAC    = 0.91,  -- sommet de la colonne en fraction du rayon : tout
                         -- (amas, jets, flux) reste SOUS la voute du dome
    FADE_BAND   = 28,    -- bande de fondu (unites) pres de la paroi : la
                         -- colonne n'est visible que depuis l'interieur
}

-- ============================================================
-- ONDE DE DÉPLOIEMENT : descend du sommet le long du dôme
-- ============================================================
-- Pendant la phase 2 du déploiement (les panneaux se forment du haut vers le
-- bas), un anneau lumineux balaie la sphère du sommet vers la base en épousant
-- sa courbure (étroit aux pôles, large à l'équateur). Synchronisé avec le front
-- de formation des panneaux. One-shot (uniquement pendant le déploiement).
function ENT:DrawDeployWave(origin, deployProgress, now)
    if deployProgress <= DEPLOY.PHASE_CONE_END or deployProgress >= 1 then return end
    local mp = (deployProgress - DEPLOY.PHASE_CONE_END) / (1 - DEPLOY.PHASE_CONE_END)  -- 0..1
    local R  = self.SHIELD_RADIUS
    local zFront = R * (1 - 2 * mp)            -- +R (sommet) → -R (base)
    local r2 = R * R - zFront * zFront
    if r2 <= 1 then return end
    local radius = math.sqrt(r2)               -- rayon de l'anneau sur la sphère

    local col = Color(EDGE.COL_R, EDGE.COL_G, EDGE.COL_B, 220)
    render.SetMaterial(BEAM_MAT)
    local seg = 28
    local twoPi = 2 * math.pi
    local center = origin + Vector(0, 0, zFront)
    local prev = center + Vector(radius, 0, 0)
    for i = 1, seg do
        local ang = (i / seg) * twoPi
        local cur = center + Vector(math.cos(ang) * radius, math.sin(ang) * radius, 0)
        render.DrawBeam(prev, cur, 4, 0, 1, col)
        prev = cur
    end
end

-- ============================================================
-- PULSATION : énergie qui monte la colonne, puis anneau qui descend le dôme
-- ============================================================
-- Effet permanent en boucle (pendant que le bouclier est actif). Un cycle :
--   Phase A : un éclat d'énergie monte de la grenade jusqu'au sommet de la colonne.
--   Phase B : au sommet, un anneau se forme et descend le long du dôme en épousant
--             sa courbure (étroit aux pôles, large à l'équateur), jusqu'à la base.
-- Puis le cycle recommence. Évoque un "scan" / une pulsation du générateur.
local PULSE = {
    PERIOD     = 4.0,   -- durée d'un cycle complet (montée + descente), en secondes
    RISE_FRAC  = 0.20,  -- fraction du cycle consacrée à la montée de la colonne
    SEGMENTS   = 28,    -- nombre de segments de l'anneau
    RING_WIDTH = 3.5,   -- épaisseur de l'anneau qui descend
    RISE_LEN   = 22,    -- longueur de l'éclat qui monte la colonne
    RISE_WIDTH = 6,     -- épaisseur de l'éclat qui monte
    ALPHA      = 210,   -- opacité de base
    FADE_POLE  = 0.18,  -- fraction (haut/bas) où l'anneau s'estompe près des pôles

    TRAIL_N      = 3,     -- anneaux d'echo derriere le front (trainee de scan)
    TRAIL_DT     = 0.07,  -- ecart temporel entre echos (s) -> espacement vertical
    TRAIL_MUL    = 0.45,  -- decroissance d'alpha par echo
    FRONT_CORE_W = 1.4,   -- noyau blanc chaud trace par-dessus le front
    BURST_FRAC   = 0.08,  -- duree du flash de livraison (fraction de la descente)
    BURST_SIZE   = 26,    -- taille du flash au pole
    BURST_JETS   = 4,     -- petits jets du flash
    BURST_JET_LEN = 16,   -- longueur des jets
    GLOW_BAND    = 30,    -- demi-bande (unites z) de reponse des panneaux au front
    GLOW_BOOST   = 0.55,  -- intensite du flash des panneaux au passage du front
}

-- Hauteur LOCALE (relative a la grenade) du front du balayage pendant la
-- phase de descente ; nil pendant la montee. Utilisee par la coque pour
-- s'illuminer au passage.
function ENT:GetPulseFrontZ(now)
    local phase = (now % PULSE.PERIOD) / PULSE.PERIOD
    if phase < PULSE.RISE_FRAC then return nil end
    local descP = (phase - PULSE.RISE_FRAC) / (1 - PULSE.RISE_FRAC)
    return self.SHIELD_RADIUS * (1 - 2 * descP)
end

-- Eclat qui monte la colonne (grenade -> sommet) : la moitie "montante" du halo
-- d'origine. La redescente sur le dome est geree par le glow GetPulseFrontZ.
-- L'anneau facette d'origine n'est PAS rejoue ici (retire a la demande).
-- src : le pied de la colonne. Sa hauteur reste mesuree depuis origin, sinon
-- elle depasserait le sommet du dome d'autant qu'on a releve son pied.
function ENT:DrawColumnRise(origin, now, ratio, src)
    src = src or origin
    local R = self.SHIELD_RADIUS
    local phase = (now % PULSE.PERIOD) / PULSE.PERIOD
    if phase >= PULSE.RISE_FRAC then return end
    local cr, cg, cb = self:GetBaseColor(ratio)
    render.SetMaterial(BEAM_MAT)
    local riseP = phase / PULSE.RISE_FRAC
    local zTop  = R * riseP
    local zBot  = math.max(0, zTop - PULSE.RISE_LEN)
    local a = PULSE.ALPHA * ratio * (0.6 + 0.4 * (1 - riseP))
    local base = (zBot <= 0.01) and src or (origin + Vector(0, 0, zBot))
    render.DrawBeam(base,
                    origin + Vector(0, 0, zTop),
                    PULSE.RISE_WIDTH, 0, 1, Color(cr, cg, cb, a))
end

-- ============================================================
-- RÉFRACTION : déforme l'arrière-plan vu à travers le dôme (champ de force)
-- ============================================================
-- Dessine une coque sphérique avec le shader Refract. Les UV défilent dans le
-- temps → la déformation ondule. À appeler AVANT les panneaux (capture le monde
-- opaque derrière, puis le bouclier bleu se pose par-dessus).
function ENT:DrawRefraction(origin, now, ratio)
    local amount = CV_REFRACT:GetFloat()
    if amount <= 0 then return end
    -- Visible UNIQUEMENT depuis l'extérieur : si la caméra est dans le dôme, la
    -- distorsion masquerait toute la vue extérieure → on ne la dessine pas.
    if EyePos():Distance(origin) <= self.SHIELD_RADIUS then return end
    local R = self.SHIELD_RADIUS
    refractMat:SetFloat("$refractamount", amount * ratio)
    render.SetMaterial(refractMat)

    local sx, sy = now * REFRACT.SCROLL_X, now * REFRACT.SCROLL_Y
    local sc     = REFRACT.UV_SCALE
    local twoPi  = 2 * math.pi

    mesh.Begin(MATERIAL_TRIANGLES, #self.panels)
    for _, p in ipairs(self.panels) do
        local v = p.v1
        mesh.Position(origin + v)
        mesh.TexCoord(0, (math.atan2(v.y, v.x) / twoPi) * sc + sx, ((v.z / R) * 0.5 + 0.5) * sc + sy)
        mesh.Color(255, 255, 255, 255); mesh.AdvanceVertex()
        v = p.v2
        mesh.Position(origin + v)
        mesh.TexCoord(0, (math.atan2(v.y, v.x) / twoPi) * sc + sx, ((v.z / R) * 0.5 + 0.5) * sc + sy)
        mesh.Color(255, 255, 255, 255); mesh.AdvanceVertex()
        v = p.v3
        mesh.Position(origin + v)
        mesh.TexCoord(0, (math.atan2(v.y, v.x) / twoPi) * sc + sx, ((v.z / R) * 0.5 + 0.5) * sc + sy)
        mesh.Color(255, 255, 255, 255); mesh.AdvanceVertex()
    end
    mesh.End()
end



-- Options historiques conservées ; le cache de rendu appartient à PP.UI.
local CV_HUD_RT=CreateClientConVar("hexashield_hud_rt","1",true,false,
    "Dessine le panneau du HUD dans une texture au lieu de le redessiner a chaque image.")
local CV_HUD_RT_HZ=CreateClientConVar("hexashield_hud_rt_hz","15",true,false,
    "Rafraichissements par seconde du panneau HUD en texture.")
local CV_HUD_RT_GAIN=CreateClientConVar("hexashield_hud_rt_gain","1",true,false,
    "Correction de luminosite du panneau HUD en texture. 1 = neutre.")

function ENT:DrawHologramHUD(origin,now,ratio)
    if EyePos():Distance(origin)>self.SHIELD_RADIUS or not (PP and PP.UI) then return end
    local tPrep=HexaCoreProfRunning and SysTime()
    local palisade=self:IsReactorMode()
    local host,regenPS,regenRatio,saturated=nil,0,0,false
    if palisade then
        local parent=self:GetParent()
        if IsValid(parent) and parent.GetLoad and parent.GetCoreHealth then host=parent end
        local load=host and math.Clamp(host:GetLoad(),0,1) or 0
        regenPS=self:RegenFromLoad(load)
        regenRatio=regenPS/math.max(1,self:GetRegenMax())
        saturated=load>=0.98
    end
    -- Même mesure et cadence qu'auparavant : brèches + stress moyen des panneaux.
    if not self.structNext or now>=self.structNext then
        self.structNext=now+0.2
        local nBreach,nTotal,sumStress=0,#self.panels,0
        for i=1,nTotal do
            local panel=self.panels[i]
            if panel.breachEnd and panel.breachEnd>now then nBreach=nBreach+1 end
            sumStress=sumStress+(panel.stress or 0)
        end
        local fraction=(nTotal-nBreach)/math.max(1,nTotal)
        local average=sumStress/math.max(1,nTotal)
        self.structBreach=nBreach
        self.structInteg=math.floor(math.Clamp(100*fraction*(1-0.6*average),0,100)+0.5)
    end
    local reservoir=self:GetRechargeReservoir()
    local data={
        palisade=palisade,energy=ratio,
        reserve=reservoir,reserveFraction=math.Clamp(reservoir/self.RECHARGE_RESERVOIR_MAX,0,1),
        blocked=self:GetNW2Int("CoralShieldBlocked",0),
        regen=regenPS,regenFraction=regenRatio,saturated=saturated,
        profile=palisade and self:GetFieldProfile().name or nil,
        core=host and math.Clamp(host:GetCoreHealth(),0,1) or nil,
        runtime=not palisade and math.floor(self:GetRemainingRuntime()+0.5) or nil,
        breaches=self.structBreach or 0,integrity=self.structInteg or 100,
        age=now-self:GetDeployTime()-DEPLOY_DURATION
    }
    if tPrep then HexaCoreProfMark("hud_prep",tPrep) end
    local tPanel=HexaCoreProfRunning and SysTime()
    PP.UI.World.ShieldTelemetry(self,origin,self:GetForward(),now,data,{
        cached=CV_HUD_RT:GetBool(),hz=CV_HUD_RT_HZ:GetFloat(),gain=CV_HUD_RT_GAIN:GetFloat()
    })
    if tPanel then HexaCoreProfMark("hud_panel",tPanel) end
end

]================]

