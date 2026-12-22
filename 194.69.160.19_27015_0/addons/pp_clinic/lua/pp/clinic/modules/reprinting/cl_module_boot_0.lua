-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/reprinting/cl_module_boot.lua
local R=PPReprint
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI
function R.GetModuleBoot(name,elapsed) return U.ModuleBoot(name,elapsed) end
-- Tous les modules du HUD partagent le même état visuel pour cette image.
-- Les transitions, entrées et notifications continuent à lire l'état courant.
local frame, viewer, source, effect, progress, busy, mode
local function paintContext(ply)
    local current = FrameNumber()
    if current ~= frame or viewer ~= ply or source ~= R.GetHUDBootContext then
        effect, progress, busy, mode = R.GetHUDBootContext()
        frame, viewer, source = current, ply, R.GetHUDBootContext
    end
    return effect, progress, busy, mode
end
local function scaled(fn, ...)
    local hud = U.HUD
    if hud.WithScale and not hud.PaintContext then return hud.WithScale(fn, ...) end
    return fn(...)
end

local function finishSignal(previous, ok, ...)
    R.DrawingModule = previous
    if not ok then
        ErrorNoHalt("[PP Réimpression HUD] " .. tostring((...)) .. "\n")
        return
    end
    return ...
end
local function signal(name, strength, elapsed, printing, context, fn, ...)
    local previous = R.DrawingModule
    R.DrawingModule = name
    return finishSignal(previous, xpcall(U.DrawSignalModule, debug.traceback,
        {name=name, strength=strength, elapsed=elapsed, printing=printing, context=context}, fn, ...))
end

local function independent(name)
    return name == "PP.UI.EquipmentDock" or name == "PostDrawHUD::PP.UI.EquipmentDock"
        or string.StartWith(name, "PPSpiritBond.") or string.StartWith(name, "PPRaven.")
        or string.StartWith(name, "PPCyber.")
end
local function drawInstrument(name, fn, ...)
    if R.DrawingModule then return scaled(fn, ...) end
    local ply = LocalPlayer()
    local strength, elapsed, printing, context = paintContext(ply)
    if strength <= 0 or not IsValid(ply) then return scaled(fn, ...) end
    if context == "pending" then return end
    if context == "raven" and PPRaven and PPRaven.GetModuleHUDStrength then
        strength = PPRaven.GetModuleHUDStrength(name)
        if strength <= 0 then return scaled(fn, ...) end
    end
    if context == "cyber" and name == "PP.HUD.CorePaint" then return scaled(fn, ...) end
    return scaled(signal, name, strength, elapsed, printing, context, fn, ...)
end
function R.DrawHUDModule(name, fn, ...)
    if name == "PostDrawHUD::ADC::renderModelView" then return fn(...) end
    if independent(name) then return scaled(fn, ...) end
    return drawInstrument(name, fn, ...)
end

R.HUDWrappers = R.HUDWrappers or setmetatable({}, {__mode="k"})
local function adapt(name, fn)
    local hud = U.HUD
    local original = hud.UnscaledCallback and hud.UnscaledCallback(fn) or fn
    if R.HUDWrappers[original] then return original end
    local wrapper
    if independent(name) then
        wrapper = function(...) return scaled(original, ...) end
    else
        wrapper = function(...) return drawInstrument(name, original, ...) end
    end
    R.HUDWrappers[wrapper] = original
    return wrapper
end

local function managed(id)
    return isstring(id) and id ~= "PP.HUD.Paint" and id ~= "PostDrawHUD::ADC::renderModelView"
        and id ~= "PP.UI.EquipmentDock" and not string.StartWith(id, "PPReprint.")
        and not string.StartWith(id, "PPAngel.") and not string.StartWith(id, "PPRaven.")
        and not string.StartWith(id, "PPCyber.") and not string.StartWith(id, "CH_AdvMedic.")
end

local events = {"HUDPaint", "HUDPaintBackground", "PostDrawHUD"}
function R.InstallHUDAdapters()
    local hud, callbacks = U.HUD, hook.GetTable()
    for _, event in ipairs(events) do
        for id, fn in pairs(callbacks[event] or {}) do
            if not isfunction(fn) or R.HUDWrappers[fn] then continue end
            local wrapper
            if managed(id) then wrapper = adapt(id, fn)
            elseif hud.ScaleCallback then wrapper = hud.ScaleCallback(id, fn) end
            if wrapper and wrapper ~= fn then hook.Add(event, id, wrapper) end
        end
    end
    if hud.ScaleCallback then hud.LastScalePass = RealTime() end
    local ply = LocalPlayer()
    local weapon = IsValid(ply) and ply:GetActiveWeapon()
    if IsValid(weapon) and isfunction(weapon.DrawHUD) and not R.HUDWrappers[weapon.DrawHUD] then
        weapon.DrawHUD = adapt("SWEP." .. weapon:GetClass(), weapon.DrawHUD)
    end
end
timer.Create("PPReprint.HUDAdapters", 0.5, 0, R.InstallHUDAdapters)
hook.Add("InitPostEntity", "PPReprint.HUDAdapters", R.InstallHUDAdapters)
hook.Add("OnReloaded", "PPReprint.HUDAdapters", R.InstallHUDAdapters)

