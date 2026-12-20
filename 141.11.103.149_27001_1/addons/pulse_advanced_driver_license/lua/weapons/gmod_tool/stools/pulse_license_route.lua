-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/weapons/gmod_tool/stools/pulse_license_route.lua
--[[-------------------------------------------------------------------------
    Outil administrateur : placement des parcours d'examen en jeu
    Clic gauche : ajouter un point de passage à l'endroit visé
    Clic droit  : définir le point de départ (orienté dans votre direction)
    Recharger   : supprimer le dernier point
---------------------------------------------------------------------------]]

TOOL.Category = "Pulse RP"
TOOL.Name = "#tool.pulse_license_route.name"
TOOL.Command = nil
TOOL.ConfigName = ""
TOOL.ClientConVar = { cat = "b" }

TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if CLIENT then
    language.Add("tool.pulse_license_route.name", "Parcours d'examen (permis)")
    language.Add("tool.pulse_license_route.desc", "Place le départ et les points de passage de l'examen de conduite")
    language.Add("tool.pulse_license_route.left", "Ajouter un point de passage")
    language.Add("tool.pulse_license_route.right", "Définir le point de départ (orienté selon votre regard)")
    language.Add("tool.pulse_license_route.reload", "Supprimer le dernier point de passage")
end

local function Allowed(ply)
    if not PulseDL or not PulseDL.HasAdminPerm(ply, "config") then
        if SERVER and PulseDL then PulseDL.Notify(ply, "Outil réservé aux administrateurs (droit « config »).", "error") end
        return false
    end
    return true
end

local function Run(tool, op, value)
    if CLIENT then return true end
    local ply = tool:GetOwner()
    if not Allowed(ply) then return false end
    local cat = PulseDL.Read.Id(tool:GetClientInfo("cat"))
    if not PulseDL.GetCategory(cat) then
        PulseDL.Notify(ply, "Choisissez une catégorie valide dans le menu de l'outil.", "error")
        return false
    end
    local ok, msg = PulseDL.RouteOperation(ply, cat, op, 0, value)
    PulseDL.Notify(ply, "[" .. PulseDL.CategoryName(cat) .. "] " .. msg, ok and "success" or "error")
    PulseDL.SendAdminRoutes(ply)
    return ok
end

function TOOL:LeftClick(tr)
    if not tr.Hit then return false end
    return Run(self, "add_at", tr.HitPos)
end

function TOOL:RightClick(tr)
    if not tr.Hit then return false end
    return Run(self, "start_at", tr.HitPos)
end

function TOOL:Reload()
    return Run(self, "undo")
end

function TOOL:Deploy()
    if SERVER and PulseDL and PulseDL.HasAdminPerm(self:GetOwner(), "config") then
        PulseDL.SendAdminRoutes(self:GetOwner())
    end
end

function TOOL:DrawHUD()
    if not PulseDL then return end
    local S = PulseDL.S
    local cat = self:GetClientInfo("cat")
    local text = "Parcours : " .. PulseDL.CategoryName(cat)
    local r = PulseDL.RoutePreview and PulseDL.RoutePreview[cat]
    if r then text = text .. "   •   " .. #(r.cps or {}) .. " point(s)" .. (r.start and "   •   départ défini" or "   •   pas de départ") end
    surface.SetFont("PulseDL.16b")
    local tw = surface.GetTextSize(text) + S(30)
    draw.RoundedBox(S(8), (ScrW() - tw) / 2, S(20), tw, S(36), Color(14, 16, 22, 220))
    draw.SimpleText(text, "PulseDL.16b", ScrW() / 2, S(38), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function TOOL.BuildCPanel(panel)
    panel:Help("Placez le parcours de l'examen pratique pour la catégorie choisie. Les données sont enregistrées immédiatement (par carte).")
    local combo = panel:ComboBox("Catégorie", "pulse_license_route_cat")
    if PulseDL then
        for _, c in ipairs(PulseDL.Categories) do combo:AddChoice(c.name .. " (" .. c.id .. ")", c.id) end
    end
    panel:Help("Clic gauche : point de passage\nClic droit : départ (le véhicule sera orienté dans la direction de votre regard)\nR : supprimer le dernier point")
    panel:Help("Le point de retour, les limitations par point et la suppression se gèrent dans /adminpermis > Parcours.")
    panel:Button("Ouvrir le panel d'administration", "pulse_dl_admin")
end

