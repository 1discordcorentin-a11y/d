-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/sh_markers.lua
return function(context)
local PF, SafeCall, StartsWith = context.PF, context.SafeCall, context.StartsWith
local GetCharacterInfo, SafeTrim, SanitizeWaypointName = context.GetCharacterInfo, context.SafeTrim, context.SanitizeWaypointName
function PF.IsMarker(ent)
    return IsValid(ent) and PF.Config.WaypointClasses[tostring(ent:GetClass() or "")] == true
end

function PF.GetMarkerName(ent)
    if not IsValid(ent) then return "Balise" end
    if ent.GetWaypointName then
        local ret = SafeCall(function(e) return e:GetWaypointName() end, ent)
        if tostring(ret or "") ~= "" then return tostring(ret) end
    end
    local nw = tostring(ent:GetNWString("WaypointName", "") or "")
    if nw ~= "" then return nw end
    return "Balise"
end

function PF.GetMarkerOwner(ent)
    if not IsValid(ent) then return nil end
    if ent.GetWPOwner then
        local ret = SafeCall(function(e) return e:GetWPOwner() end, ent)
        if IsValid(ret) then return ret end
    end
    local nw = ent:GetNWEntity("WPOwner")
    if IsValid(nw) then return nw end
    return nil
end

function PF.GetMarkerWorldPos(ent)
    if not IsValid(ent) then return vector_origin end
    if ent.WorldSpaceCenter then
        local ok, pos = pcall(function(e) return e:WorldSpaceCenter() end, ent)
        if ok and isvector(pos) then return pos end
    end
    return ent:GetPos()
end

function PF.IterMarkers()
    local out = {}
    for class in pairs(PF.Config.WaypointClasses or {}) do
        for _, ent in ipairs(ents.FindByClass(class)) do
            if IsValid(ent) and PF.IsMarker(ent) then out[#out + 1] = ent end
        end
    end
    return out
end

function PF.FindLookedMarker(ply, maxDistance, coneRadius)
    if not IsValid(ply) or not ply.EyePos or not ply.GetAimVector then return nil end

    maxDistance = tonumber(maxDistance or PF.Config.WaypointLookMaxDistance) or 20000
    coneRadius = tonumber(coneRadius or PF.Config.WaypointLookConeRadius) or 42

    local eye = ply:EyePos()
    local aim = ply:GetAimVector()
    local tr = util.TraceLine({
        start = eye,
        endpos = eye + aim * maxDistance,
        filter = ply
    })

    if IsValid(tr.Entity) and PF.IsMarker(tr.Entity) then return tr.Entity end
    if tr and tr.HitPos then
        for _, ent in ipairs(ents.FindInSphere(tr.HitPos, math.max(PF.Config.WaypointSearchRadius or 25, coneRadius))) do
            if PF.IsMarker(ent) then return ent end
        end
    end

    local best, bestScore
    local traceLimit = tr and tr.HitPos and eye:Distance(tr.HitPos) or maxDistance
    traceLimit = math.Clamp(traceLimit + coneRadius * 4, 128, maxDistance)

    for _, ent in ipairs(PF.IterMarkers()) do
        local pos = PF.GetMarkerWorldPos(ent)
        local to = pos - eye
        local forwardDist = to:Dot(aim)
        if forwardDist > 0 and forwardDist <= traceLimit then
            local closest = eye + aim * forwardDist
            local lateral = pos:Distance(closest)
            local allowed = math.max(coneRadius, forwardDist * 0.012)
            if lateral <= allowed then
                local score = lateral * 32 + forwardDist * 0.001
                if not bestScore or score < bestScore then
                    best, bestScore = ent, score
                end
            end
        end
    end

    return best
end

function PF.IsInvisible(ent)
    -- Le lecteur commun vérifie déjà le rendu, la transparence, les états
    -- réseau et le parent. Conserver la vérification locale pour un adaptateur.
    local hidden=PPSensors and PPSensors.Hidden
    if hidden then
        if hidden==PPSensors.DefaultHidden then return hidden(ent) end
        if hidden(ent) then return true end
    end
    if not IsValid(ent) then return true end
    if ent.GetNoDraw and ent:GetNoDraw() then return true end
    if ent.IsEffectActive and ent:IsEffectActive(EF_NODRAW) then return true end
    local col = ent.GetColor and ent:GetColor() or color_white
    if col and tonumber(col.a or 255) < 50 then return true end
    if ent.GetRenderMode and ent:GetRenderMode() == RENDERMODE_TRANSALPHA and col and tonumber(col.a or 255) <= 0 then return true end
    if ent.GetMaterial and tostring(ent:GetMaterial() or "") == "models/effects/vol_light001" then return true end
    return false
end
local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Balise Pathfinder - Projet Patate"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "WaypointName")
    self:NetworkVar("Entity", 0, "WPOwner")
    self:NetworkVar("Int", 0, "ColorType")
end

if SERVER then
    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end

    function ENT:Initialize()
        self:SetModel("models/props_junk/PopCan01a.mdl")
        self:SetNoDraw(false)
        self:SetNW2Bool("PP_PropCull_Exclude", true)
        self:DrawShadow(false)
        self:SetSolid(SOLID_NONE)
        self:SetMoveType(MOVETYPE_NONE)
    end
end

if CLIENT then
    function ENT:Draw()
        return false
    end
end

scripted_ents.Register(ENT, "pp_pathfinder_marker")

end

