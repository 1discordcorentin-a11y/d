-- oink.industries
-- lua source: addons/pulse_3emepersonnebind/lua/autorun/client/cl_pulse_thirdperson.lua
-- Toggle vue 3ème personne / 1ère personne
local TOGGLE_KEY = KEY_F8      -- change la touche ici si besoin
local DISTANCE   = 100         -- distance de la caméra derrière le joueur
local thirdperson = false

hook.Add("PlayerButtonDown", "PULSE_TP_Toggle", function(ply, button)
    if not IsFirstTimePredicted() then return end
    if button ~= TOGGLE_KEY then return end
    thirdperson = not thirdperson
end)

hook.Add("CalcView", "PULSE_TP_CalcView", function(ply, pos, angles, fov)
    if not thirdperson then return end
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return end

    local tr = util.TraceHull({
        start  = pos,
        endpos = pos - angles:Forward() * DISTANCE,
        filter = ply,
        mins   = Vector(-8, -8, -8),
        maxs   = Vector(8, 8, 8)
    })

    return {
        origin     = tr.HitPos,
        angles     = angles,
        fov        = fov,
        drawviewer = true
    }
end)

hook.Add("ShouldDrawLocalPlayer", "PULSE_TP_DrawPlayer", function(ply)
    if thirdperson and ply:Alive() and not ply:InVehicle() then return true end
end)
