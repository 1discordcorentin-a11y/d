-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_pp_combat.lua
-- Dégâts PvP d'une détente entière, sans protection, avant perforation.
-- Torse et tête à la portée initiale. Les deux valeurs optionnelles donnent
-- les dégâts à distance. Sinon la courbe de chaque canon reste celle d'ARC9.
-- Référence de 200 PV. Les cycles mesurés incluent verrou, pompe et rafales.
local targets = {
    ar_ak47           = {11.4, 19.79},
    ar_an94           = {10.78, 19.79},
    ar_asval          = {9.8, 16.9},
    ar_cr56amax       = {9.73, 17.92},
    ar_fal            = {15.94, 28.85},
    ar_famas          = {9.73, 16.37},
    ar_grau556        = {8.49, 15.06},
    ar_kilo141        = {8.15, 15.06},
    ar_m13            = {7.5, 13.75},
    ar_m4             = {8.2, 14.27},
    ar_oden           = {14.76, 25.03},
    ar_ram7           = {7.85, 14.17},
    ar_scar           = {10.78, 19.79},
    lm_bruenmk9       = {7.83, 13.95},
    lm_finn           = {9.28, 16.37},
    lm_holger         = {8.49, 15.06},
    lm_m91            = {8.87, 16.37},
    lm_mg34           = {7.01, 12.99},
    lm_minigun        = {3.6, 6.62},
    lm_pkm            = {7.83, 13.95},
    lm_raal           = {10.78, 19.79},
    lm_sa86           = {9.73, 17.92},
    mm_kar98k         = {107, 177, 99, 180},
    mm_m14            = {26, 46, 21, 39},
    mm_mk2            = {74, 128, 63, 113},
    mm_sks            = {23, 43, 17, 33},
    mm_spr208         = {110, 181, 101, 186},
    pi_357            = {42, 78},
    pi_50gs           = {32, 59},
    pi_m19            = {14.76, 30.53},
    pi_m1911          = {26.5, 47},
    pi_renetti        = {14.76, 30.53},
    pi_sykov          = {17.9, 30.5},
    pi_x16            = {16.65, 29.3},
    sh_725            = {138, 206},
    sh_jak12          = {49, 76},
    sh_model680       = {128, 192},
    sh_origin12       = {55, 84},
    sh_r90            = {84, 127},
    sh_vlk            = {113, 169},
    sm_aug            = {8.45, 15.4},
    sm_bizon          = {11.4, 22.1},
    sm_cx9            = {6.9, 13.2, 4.9, 9.3},
    sm_iso            = {9.8, 16.16},
    sm_mp5            = {8.49, 15.06},
    sm_mp7            = {8.49, 15.06},
    sm_p90            = {8.15, 15.06},
    sm_striker45      = {12.08, 22.1},
    sm_uzi            = {12.08, 22.1},
    sm_vector         = {8.15, 13.61},
    sn_ax50           = {122, 189, 117, 224},
    sn_hdr            = {135, 192, 132, 238},
    sn_rytec          = {46, 83, 45, 81},
    sn_svd            = {29, 53, 28, 51},
}

local roundFamilies = {ar = true, lm = true, pi = true, sm = true}
local profiles = {}
for name, profile in pairs(targets) do
    profiles["arc9_cod2019_" .. name] = profile
end

local function interval(rpm, mode, delay, trigger)
    local step = 60 / math.max(1, rpm)
    if mode == 1 then return step + trigger end
    if mode > 1 then return (step * (mode - 1) + (delay or 0) + trigger) / mode end

    return step
end

-- Cache d'instance réinitialisé par ARC9 lors des changements de montage
-- et de mode de tir. Pas de parcours d'accessoires par projectile.
local function calibration(weapon)
    local class = weapon:GetClass()
    local profile = profiles[class]
    if not profile then return false end

    local head = weapon.BodyDamageMults[HITGROUP_HEAD] or 1
    local chest = weapon.BodyDamageMults[HITGROUP_CHEST] or 1
    local near, far = weapon.DamageMax, weapon.DamageMin
    local factor = 1
    local rpm = weapon:GetProcessedValue("RPM", true)
    local mode = weapon:GetCurrentFiremode()
    local stock = weapon.Firemodes[1]
    local changed = rpm ~= weapon.RPM or mode ~= stock.Mode
    local step = 60 / rpm
    if class == "arc9_cod2019_ar_ak47" and weapon:GetProcessedValue("DistributeDamage", true) then
        -- Conversion 12/70 de l'AK, équivalente à l'Origin 12.
        profile, near, head, chest = targets.sh_origin12, 96, 1.2, 1
    elseif changed then
        local trigger = weapon.TriggerDelay and weapon.TriggerDelayTime or 0
        local initial = interval(weapon.RPM, stock.Mode, stock.PostBurstDelay or 0, trigger)
        step = interval(rpm, mode, weapon:GetProcessedValue("PostBurstDelay", true), trigger)
        -- Garde le compromis du calibre tout en bornant le gain de DPS,
        -- notamment pour les conversions automatiques des pistolets.
        local power = initial / step * weapon:GetProcessedValue("DamageMax", true) / near
        if power > 0 then
            -- Le tir sélectif au coup par coup nécessite de relâcher la détente.
            -- Les conversions à dix cartouches passent aussi par ce chemin.
            local single = mode == 1 and stock.Mode ~= 1
            local floor = single and 1 or .86
            factor = math.min(single and 1.46 or 1.25, math.Clamp(power, floor, 1.08) / power)
        end
    end

    local blast = weapon:GetProcessedValue("ExplosionDamage", true)
    if blast > 0 then
        -- Les balles HE ont un impact et une seconde composante de zone.
        factor = .8 * near / math.max(1, weapon:GetProcessedValue("DamageMax", true))
    end

    -- Les balles spéciales conservent leur compromis de portée. Les valeurs
    -- PPPlayerRound sont relatives aux dégâts déjà modifiés de la cartouche.
    local round, threshold
    if roundFamilies[string.sub(class, 14, 15)] and weapon:GetProcessedValue("Num", true) == 1 then
        round = weapon:GetValue("PPPlayerRound")
        if round or changed then
            -- À la conversion, ARC9 recharge sans cartouche supplémentaire en chambre.
            -- Aucun bonus pour les petites rafales capables de vider le chargeur
            -- en moins de 1,12 s. Aucun calcul basé sur la vie réelle de la cible.
            local size = math.Round(weapon:GetValue("ClipSize") or 0)
            if (size - 1) * step >= 1.12 then threshold = 200.45 / size end
        end
    end

    return {
        round = round, threshold = threshold,
        torso = factor / chest, head = factor / head, near = near, far = far,
        profile = profile, sniper = string.StartWith(class, "arc9_cod2019_sn_")
    }
end

function SWEP:PPScalePlayerHit(damage, hitGroup, range)
    local cache = self.PV_CacheLong
    local data = cache.PPPlayerHit
    if data == nil then
        data = calibration(self)
        cache.PPPlayerHit = data
    end
    if not data then return damage end

    local head = hitGroup == HITGROUP_HEAD and not ARC9.NoBodyPartsDamageMults
    local factor = head and data.head or data.torso
    local i = head and 2 or 1
    local curve = data.profile
    if not curve[3] and not data.round and not data.threshold then
        return damage * factor * curve[i] / data.near
    end

    -- Conserve les écarts dus aux munitions, au nombre de plombs et aux
    -- accessoires. Les fusils de précision atteignent leur optimum à 100 m.
    local delta = (curve[3] or data.round) and self:GetDamageDeltaAtRange(range)
    local value = damage * factor
    if curve[3] then
        local base = Lerp(delta, data.near, data.far)
        local progress = data.sniper and math.Clamp((range * ARC9.HUToM - 20) / 80, 0, 1) or delta
        value = value * Lerp(progress, curve[i], curve[i + 2]) / base
    else
        value = value * curve[i] / data.near
    end

    if data.round then value = value * Lerp(delta, data.round[1], data.round[2]) end
    if data.threshold and hitGroup == HITGROUP_CHEST and value < data.threshold then
        -- Lissage des rechargements à une balle près. Les pertes de puissance
        -- après traversée d'un obstacle sont appliquées ensuite, intégralement.
        value = math.min(value * 1.1, data.threshold)
    end
    return value
end

