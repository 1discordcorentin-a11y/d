-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/quality/entries/client/cl_pp_lvs_camera.lua
PPLVSCamera = PPLVSCamera or {}
local C = PPLVSCamera
C.Wrapped = C.Wrapped or setmetatable({}, {__mode = "k"})

function C.FitDistance(vehicle, fov)
    local mins, maxs = vehicle:OBBMins(), vehicle:OBBMaxs()
    local half = (maxs - mins):Length() * .5
    local vertical = math.atan(math.tan(math.rad(math.Clamp(fov or 90, 35, 120) * .5)) * ScrH() / math.max(1, ScrW()))
    return math.Clamp((half + 24) / math.max(.15, math.sin(vertical) * .85), 150, 6500)
end

function C.Adjust(vehicle, ply, pos, pod, view)
    if not istable(view) or not isvector(view.origin) or not IsValid(pod)
        or not pod:GetThirdPersonMode() or view.drawviewer == false then return view end
    local distance = C.FitDistance(vehicle, view.fov) * math.Clamp(1 + pod:GetCameraDistance(), .05, 11)
    local offset = view.origin - pos
    local length = offset:Length()
    if length >= distance then return view end
    local direction = length > 1 and offset / length or -view.angles:Forward()
    local tr = util.TraceHull({start = pos, endpos = pos + direction * distance,
        mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), mask = MASK_SOLID,
        filter = function(ent)
            local class = ent:GetClass()
            return ent ~= vehicle and ent ~= pod and ent ~= ply and not ent.LVS and not ent:IsVehicle()
                and not class:StartWith("prop_physics") and not class:StartWith("prop_dynamic")
                and not class:StartWith("prop_ragdoll") and not class:StartWith("gmod_")
                and not class:StartWith("lvs_") and not ent:IsPlayer()
        end})
    if not tr.StartSolid and (tr.HitPos - pos):Length() > length then
        view.origin = tr.HitPos + (tr.Hit and tr.HitNormal * 4 or vector_origin)
    end
    return view
end

function C.Install(ent)
    if not IsValid(ent) or not ent.LVS or not isfunction(ent.LVSCalcView) or C.Wrapped[ent.LVSCalcView] then return end
    local original = ent.LVSCalcView
    local wrapper = function(self, ply, pos, angles, fov, pod, ...)
        local view = original(self, ply, pos, angles, fov, pod, ...)
        return C.Adjust(self, ply, pos, pod, view)
    end
    C.Wrapped[wrapper] = true
    ent.LVSCalcView = wrapper
end

local function discover()
    for _, ent in ipairs(ents.GetAll()) do C.Install(ent) end
end
hook.Add("OnEntityCreated", "PPLVS.CameraFit", function(ent) timer.Simple(0, function() C.Install(ent) end) end)
hook.Add("InitPostEntity", "PPLVS.CameraFit", discover)
hook.Add("OnReloaded", "PPLVS.CameraFit", discover)
timer.Create("PPLVS.CameraFit", 3, 0, discover)

return true

