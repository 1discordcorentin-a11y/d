-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/mobility/cl_hud.lua
local M=PPAirMobility
if not (PP and PP.UI and PP.UI.Loaded) then include("pp/interface/modules/panels/bootstrap.lua") end
local function key(bind) return string.upper(input.LookupBinding(bind) or bind) end
function M.DrawHUD()
    if PPGM.EMP.LocalActive() then return end
    if PPChar and PPChar.IsEntireHUDEnabled and not PPChar.IsEntireHUDEnabled() then return end
    local p=LocalPlayer()
    if not M.PlayerReady(p) or p:InVehicle() or p:GetNWBool("PP_RopeTravel",false)
        or p:GetNWBool("IsRappeling",false) or not M.CanParachute(p) or p:IsOnGround() then return end
    local text
    if p:GetNWBool("pt_parachute",false) then text=key("+jump").." : REPLIER LE PARACHUTE"
    elseif p:GetNW2Bool("PP_ParachuteSpent",false) then text="PARACHUTE REPLIÉ. RECHARGE À L'ATTERRISSAGE."
    elseif p:GetVelocity().z < -M.Config.ParachuteOpenSpeed then text=key("+jump").." : OUVRIR LE PARACHUTE" end
    if not text then return end
    PP.UI.HUD.Hint("air_mobility",text,nil,"jump")
end
hook.Add("HUDPaint","PP.AirMobility",M.DrawHUD)

