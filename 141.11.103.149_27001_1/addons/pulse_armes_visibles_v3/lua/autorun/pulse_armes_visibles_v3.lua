-- oink.industries
-- lua source: addons/pulse_armes_visibles_v3/lua/autorun/pulse_armes_visibles_v3.lua
-- PULSE ARMES VISIBLES  (v3 - nouvelle méthode de rendu)
-- Si tu as l'arme sur toi, son modèle s'affiche à l'avant de ton personnage.
--
-- TEST = true :
--   * boule BLEUE + VALISE sur le côté du torse (toujours)
--   * boule ROUGE + PASTÈQUE à la place de l'arme quand tu as une des armes
--   * texte en haut à gauche avec l'état en direct
-- Quand ça marche, passe TEST à false pour afficher les vrais modèles.

if SERVER then
    AddCSLuaFile()
    return
end

local TEST = false

local PROP_VALISE   = "models/props_c17/SuitCase_Passenger_Physics.mdl"
local PROP_PASTEQUE = "models/props_junk/watermelon01.mdl"

-- Armes, par ordre de priorité (pos = décalage propre à l'arme, ex. Vector(0, 0, 3) = 3 unités plus haut)
local ARMES = {
    { class = "tfa_ins2_m4a1",       model = "models/weapons/tfa_ins2_m4a1/w_m4a1.mdl" },
    { class = "tfa_ins2_nova",       model = "models/weapons/tfa_ins2/w_nova.mdl", pos = Vector(0, 0, 9) },
}

-- Position sur le torse (x = devant, y = gauche, z = haut) et rotation
-- Angle(60, 90, 0) = canon vers le bas (incliné), crosse vers le haut
local POS = Vector(13, -1, -2)
local ANG = Angle(60, 90, 0)

local BONE = "ValveBiped.Bip01_Spine2"

-- Réglage en direct (optionnel)
local cv = {
    px = CreateClientConVar("cl_holster_px", "0", false, false),
    py = CreateClientConVar("cl_holster_py", "0", false, false),
    pz = CreateClientConVar("cl_holster_pz", "0", false, false),
    ap = CreateClientConVar("cl_holster_ap", "0", false, false),
    ay = CreateClientConVar("cl_holster_ay", "0", false, false),
    ar = CreateClientConVar("cl_holster_ar", "0", false, false),
}

concommand.Add("cl_holster_print", function()
    local p = POS + Vector(cv.px:GetFloat(), cv.py:GetFloat(), cv.pz:GetFloat())
    local a = ANG + Angle(cv.ap:GetFloat(), cv.ay:GetFloat(), cv.ar:GetFloat())
    print(("POS = Vector(%.1f, %.1f, %.1f)"):format(p.x, p.y, p.z))
    print(("ANG = Angle(%.0f, %.0f, %.0f)"):format(a.p, a.y, a.r))
end)

-- coupe l'ancienne version (v1/v2) si elle est encore installee quelque part
hook.Remove("PostPlayerDraw", "PulseArmesVisibles_Draw")

-- précharge les modèles
for _, a in ipairs(ARMES) do util.PrecacheModel(a.model) end
util.PrecacheModel(PROP_VALISE)
util.PrecacheModel(PROP_PASTEQUE)

-- =========================================================
--  OUTILS
-- =========================================================
local stats = { draws = 0, reason = "aucun dessin pour l'instant", armePos = nil }

local function Possede(ply)
    local set = {}
    for _, w in ipairs(ply:GetWeapons()) do
        if IsValid(w) then set[string.lower(w:GetClass())] = true end
    end
    return set
end

-- Direction du CORPS (pas de la tête) : calculée à partir de la ligne des épaules
local function YawCorps(ply)
    local bl = ply:LookupBone("ValveBiped.Bip01_L_UpperArm")
    local br = ply:LookupBone("ValveBiped.Bip01_R_UpperArm")

    if bl and br then
        local ml, mr = ply:GetBoneMatrix(bl), ply:GetBoneMatrix(br)
        if ml and mr then
            local right = mr:GetTranslation() - ml:GetTranslation()
            right.z = 0
            if right:LengthSqr() > 0.01 then
                right:Normalize()
                return Vector(0, 0, 1):Cross(right):Angle().y
            end
        end
    end

    return ply:GetAngles().y -- secours si le modèle n'a pas ces os
end

local function Origine(ply)
    local origin
    local bone = ply:LookupBone(BONE)
    if bone then
        local m = ply:GetBoneMatrix(bone)
        if m then origin = m:GetTranslation() end
    end
    return origin or (ply:GetPos() + Vector(0, 0, 50)), Angle(0, YawCorps(ply), 0)
end

local function Dessiner(model, lpos, lang, origin, base, couleur)
    local pos, ang = LocalToWorld(lpos, lang, origin, base)

    if TEST and couleur then
        render.SetColorMaterial()
        render.DrawSphere(pos, 3, 12, 12, couleur)
    end

    render.Model({ model = model, pos = pos, angle = ang })
    return pos
end

-- =========================================================
--  RENDU DE CHAQUE JOUEUR
-- =========================================================
local alertes = {}

local function DessinerJoueur(ply)
    local moi = (ply == LocalPlayer())

    if moi and not ply:ShouldDrawLocalPlayer() then
        stats.reason = "tu es en 1ere personne (corps non dessine)"
        return
    end
    if ply:IsDormant() or not ply:Alive() or ply:InVehicle() then
        if moi then stats.reason = "mort / en vehicule" end
        return
    end
    if ply:GetPos():DistToSqr(EyePos()) > 2000 * 2000 then return end

    local origin, base = Origine(ply)
    if moi then stats.draws = stats.draws + 1; stats.reason = "OK, dessin execute" end

    -- TEST : valise + boule bleue, toujours
    if TEST then
        Dessiner(PROP_VALISE, Vector(2, 14, -6), Angle(0, 0, 0), origin, base, Color(0, 120, 255))
    end

    -- première arme possédée qui n'est pas en main
    local possede = Possede(ply)
    local actif = IsValid(ply:GetActiveWeapon()) and string.lower(ply:GetActiveWeapon():GetClass()) or ""

    local arme
    for _, a in ipairs(ARMES) do
        if possede[a.class] and actif ~= a.class then
            arme = a
            break
        end
    end
    if not arme then return end

    local model = TEST and PROP_PASTEQUE or arme.model

    if not util.IsValidModel(model) then
        if not alertes[model] then
            alertes[model] = true
            print("[Armes visibles] MODELE INTROUVABLE : " .. model)
        end
        return
    end

    local lpos = POS + (arme.pos or vector_origin) + Vector(cv.px:GetFloat(), cv.py:GetFloat(), cv.pz:GetFloat())
    local lang = ANG + Angle(cv.ap:GetFloat(), cv.ay:GetFloat(), cv.ar:GetFloat())
    local pos = Dessiner(model, lpos, lang, origin, base, Color(255, 0, 0))
    if moi then stats.armePos = pos end
end

hook.Add("PostDrawOpaqueRenderables", "PulseArmesVisibles_Draw", function(bDepth, bSkybox, b3DSkybox)
    if bDepth or bSkybox or b3DSkybox then return end
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then DessinerJoueur(ply) end
    end
end)

-- =========================================================
--  TEXTE DE TEST
-- =========================================================
hook.Add("HUDPaint", "PulseArmesVisibles_HUD", function()
    if not TEST then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local poss = Possede(ply)
    local trouvees, toutes = {}, {}
    for _, a in ipairs(ARMES) do
        if poss[a.class] then trouvees[#trouvees + 1] = a.class end
    end
    for _, w in ipairs(ply:GetWeapons()) do toutes[#toutes + 1] = w:GetClass() end

    local y = 120
    local function txt(t, col)
        draw.SimpleTextOutlined(t, "DermaDefault", 20, y, col or color_white, 0, 0, 1, color_black)
        y = y + 16
    end

    txt("=== ARMES VISIBLES v3 (nouvelle version) === script charge : OUI", Color(255, 220, 0))
    txt("3e personne : " .. tostring(ply:ShouldDrawLocalPlayer()))
    txt("Armes detectees : " .. (#trouvees > 0 and table.concat(trouvees, ", ") or "AUCUNE"),
        #trouvees > 0 and Color(120, 255, 120) or Color(255, 80, 80))
    txt("Dessins executes sur toi : " .. stats.draws .. " | " .. stats.reason,
        stats.draws > 0 and Color(120, 255, 120) or Color(255, 80, 80))
    if stats.armePos then
        txt(("Position arme : %.0f %.0f %.0f | ta position : %.0f %.0f %.0f"):format(
            stats.armePos.x, stats.armePos.y, stats.armePos.z, ply:GetPos().x, ply:GetPos().y, ply:GetPos().z))
    end
    txt("Toutes tes armes : " .. table.concat(toutes, ", "))
    txt("Boule bleue = repere valise | boule rouge = repere arme", Color(255, 220, 0))
end)

print("[Armes visibles] v3 charge (TEST = " .. tostring(TEST) .. ")")

