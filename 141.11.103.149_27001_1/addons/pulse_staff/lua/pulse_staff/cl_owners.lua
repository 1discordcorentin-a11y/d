-- oink.industries
-- lua source: addons/pulse_staff/lua/pulse_staff/cl_owners.lua
if SERVER then return end

-- ============================================================
--  PULSE STAFF  |  Noms des propriétaires (props, portes, véhicules)
--  Masqués pour TOUT LE MONDE, visibles uniquement en mode staff.
--    1) FPP      : "Owner : pseudo" sur les props (milieu gauche de l'écran)
--    2) DarkRP   : "Possédé par ..." sur les portes et véhicules
--                  -> remplacé par "À louer" / "Déjà possédé"
-- ============================================================
PulseStaff = PulseStaff or {}

-- Textes affichés aux joueurs (1 ou 2 mots) et leur couleur (gris)
local TXT = {
    free  = "À louer",
    owned = "Possédé",
}
local GRAY = Color(170, 170, 170)

local function StaffOn()
    local me = LocalPlayer()
    return IsValid(me) and me:GetNWBool("PulseStaffOn", false)
end

-- ------------------------------------------------------------
--  1) FPP : on enveloppe le hook d'origine
-- ------------------------------------------------------------
local function PatchFPP()
    if not PulseStaff.FPPOriginal then
        local fn = (hook.GetTable()["HUDPaint"] or {})["FPP_HUDPaint"]
        if not isfunction(fn) then return false end
        PulseStaff.FPPOriginal = fn
    end

    hook.Add("HUDPaint", "FPP_HUDPaint", function(...)
        if not StaffOn() then return end
        return PulseStaff.FPPOriginal(...)
    end)
    return true
end

-- FPP peut se charger après nous : on réessaie jusqu'à 30 s
timer.Create("PulseStaff_PatchFPPOwner", 1, 30, function()
    if PatchFPP() then timer.Remove("PulseStaff_PatchFPPOwner") end
end)

-- ------------------------------------------------------------
--  2) Portes et véhicules DarkRP
--  DarkRP appelle ce hook avant d'afficher les infos : renvoyer true
--  annule son affichage (celui avec les noms), on dessine le nôtre.
--  En mode staff on ne fait rien -> affichage DarkRP normal, avec noms.
-- ------------------------------------------------------------
hook.Add("HUDDrawDoorData", "PulseStaff_HideOwners", function(ent)
    if StaffOn() then return end
    if not IsValid(ent) or not ent.isKeysOwnable then return end

    -- cas où DarkRP n'affiche aucun nom de joueur : on laisse faire
    if ent.getKeysNonOwnable and ent:getKeysNonOwnable() then return end
    if ent.getKeysDoorTeams and ent:getKeysDoorTeams() then return end
    if ent.getKeysDoorGroup and ent:getKeysDoorGroup() then return end

    local owned = ent:isKeysOwned()
    if not owned and ent.getKeysCoOwners then
        owned = next(ent:getKeysCoOwners() or {}) ~= nil
    end

    local lines = {}
    local title = ent.getKeysTitle and ent:getKeysTitle()
    if title and title ~= "" then lines[#lines + 1] = { title, GRAY } end
    lines[#lines + 1] = { owned and TXT.owned or TXT.free, GRAY }

    local x, y = ScrW() / 2, ScrH() / 2
    for i, l in ipairs(lines) do
        draw.SimpleTextOutlined(l[1], "TargetID", x, y + (i - 1) * 20, l[2],
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 255))
    end

    return true
end)
