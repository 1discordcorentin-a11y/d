-- oink.industries
-- lua source: addons/pp_events/lua/weapons/gmod_tool/stools/pp_minievent_drone_path.lua
TOOL.Category = "Projet Patate"
TOOL.Name = "Trajectoire du drone"
TOOL.Command = nil
TOOL.ConfigName = ""
TOOL.ClientConVar = {
    height = "0"
}

if CLIENT then
    language.Add("tool.pp_minievent_drone_path.name", "Trajectoire du drone")
    language.Add("tool.pp_minievent_drone_path.desc", "Enregistre les points de début et de fin du drone pour la carte actuelle")
    language.Add("tool.pp_minievent_drone_path.0", "Gauche pour placer le départ · Droite pour placer l’arrivée · R efface les deux points")
end

local function allowed(owner)
    if not IsValid(owner) or not PPMiniEvents or not isfunction(PPMiniEvents.HasDomainPermission) then return false end
    local samCfg = PPMiniEvents.Config and PPMiniEvents.Config.SAM or {}
    local permission = samCfg.PathPermission or "pp_minievent_path"
    local ok, result = pcall(PPMiniEvents.HasDomainPermission, owner, permission)
    return ok and result == true
end

local function selectedPosition(tool, trace)
    local height = math.Clamp(tool:GetClientNumber("height", 0), -4096, 8192)
    return trace.HitPos + Vector(0, 0, height)
end

function TOOL:LeftClick(trace)
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) or not trace or not trace.Hit then return false end
    local ok, result = PPMiniEvents.SetDronePathPoint(owner, "start", selectedPosition(self, trace))
    owner:ChatPrint(ok and "[Mini-événements] Point de DÉBUT enregistré." or ("[Mini-événements] " .. tostring(result)))
    return ok
end

function TOOL:RightClick(trace)
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) or not trace or not trace.Hit then return false end
    local ok, result = PPMiniEvents.SetDronePathPoint(owner, "finish", selectedPosition(self, trace))
    owner:ChatPrint(ok and "[Mini-événements] Point de FIN enregistré." or ("[Mini-événements] " .. tostring(result)))
    return ok
end

function TOOL:Reload()
    if CLIENT then return true end
    local owner = self:GetOwner()
    if not allowed(owner) then return false end
    local ok,reason = PPMiniEvents.ClearDronePath(owner)
    owner:ChatPrint(ok and "[Mini-événements] Trajectoire personnalisée effacée pour cette carte."
        or ("[Mini-événements] " .. tostring(reason or "La suppression a échoué.")))
    return ok
end

function TOOL:Think()
    if CLIENT then return end
    local owner = self:GetOwner()
    if not allowed(owner) or (self.NextPathSync or 0) > CurTime() then return end
    self.NextPathSync = CurTime() + 1
    if PPMiniEvents.SendDronePath then PPMiniEvents.SendDronePath(owner) end
end

if SERVER then
    hook.Add("CanTool", "PPMiniEvents_RestrictPathTool", function(ply, _, toolMode)
        if toolMode == "pp_minievent_drone_path" and not allowed(ply) then return false end
    end)
end

function TOOL.BuildCPanel(panel)
    panel:AddItem(PP.UI.Tools.Form("Trajectoire du drone",
        "Deux points persistants par carte. Visez le terrain puis ajustez la hauteur relative.",{
        {id="height",type="number",label="Hauteur par rapport au point visé (unités)",min=-4096,max=8192,
            read=function() return GetConVar("pp_minievent_drone_path_height"):GetFloat() end,
            changed=function(value) RunConsoleCommand("pp_minievent_drone_path_height",tostring(value)) end}
    },{
        "Gauche : apparition / début. Droit : disparition / fin.",
        "R : supprimer la trajectoire de cette carte."
    }))
end

if CLIENT then
    PPMiniEvents = PPMiniEvents or {}
    PPMiniEvents.ClientDronePath = PPMiniEvents.ClientDronePath or {}

    net.Receive("PPMiniEvents_PathSync", function()
        local hasStart = net.ReadBool()
        local startPos = hasStart and net.ReadVector() or nil
        local hasFinish = net.ReadBool()
        local finishPos = hasFinish and net.ReadVector() or nil
        PPMiniEvents.ClientDronePath = { start = startPos, finish = finishPos }
    end)

    local function toolIsActive()
        local ply = LocalPlayer()
        if not IsValid(ply) then return false end
        local weapon = ply:GetActiveWeapon()
        return IsValid(weapon) and weapon:GetClass() == "gmod_tool" and weapon:GetMode() == "pp_minievent_drone_path"
    end

    hook.Add("PostDrawTranslucentRenderables", "PPMiniEvents_DrawDronePath", function(depth,sky)
        if depth or sky or not toolIsActive() then return end
        local path=PPMiniEvents.ClientDronePath or {}
        PP.UI.Tools.Route(path.start,path.finish)
    end)

    hook.Add("HUDPaint", "PPMiniEvents_LabelDronePath", function()
        if not toolIsActive() then return end
        local path=PPMiniEvents.ClientDronePath or {}
        for key,pos in pairs(path) do
            local startPoint=key=="start"
            PP.UI.Tools.Marker(pos,startPoint and "Début du drone" or "Fin du drone",nil,startPoint and "success" or "amber","pin")
        end
    end)
end

