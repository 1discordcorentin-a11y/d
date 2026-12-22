-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/compat/runtime/sh_smoke_collision.lua
local hookID = "ARC9_Smoke"

if CLIENT then
    hook.Add("ShouldCollide", hookID, function(first, second)
        if first.ARC9Smoke and not second:IsNPC() then return false end
        if second.ARC9Smoke and not first:IsNPC() then return false end
    end)
    return
end

if PP_Arc9TrackSmoke then return PP_Arc9TrackSmoke end

local clouds = {}
local function shouldCollide(first, second)
    if clouds[first] and not second:IsNPC() then return false end
    if clouds[second] and not first:IsNPC() then return false end
end

local function removeCloud(ent)
    clouds[ent] = nil
    if not next(clouds) then hook.Remove("ShouldCollide", hookID) end
end

local function trackCloud(ent)
    if not ent.ARC9Smoke or clouds[ent] then return end
    local first = not next(clouds)
    clouds[ent] = true
    ent:CallOnRemove(hookID, removeCloud)
    if first then hook.Add("ShouldCollide", hookID, shouldCollide) end
end

PP_Arc9TrackSmoke = trackCloud
hook.Remove("ShouldCollide", hookID)
for _, ent in ipairs(ents.GetAll()) do trackCloud(ent) end

return trackCloud

