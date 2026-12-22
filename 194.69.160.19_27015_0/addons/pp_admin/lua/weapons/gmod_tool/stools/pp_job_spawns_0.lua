-- oink.industries
-- lua source: addons/pp_admin/lua/weapons/gmod_tool/stools/pp_job_spawns.lua
TOOL.Category = "Projet Patate"
TOOL.Name = "Points d'apparition des branches"
TOOL.Command = nil
TOOL.ConfigName = ""
TOOL.ClientConVar = {
    spawn_key = "branch:sans_affectation"
}

if CLIENT then
    language.Add("tool.pp_job_spawns.name", "Points d'apparition des branches")
    language.Add("tool.pp_job_spawns.desc", "Configure les points d'apparition par branche et par affectation temporaire")
    language.Add("tool.pp_job_spawns.0", "Clic gauche : définir • Clic droit : supprimer • Recharger : tester")
end

if CLIENT then
    PPChar.ClientJobSpawns = PPChar.ClientJobSpawns or {}
    net.Receive("ADC_PP_JobSpawnsSync", function()
        PPChar.ClientJobSpawns = net.ReadTable() or {}
    end)
end

local function selectedKey(tool)
    return string.Trim(tostring(tool:GetClientInfo("spawn_key") or ""))
end

local function allowed(owner)
    return IsValid(owner) and Aden_DC and Aden_DC.HasProjectPermission and Aden_DC:HasProjectPermission(owner, "spawn_tool")
end

function TOOL:LeftClick(trace)
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) then return false end
    if not trace or not trace.Hit then return false end

    local position = trace.HitPos + trace.HitNormal * 4
    local angle = Angle(0, owner:EyeAngles().y, 0)
    local key = selectedKey(self)
    local ok, result = PPChar.SetConfiguredSpawn(owner, key, position, angle)
    if ok then hook.Run("PPChar.JobSpawnChanged", owner, "save", key, position) end
    owner:ChatPrint(ok and ("[Apparitions] Point enregistré : " .. result) or ("[Apparitions] " .. tostring(result)))
    return ok
end

function TOOL:RightClick()
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) then return false end
    local key = selectedKey(self)
    local ok, result = PPChar.RemoveConfiguredSpawn(owner, key)
    if ok then hook.Run("PPChar.JobSpawnChanged", owner, "remove", key) end
    owner:ChatPrint(ok and ("[Apparitions] Point supprimé : " .. result) or ("[Apparitions] " .. tostring(result)))
    return ok
end

function TOOL:Reload()
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) then return false end
    local position, angle = PPChar.GetConfiguredSpawn(selectedKey(self))
    if not position then
        owner:ChatPrint("[Apparitions] Aucun point configuré pour cette sélection.")
        return false
    end
    owner:SetPos(position)
    owner:SetEyeAngles(Angle(0, angle.y, 0))
    owner:SetLocalVelocity(vector_origin)
    return true
end

function TOOL:Think()
    if CLIENT then return end
    local owner = self:GetOwner()
    if not allowed(owner) or (self.NextSpawnSync or 0) > CurTime() then return end
    self.NextSpawnSync = CurTime() + 1
    if PPChar.SendConfiguredSpawns then PPChar.SendConfiguredSpawns(owner) end
end

if SERVER then
    hook.Add("CanTool", "ADC_PP_RestrictJobSpawnTool", function(ply, _, toolMode)
        if toolMode ~= "pp_job_spawns" then return end
        if not allowed(ply) then return false end
    end)
end

local function sortedSpawnChoices()
    local choices = {}
    for _, branch in ipairs(Aden_DC.Branches or {}) do
        choices[#choices + 1] = {
            label = "Branche : " .. tostring(branch.name or branch.id),
            key = "branch:" .. tostring(branch.id)
        }
    end
    for _, job in ipairs(Aden_DC.JobList or {}) do
        if job.event_temp then
            choices[#choices + 1] = {
                label = "Événement : " .. tostring(job.name or job.id),
                key = "event:" .. tostring(job.id)
            }
        end
    end
    table.sort(choices, function(a, b) return a.label < b.label end)
    return choices
end

local function buildSpawnPanel(panel)
    PPChar.JobSpawnToolPanel = panel
    panel:ClearControls()
    panel:AddItem(PP.UI.Tools.Form("Points d’apparition",
        "Un point par branche principale, indépendant de la spécialisation et du grade.",{
        {id="spawn_key",type="choice",label="Branche ou affectation",placeholder="Choisir une affectation",
            choices=sortedSpawnChoices(),
            read=function() return GetConVar("pp_job_spawns_spawn_key"):GetString() end,
            changed=function(value) RunConsoleCommand("pp_job_spawns_spawn_key",tostring(value or "branch:sans_affectation")) end},
        {id="refresh",type="action",label="Actualiser la liste",icon="refresh",run=function() buildSpawnPanel(panel) end}
    },{
        "Les jobs temporaires d’événement ont leur propre point ; ils apparaissent automatiquement dans la liste.",
        "Gauche : enregistrer au point visé. Droit : supprimer la sélection. R : se téléporter pour tester."
    }))
end

TOOL.BuildCPanel = buildSpawnPanel

if CLIENT then
    hook.Add("PPChar_EventJobsUpdated", "ADC_PP_RefreshJobSpawnToolPanel", function()
        local panel = PPChar.JobSpawnToolPanel
        if IsValid(panel) then timer.Simple(0, function() if IsValid(panel) then buildSpawnPanel(panel) end end) end
    end)

    local function toolIsActive()
        local ply = LocalPlayer()
        if not IsValid(ply) then return false end
        local weapon = ply:GetActiveWeapon()
        return IsValid(weapon) and weapon:GetClass() == "gmod_tool" and weapon:GetMode() == "pp_job_spawns"
    end

    local function decodePosition(data)
        local value = istable(data) and data.position or nil
        if not istable(value) then return nil end
        return Vector(tonumber(value.x) or 0, tonumber(value.y) or 0, tonumber(value.z) or 0)
    end

    hook.Add("PostDrawTranslucentRenderables", "ADC_PP_DrawConfiguredJobSpawns", function(depth,sky)
        if depth or sky or not toolIsActive() then return end
        for key, data in pairs(PPChar.ClientJobSpawns or {}) do
            local pos = decodePosition(data)
            if not pos then continue end
            PP.UI.Tools.Spawn(pos,angle_zero,string.StartWith(tostring(key),"event:") and "amber" or "secondary")
        end
    end)

    hook.Add("HUDPaint", "ADC_PP_LabelConfiguredJobSpawns", function()
        if not toolIsActive() then return end
        for key, data in pairs(PPChar.ClientJobSpawns or {}) do
            local pos = decodePosition(data)
            if not pos then continue end
            PP.UI.Tools.Marker(pos+Vector(0,0,82),string.Replace(tostring(key),":"," : "),nil,"secondary","pin")
        end
    end)
end

