-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/crash/cl_camera.lua
return function(C,number)
    local state,savedView
    local function endCamera()
        state=nil
        if savedView and not (hook.GetTable().CalcView or {})["!!!!LVS_calcview"] then hook.Add("CalcView","!!!!LVS_calcview",savedView) end
        savedView=nil
    end
    C.CameraCleanup=endCamera
    local function startCamera(heli)
        endCamera()
        local ply=LocalPlayer()
        if not IsValid(heli) or not IsValid(ply) or not ply:Alive() or not ply:InVehicle() then return end
        savedView=(hook.GetTable().CalcView or {})["!!!!LVS_calcview"]
        if savedView then hook.Remove("CalcView","!!!!LVS_calcview") end
        state={heli=heli,seat=ply:GetVehicle(),started=CurTime(),lastPos=heli:GetPos(),lookAt=heli:GetPos()}
    end
    local function cameraActive(ply)
        if not state then return false end
        if not IsValid(ply) or not ply:Alive() or not ply:InVehicle() or ply:GetVehicle()~=state.seat
            or not IsValid(state.heli) or CurTime()-state.started>=8 then endCamera() return false end
        return true
    end
    net.Receive("PP.LVS.CrashCamera",function() startCamera(net.ReadEntity()) end)
    function C.Install()
        if C.Installed then return end
        C.Installed=true
        hook.Remove("CalcView","!!!!!!LVS_Crash_Cutscene")
        hook.Remove("HUDShouldDraw","LVS_Crash_Cutscene")

        net.Receive("LVS.CalcViewM",function()
            local ply=LocalPlayer() local seat=IsValid(ply) and ply:GetVehicle()
            local parent=IsValid(seat) and seat:GetParent()
            startCamera(IsValid(parent) and parent or seat)
        end)
        RunConsoleCommand("lvs_crash_cutscene_voicelines","0")
        cvars.AddChangeCallback("lvs_crash_cutscene_voicelines",function(_,_,value)
            if tonumber(value)~=0 then RunConsoleCommand("lvs_crash_cutscene_voicelines","0") end
        end,"PP.LVS.NoPilotVoice")
        hook.Add("CalcView","!!!!!!PP.LVS.CrashCamera",function(ply,pos,angles,fov)
            if not cameraActive(ply) then return end
            local elapsed=CurTime()-state.started
            if elapsed>=8 then endCamera() return end
            if IsValid(state.heli) and elapsed<2 then
                state.lastPos=state.heli:GetPos()-state.heli:GetForward()*256+Vector(0,0,80)
                state.lookAt=state.heli:GetPos()
            elseif IsValid(ply) and ply:Alive() then state.lookAt=ply:GetPos()+Vector(0,0,40) end
            local shake=Vector(math.sin(CurTime()*19),math.sin(CurTime()*23),math.cos(CurTime()*17))*3
            return {origin=state.lastPos+shake,angles=(state.lookAt-state.lastPos):Angle(),fov=math.Clamp(fov,65,100),drawviewer=true}
        end)
        hook.Add("HUDShouldDraw","PP.LVS.CrashCamera",function() cameraActive(LocalPlayer()) end)
    end
    hook.Add("InitPostEntity","PP.LVS.CrashInstall",C.Install)
    timer.Simple(0,C.Install)
    hook.Add("ShutDown","PP.LVS.CrashCleanup",endCamera)
    hook.Add("PreCleanupMap","PP.LVS.CrashCleanup",endCamera)
    hook.Add("OnReloaded","PP.LVS.CrashCleanup",endCamera)
    hook.Add("AddToolMenuCategories","PP.LVS.CrashCategory",function()
        spawnmenu.AddToolCategory("Options","ProjetPatate","Projet Patate")
    end)
    hook.Add("PopulateToolMenu","PP.LVS.CrashSettings",function()
        spawnmenu.AddToolMenuOption("Options","ProjetPatate","LVS_Downed_Server","Crash hélicoptère","","",function(panel)
            panel:ClearControls()
            panel:Help("Ces réglages s'appliquent au serveur. Leur modification est réservée aux administrateurs.")
            local permissionFrame,permissionReady,permissionAllowed
            local function permissions()
                local frame=FrameNumber()
                if permissionFrame~=frame then
                    permissionFrame=frame
                    local ply=LocalPlayer()
                    local P=PPGM and PPGM.Permissions
                    permissionReady=IsValid(ply) and isfunction(ply.IsAdmin) or false
                    permissionAllowed=permissionReady and ply:IsAdmin()==true or false
                end
                return permissionReady,permissionAllowed
            end
            local function canEdit()
                local _,allowed=permissions()
                return allowed
            end
            local function visible(control)
                local current=control
                while IsValid(current) do
                    if not current:IsVisible() then return false end
                    current=current:GetParent()
                end
                return true
            end
            local function bind(control,name,checkbox)
                local updating,lastSent=false,nil
                local lastObserved,lastReady,lastAllowed
                local function refresh()
                    if not IsValid(control) then return end
                    local ready,allowed=permissions()
                    local cv=GetConVar(name)
                    local value=cv and cv:GetFloat() or nil
                    local valueChanged=value~=lastObserved
                    local permissionChanged=ready~=lastReady or allowed~=lastAllowed
                    if not valueChanged and not permissionChanged then return end
                    lastObserved,lastReady,lastAllowed=value,ready,allowed
                    control:SetEnabled(cv~=nil and allowed)
                    if permissionChanged then lastSent=nil
                    elseif lastSent~=nil then
                        if value~=lastSent then return end
                        lastSent=nil
                    end
                    if not cv then return end
                    updating=true
                    control:SetValue(value)
                    updating=false
                end
                local function change(value)
                    if updating then return end
                    if not canEdit() then refresh() return end
                    if checkbox then value=value and 1 or 0 else value=tonumber(value) end
                    if not value or value~=value or value==math.huge or value==-math.huge then return end
                    value=math.Round(value)
                    local cv=GetConVar(name)
                    if not cv or lastSent==value or (lastSent==nil and cv:GetInt()==value) then return end
                    lastSent=value
                    RunConsoleCommand("pp_lvs_crash_set",name,tostring(value))
                end
                if checkbox then control.OnChange=function(_,value) change(value) end
                else control.OnValueChanged=function(_,value) change(value) end end
                local previousThink=control.Think
                control.Think=function(self)
                    if isfunction(previousThink) then previousThink(self) end
                    if visible(self) then refresh() end
                end
                if visible(control) then refresh() end
            end
            bind(panel:CheckBox("Activer la chute"),"lvs_crash_cutscene",true)
            bind(panel:NumSlider("Probabilité (%)",nil,1,100,0),"lvs_crash_cutscene_chance")
            bind(panel:NumSlider("Vitesse de rotation",nil,100,3000,0),"lvs_crash_cutscene_y_velocity")
            bind(panel:NumSlider("Vitesse de descente",nil,0,100,0),"lvs_crash_cutscene_z_velocity")
        end)
    end)

end

