-- oink.industries
-- lua source: addons/pp_events/lua/weapons/gmod_tool/stools/pp_minievent_fire_points.lua
TOOL.Category = "Projet Patate"
TOOL.Name = "Zones d'incendie"
TOOL.Command = nil
TOOL.ConfigName = ""
TOOL.ClientConVar = {
    zone = "zone1",
    required = "",
    require_mode = "any"
}

if CLIENT then
    language.Add("tool.pp_minievent_fire_points.name", "Zones d'incendie")
    language.Add("tool.pp_minievent_fire_points.desc", "Configure les départs de feu possibles pour la carte actuelle")
    language.Add("tool.pp_minievent_fire_points.0", "Gauche pour ajouter · Droite pour retirer le foyer proche · R ouvre la confirmation")
end

local function allowed(owner)
    if not IsValid(owner) or not PPMiniEvents or not isfunction(PPMiniEvents.HasDomainPermission) then return false end
    local samCfg = PPMiniEvents.Config and PPMiniEvents.Config.SAM or {}
    local permission = samCfg.FirePointPermission or "pp_minievent_fire_points"
    local ok, result = pcall(PPMiniEvents.HasDomainPermission, owner, permission)
    return ok and result == true
end

function TOOL:LeftClick(trace)
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) or not trace or not trace.Hit then return false end
    local ok, result = PPMiniEvents.AddFirePoint(
        owner,
        trace.HitPos + trace.HitNormal * 4,
        self:GetClientInfo("zone"),
        self:GetClientInfo("required"),
        self:GetClientInfo("require_mode")
    )
    owner:ChatPrint(ok and "[Mini-événements] Zone d'incendie ajoutée." or ("[Mini-événements] " .. tostring(result)))
    return ok
end

function TOOL:RightClick(trace)
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) or not trace or not trace.Hit then return false end
    local ok, result = PPMiniEvents.RemoveNearestFirePoint(owner, trace.HitPos)
    owner:ChatPrint(ok and "[Mini-événements] Zone d'incendie retirée." or ("[Mini-événements] " .. tostring(result)))
    return ok
end

function TOOL:Reload()
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) then return false end
    return PPMiniEvents.RequestPointClear(owner, "fire")
end

function TOOL:Deploy() if CLIENT then PPMiniEvents.SetFireEditorNeeded(true) end end
function TOOL:Holster() if CLIENT then PPMiniEvents.SetFireEditorNeeded(false) end end

if SERVER then
    hook.Add("CanTool", "PPMiniEvents_RestrictFirePointTool", function(ply, _, toolMode)
        if toolMode == "pp_minievent_fire_points" and not allowed(ply) then return false end
    end)
end

local function currentRequirements()
    local rule = PPMiniEvents.NormalizeFireRequirements(GetConVar("pp_minievent_fire_points_required"):GetString(),
        GetConVar("pp_minievent_fire_points_require_mode"):GetString())
    return rule or {mode = "any", selections = {}}
end

local function writeRequirements(rule)
    RunConsoleCommand("pp_minievent_fire_points_required", table.concat(rule.selections, ","))
    RunConsoleCommand("pp_minievent_fire_points_require_mode", rule.mode)
end

local function editRequirements()
    local UI = PP.UI
    local rule, selected = currentRequirements(), {}
    for _, key in ipairs(rule.selections) do selected[key] = true end
    local frame = UI.Graphite.Frame("Présence requise pour l'incendie", 720, 600)
    UI.Label(frame, "Choisis les branches ou spécialisations autorisant le déclenchement. Les joueurs AFK ne comptent jamais.", "caption", "secondary")
    local search = UI.Entry(frame, "Rechercher une branche ou une spécialisation")
    search:Dock(TOP)
    search:DockMargin(0, 0, 0, UI.Scale(12))
    local footer = UI.ActionStrip(frame, {
        {label = "Tout décocher", icon = "disabled", run = function()
            selected = {}
            for _, row in ipairs(frame.RequirementRows or {}) do row:SetChecked(false) end
        end},
        {label = "Annuler", icon = "close", run = function() frame:Remove() end},
        {label = "Valider", icon = "check", run = function()
            local selections = {}
            for key in pairs(selected) do selections[#selections + 1] = key end
            table.sort(selections)
            writeRequirements({mode = rule.mode, selections = selections})
            frame:Remove()
        end}
    })
    footer:Dock(BOTTOM)
    local scroll = UI.Scroll(frame)
    scroll:Dock(FILL)
    frame.RequirementRows = {}
    for _, choice in ipairs(PPMiniEvents.GetFireRequirementChoices()) do
        local row = UI.CheckRow(scroll, choice.label, function(checked) selected[choice.key] = checked and true or nil end)
        row:SetChecked(selected[choice.key] == true)
        row.RequirementLabel = string.lower(choice.label)
        frame.RequirementRows[#frame.RequirementRows + 1] = row
    end
    search.OnChange = function(entry)
        local query = string.lower(string.Trim(entry:GetValue()))
        for _, row in ipairs(frame.RequirementRows) do
            row:SetVisible(query == "" or string.find(row.RequirementLabel, query, 1, true) ~= nil)
        end
        scroll:InvalidateLayout(true)
    end
    frame.PPButtons = footer.PPButtons
end

local function loadZoneRequirements()
    local zone = string.lower(string.Trim(GetConVar("pp_minievent_fire_points_zone"):GetString()))
    for _, point in ipairs(PPMiniEvents.ClientFirePoints or {}) do
        if string.lower(point.zone) == zone then
            local rule = PPMiniEvents.NormalizeFireRequirements(point.requirements)
            if rule then writeRequirements(rule) return end
        end
    end
    notification.AddLegacy("Aucune condition disponible pour cette zone. Équipe l'outil pour actualiser ses points.", NOTIFY_ERROR, 5)
end

function TOOL.BuildCPanel(panel)
    local form = PP.UI.Tools.Form("Départs d’incendie",
        "Une zone est choisie au hasard. Un point brûle toujours ; chaque autre point a 50 % de chance de s’allumer.",{
        {id="zone",label="Identifiant de zone",
            read=function() return GetConVar("pp_minievent_fire_points_zone"):GetString() end,
            changed=function(value) RunConsoleCommand("pp_minievent_fire_points_zone",value) end},
        {id="require_mode",type="choice",label="Conditions de présence",
            choices={{label="Au moins une branche ou spécialisation sélectionnée",key="any"},
                {label="Toutes les branches et spécialisations sélectionnées",key="all"}},
            read=function() return GetConVar("pp_minievent_fire_points_require_mode"):GetString() end,
            changed=function(value) RunConsoleCommand("pp_minievent_fire_points_require_mode",value) end},
        {id="requirements",type="action",label="Choisir les branches et spécialisations",icon="squad",run=editRequirements},
        {id="load_requirements",type="action",label="Charger les conditions de cette zone",icon="refresh",run=loadZoneRequirements},
        {id="apply_requirements",type="action",label="Appliquer à cette zone existante",icon="check",run=function()
            net.Start("PPMiniEvents_FireRequirements")
            net.WriteString(GetConVar("pp_minievent_fire_points_zone"):GetString())
            net.WriteString(GetConVar("pp_minievent_fire_points_required"):GetString())
            net.WriteString(GetConVar("pp_minievent_fire_points_require_mode"):GetString())
            net.SendToServer()
        end}
    },{
        "Gauche : ajouter au point visé. Droit : retirer le point le plus proche.",
        "Les conditions s'appliquent à tous les points portant le même identifiant de zone.",
        "Sans sélection, la zone conserve son fonctionnement libre. Les zones non éligibles ne sont pas tirées au sort.",
        "R : demander confirmation avant d’effacer tous les points de cette carte."
    })
    local summary = PP.UI.Label(form, "", "caption", "muted")
    summary.Think = function(label)
        local rule = currentRequirements()
        label:SetText(#rule.selections == 0 and "Aucune présence particulière requise."
            or tostring(#rule.selections) .. " condition(s) sélectionnée(s) · joueurs actifs non-AFK uniquement.")
    end
    panel:AddItem(form)
end

if CLIENT then
    PPMiniEvents = PPMiniEvents or {}
    PPMiniEvents.ClientFirePoints = PPMiniEvents.ClientFirePoints or {}

    local function toolIsActive()
        if not PPMiniEvents.FireEditorClient or not PPMiniEvents.FireEditorClient:Ready() then return false end
        local ply = LocalPlayer()
        if not IsValid(ply) then return false end
        local weapon = ply:GetActiveWeapon()
        return IsValid(weapon) and weapon:GetClass() == "gmod_tool" and weapon:GetMode() == "pp_minievent_fire_points"
    end

    hook.Add("PostDrawTranslucentRenderables", "PPMiniEvents_DrawFirePoints", function(depth,sky)
        if depth or sky or not toolIsActive() then return end
        for _, point in ipairs(PPMiniEvents.ClientFirePoints or {}) do
            local pos = point.position
            if not isvector(pos) then continue end
            PP.UI.Tools.Point(pos,48,"amber",180)
        end
    end)

    hook.Add("HUDPaint", "PPMiniEvents_LabelFirePoints", function()
        if not toolIsActive() then return end
        for index, point in ipairs(PPMiniEvents.ClientFirePoints or {}) do
            local pos = point.position
            if not isvector(pos) then continue end
            PP.UI.Tools.Marker(pos,"Foyer #"..index,tostring(point.zone or "zone1"),"amber","fire")
        end
    end)
end

