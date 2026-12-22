-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/compat/runtime/cl_sw_bombs.lua
local R=PPRuntimeFixes
function R.SWBombSoundReceiver()
    local pos=net.ReadVector()
    local sounds=net.ReadTable()
    if not istable(sounds) or not isstring(sounds[1]) or sounds[1]=="" then return end
    local listener=LocalPlayer()
    if not IsValid(listener) then return end
    local view=isfunction(GetViewEntity) and GetViewEntity() or listener
    if not IsValid(view) then view=listener end
    local e1=sounds[1]
    local e2=isstring(sounds[2]) and sounds[2]~="" and sounds[2] or e1
    local e3=isstring(sounds[3]) and sounds[3]~="" and sounds[3] or e2
    local distance=view:GetPos():DistToSqr(pos)
    hook.Run("SWV3Explosion",e1,pos,distance,e2,e3)
    if distance<=5000^2 then
        if not listener:InVehicle() then util.ScreenShake(pos,10,75,2,5000) end
        sound.Play(e1,pos,112,100,1)
    elseif distance<=14000^2 then
        timer.Simple(distance/(18005.25^2),function()
            local current=LocalPlayer()
            if not IsValid(current) then return end
            if not current:InVehicle() then util.ScreenShake(pos,3,75,1.5,14000) end
            sound.Play(e2,pos,150,100,.5)
        end)
    else
        timer.Simple(distance/(18005.25^2),function()
            if IsValid(LocalPlayer()) then sound.Play(e3,pos,150,100,1) end
        end)
    end
end
function R.InstallSWBombSound()
    if not swv3 then return end
    net.Receive("swv3_net_sound_new",R.SWBombSoundReceiver)
end
hook.Add("InitPostEntity","PP.RuntimeFixes.SWBombSound",R.InstallSWBombSound)
hook.Add("OnReloaded","PP.RuntimeFixes.SWBombSound",R.InstallSWBombSound)
R.InstallSWBombSound()

