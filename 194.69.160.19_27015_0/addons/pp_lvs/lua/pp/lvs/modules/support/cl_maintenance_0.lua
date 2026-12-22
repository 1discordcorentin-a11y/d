-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/support/cl_maintenance.lua
local state
net.Receive("PP.LVS.Maintenance",function()
    state={vehicle=net.ReadEntity(),station=net.ReadEntity(),status=net.ReadUInt(2),hp=net.ReadFloat(),
        ammo=net.ReadFloat(),remaining=net.ReadFloat(),received=CurTime()}
end)

local messages={
    [0]="Entretien en cours",
    [1]="Immobilisez le véhicule",
    [2]="Coupez le moteur",
    [3]="Immobilisez le véhicule et coupez le moteur"
}

hook.Add("HUDPaint","PP.LVS.Maintenance",function()
    if not state or CurTime()-state.received>1 or not IsValid(state.vehicle) or not IsValid(state.station) then return end
    if PPGM.EMP.LocalActive() or PPGM.EMP.Active(state.station) then return end
    local ply=LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not ply:InVehicle() or not state.vehicle.GetDriverSeat
        or ply:GetVehicle()~=state.vehicle:GetDriverSeat() then return end
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() or render.GetRenderTarget() then return end
    local UI=PP and PP.UI
    UI=UI and (UI.Modern or UI)
    local H=UI and UI.HUD
    if not H or not H.FIMNetBanner then return end
    local show=GetConVar("cl_drawhud")
    if show and not show:GetBool() then return end
    local servicing=state.status==0
    local ready=state.remaining<=.001 and state.hp>=.9999 and state.ammo>=.9999
    local title=ready and "Entretien terminé" or messages[state.status]
    if not ready and state.vehicle.PPServiceServos and state.status>=2 then
        title=state.status==3 and "Arrêtez le marcheur et descendez" or "Descendez du marcheur pour lancer l’entretien"
    end
    local time=state.remaining
    if servicing then time=math.max(0,time-(CurTime()-state.received)) end
    local detail=string.format("État du véhicule  %d %%    ·    Munitions  %d %%",
        math.floor(state.hp*100+.5),math.floor(state.ammo*100+.5))
    local timerText=servicing and not ready and string.format("%.1f s",time) or nil
    H.FIMNetBanner("maintenance","Station de maintenance",title.."\n"..detail,
        ready and "success" or servicing and "accent" or "amber","repair",nil,
        math.Clamp((1-(CurTime()-state.received))*3,0,1),timerText,math.min(state.hp,state.ammo),ScrH()*.67)
end)

