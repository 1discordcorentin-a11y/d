-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/binoculars/sh_session.lua
local S={}
function S.Current(weapon,state)
    state=state or weapon.PPRPWState
    return state~=nil and weapon.PPRPWState==state and IsValid(weapon) and IsValid(state.owner)
        and state.owner:Alive() and weapon:GetOwner()==state.owner and state.owner:GetActiveWeapon()==weapon
end
function S.SetRaised(weapon,raised)
    weapon.Zoom_InZoom=raised
    if SERVER and IsValid(weapon) and weapon.SetRPWOpticalZoom and weapon:GetRPWOpticalZoom()~=raised then
        weapon:SetRPWOpticalZoom(raised)
    end
end
function S.RestoreSpeed(weapon)
    local state=weapon.PPRPWState
    if not state or not IsValid(state.owner) then return end
    local owner=state.owner
    if state.appliedWalk~=nil and owner:GetWalkSpeed()==state.appliedWalk then owner:SetWalkSpeed(state.walk) end
    if state.appliedRun~=nil and owner:GetRunSpeed()==state.appliedRun then owner:SetRunSpeed(state.run) end
    state.appliedWalk,state.appliedRun=nil,nil
end
function S.Release(weapon)
    local state=weapon.PPRPWState
    if weapon.StopIdle then weapon:StopIdle() end
    if not state then return end
    S.RestoreSpeed(weapon)
    weapon.PPRPWState=nil
    S.SetRaised(weapon,false)
    weapon.Zoom_Zooming=false weapon.Zoom_Current=weapon.Zoom_Min
    if not IsValid(state.owner) then return end
    if state.fov then state.owner:SetFOV(0,weapon.Zoom_Delta,weapon) end
    if state.dsp then state.owner:SetDSP(0,false) end
    if state.hidden then state.owner:DrawViewModel(true,0) end
end
function S.Begin(weapon,owner)
    S.Release(weapon)
    if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() then return false end
    weapon.PPRPWState={owner=owner}
    return true
end
function S.ApplySpeed(weapon)
    local state=weapon.PPRPWState
    if not S.Current(weapon,state) then return false end
    local owner=state.owner
    state.walk,state.run=owner:GetWalkSpeed(),owner:GetRunSpeed()
    weapon.WalkSpeed,weapon.RunSpeed=state.walk,state.run
    weapon.WalkSpeedMod=state.walk*weapon.SpeedMult
    state.appliedWalk,state.appliedRun=weapon.WalkSpeedMod,weapon.WalkSpeedMod
    owner:SetWalkSpeed(state.appliedWalk) owner:SetRunSpeed(state.appliedRun)
    return true
end
function S.SetFOV(weapon,value,delay)
    local state=weapon.PPRPWState
    if not S.Current(weapon,state) then return end
    state.fov=value~=0
    state.owner:SetFOV(value,delay,weapon)
end
function S.SetDSP(weapon,value)
    local state=weapon.PPRPWState
    if not S.Current(weapon,state) then return end
    state.dsp=value~=0
    state.owner:SetDSP(value,false)
end
function S.ViewModel(weapon,show)
    local state=weapon.PPRPWState
    if not S.Current(weapon,state) then return end
    state.hidden=not show
    state.owner:DrawViewModel(show,0)
end
function S.After(weapon,delay,callback)
    local state=weapon.PPRPWState
    if not S.Current(weapon,state) then return false end
    timer.Simple(delay,function()
        if not IsValid(weapon) or weapon.PPRPWState~=state then return end
        if not S.Current(weapon,state) then S.Release(weapon) return end
        callback()
    end)
    return true
end
local function clearPlayer(ply)
    if not IsValid(ply) then return end
    for _,weapon in ipairs(ply:GetWeapons()) do if weapon.PPRPWState then S.Release(weapon) end end
end
hook.Add("Aden_DC_BeforeCharacterSelected","RPW.Binoculars.Selection",clearPlayer)
hook.Add("PlayerDeath","RPW.Binoculars.Death",clearPlayer)
return S

