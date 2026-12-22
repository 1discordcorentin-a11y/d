-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/ik/entries/client/cl_pp_ik_stability.lua
return function(...)
PPFootIK=PPFootIK or {}
local I=PPFootIK
if I.Clear then I.Clear() end
local states={}
local names={"L_Foot","R_Foot","L_Calf","R_Calf","L_Thigh","R_Thigh"}
local options = {}
local function cvar(name,default)
    local cv = options[name]
    if not cv then
        cv = GetConVar(name)
        if not cv then return default end
        options[name] = cv
    end
    return cv:GetFloat()
end
function I.Allowed(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or not ply:OnGround() or ply:InVehicle() then return false end
    if ply:GetMoveType()==MOVETYPE_NOCLIP or cvar("player_ik_foot",0)==0 then return false end
    if (ply.mvp_phands_animation_progress or 0)>0 or ply.mvp_phands_animation_playing then return false end
    if (ply.IsProne and ply:IsProne()) or (ply.IsDive and ply:IsDive()) then return false end
    if PPRaven and PPRaven.InDimension and PPRaven.InDimension(ply) then return false end
    return true
end
function I.Restore(ply)
    local state=states[ply]
    if not state or not state.applied then return end
    local applied=state.applied state.applied=nil
    if not IsValid(ply) then return end

    if applied.position and ply:GetManipulateBonePosition(0)==applied.position then ply:ManipulateBonePosition(0,applied.basePosition) end
    for bone,value in pairs(applied.angles) do
        if ply:GetManipulateBoneAngles(bone)==value.after then ply:ManipulateBoneAngles(bone,value.before) end
    end
    ply:InvalidateBoneCache()
end
function I.Clear()
    for ply in pairs(states) do I.Restore(ply) states[ply]=nil end
end

function I.Contact(state,height,now)
    local target=height or 0
    if state.value==nil then state.value=target end
    if math.abs(target-state.value)<=1.5 then
        state.value=target state.pending=nil
    else
        if state.pending==nil or math.abs(target-state.pending)>2 then state.pending=target state.since=now end
        if now-(state.since or now)>=.12 then state.value=target state.pending=nil end
    end
    return state.value
end
function I.Smooth(current,target,dt,speed,limit)
    dt=math.Clamp(dt,0,.05)
    local step=(target-current)*(1-math.exp(-math.Clamp(speed,1,25)*dt))
    return current+math.Clamp(step,-limit*dt,limit*dt)
end
local function floorFilter(ent)
    if ent:IsPlayer() or ent:IsNPC() then return false end
    local class = ent:GetClass()
    return class ~= "pp_aug_limb" and class ~= "pp_aug_skeleton"
end

-- Les quatre contacts du même squelette sont calculés en série.
-- Seule la hauteur est conservée entre deux requêtes du moteur.
local function floorQuery()
    return {start=Vector(), endpos=Vector(), mins=Vector(), maxs=Vector(),
        delta=Vector(), mask=MASK_PLAYERSOLID, filter=floorFilter, output={}}
end

local function traceFloor(query, pos)
    local start = query.start
    start:SetUnpacked(pos.x, pos.y, query.top)
    query.endpos:Set(start)
    query.endpos:Sub(query.delta)
    local tr = util.TraceHull(query)
    if query.debug then debugoverlay.Line(start,tr.HitPos,.01,color_white,true) end
    if tr.Hit and not tr.StartSolid and not tr.AllSolid and tr.HitNormal.z>.55 then return tr.HitPos.z end
end
function I.HasPose(ply)
    local state=states[ply]
    if not state or state.frame~=FrameNumber() or not state.active then return false end
    for _,value in pairs(state.values) do if math.abs(value)>.001 then return true end end
    return false
end
local sides = {"L", "R"}
local legs = {"left", "right"}
function I.Prepare(ply)
    if not IsValid(ply) then return end
    local state=states[ply]
    local allowed = I.Allowed(ply)
    local frame = FrameNumber()
    if state and state.applied and state.frame == frame and allowed then return end
    if state and state.applied then I.Restore(ply) end
    if not allowed then
        if state then states[ply] = nil end
        return
    end
    local model=ply:GetModel()
    if not state or state.model~=model then
        state={model=model,bones={},heights={},pitches={},target={},contact={{},{}},footContact={{},{}},values={root=0,lean=0,left=0,right=0,lfoot=0,rfoot=0}}
        for _,name in ipairs(names) do
            local bone=ply:LookupBone("ValveBiped.Bip01_"..name)
            if not bone then return end
            state.bones[name]=bone
        end
        state.query = floorQuery()
        states[ply]=state
    end
    if state.frame ~= frame then
        state.frame = frame
        state.active = true
        if PP_Augmentations and PP_Augmentations.RestoreLimbBones then PP_Augmentations.RestoreLimbBones(ply) end
        ply:InvalidateBoneCache() ply:SetupBones()
        local origin=ply:GetRenderOrigin() or ply:GetPos()
        local scale=math.Clamp(ply:GetModelScale(),.25,3)
        local distance=math.Clamp(cvar("player_ik_foot_ground_distance",45),31,60)
        local query, now = state.query, CurTime()
        local radius = 2 * scale
        query.top = origin.z + 30 * scale
        query.debug = cvar("player_ik_foot_debug",0) > 0
        query.mins:SetUnpacked(-radius, -radius, 0)
        query.maxs:SetUnpacked(radius, radius, radius)
        query.delta:SetUnpacked(0, 0, distance * scale)
        local heights, pitches = state.heights, state.pitches
        for i,side in ipairs(sides) do
            local pos,ang=ply:GetBonePosition(state.bones[side.."_Foot"])
            if not pos or not ang then state.active=false return end
            local heel, toe = traceFloor(query, pos)
            if heel then
                local forward = ang:Forward()
                forward.z = 0
                forward:Normalize()
                forward:Mul(8)
                forward:Mul(scale)
                forward:Add(pos)
                toe = traceFloor(query, forward)
            end
            heights[i]=I.Contact(state.contact[i],heel and math.Clamp((heel-origin.z)/scale,-12,16),now)
            pitches[i]=heel and toe and math.Clamp(-math.deg(math.atan2(toe-heel,8*scale)),-25,25) or 0
            pitches[i]=I.Contact(state.footContact[i],pitches[i],now)
        end
        local root=math.min(heights[1],heights[2],0)
        local velocity = ply:GetVelocity()
        local strength=1-math.Clamp(velocity:Length2D()/180,0,1)
        local target=state.target
        target.root, target.lean = root*scale*strength, 0
        for i,key in ipairs(legs) do
            target[key]=math.deg(math.asin(math.Clamp((heights[i]-root)/17,0,.75)))*strength
        end
        target.lfoot=pitches[1]*strength target.rfoot=pitches[2]*strength
        if cvar("player_ik_foot_lean",0)~=0 then target.lean=math.Clamp(velocity:Dot(ply:GetAimVector():Angle():Right())/20,-4,4) end
        local dt, smoothing = FrameTime(), cvar("player_ik_foot_smoothing",17)
        for key,value in pairs(target) do
            state.values[key]=I.Smooth(state.values[key],value,dt,smoothing,key=="root" and 24*scale or 100)
        end
    end
    if not state.active then return end
    local values,bones=state.values,state.bones
    -- Sur sol plat une pose identique n'exige aucune manipulation du squelette.
    if values.root == 0 and values.lean == 0 and values.left == 0 and values.right == 0
        and values.lfoot == 0 and values.rfoot == 0 then return end
    local applied = {angles = {}}
    state.applied = applied
    if values.root ~= 0 then
        applied.basePosition = Vector(ply:GetManipulateBonePosition(0))
        applied.position = applied.basePosition + Vector(0,0,values.root)
        ply:ManipulateBonePosition(0,applied.position)
    end
    local angles={[0]=values.lean,[bones.L_Calf]=values.left,[bones.R_Calf]=values.right,
        [bones.L_Thigh]=-values.left,[bones.R_Thigh]=-values.right,[bones.L_Foot]=values.lfoot,[bones.R_Foot]=values.rfoot}
    for bone,yaw in pairs(angles) do
        if yaw == 0 then continue end
        local before=Angle(ply:GetManipulateBoneAngles(bone))
        local after=before+Angle(0,yaw,0)
        applied.angles[bone]={before=before,after=after}
        ply:ManipulateBoneAngles(bone,after)
    end
    ply:InvalidateBoneCache()
end
local function install()
    if not GetConVar("player_ik_foot") then
        I.Clear()
        hook.Remove("PrePlayerDraw","PPFootIK.Stable")
        hook.Remove("PostPlayerDraw","PPFootIK.Stable")
        hook.Remove("PreRender","PPFootIK.Restore")
        return
    end
    hook.Add("PrePlayerDraw","PPFootIK.Stable",I.Prepare)
    hook.Add("PostPlayerDraw","PPFootIK.Stable",I.Restore)
    hook.Add("PreRender","PPFootIK.Restore",function()
        for ply in pairs(states) do I.Restore(ply) if not IsValid(ply) then states[ply]=nil end end
    end)
    hook.Remove("PostPlayerDraw","IKFoot_PostPlayerDraw")

    for _,ply in ipairs(player.GetAll()) do
        if ply.IKResult then
            if not ply.mvp_phands_animation_playing and (ply.mvp_phands_animation_progress or 0)==0 then
                ply:ManipulateBonePosition(0,vector_origin) ply:ManipulateBoneAngles(0,angle_zero)
                for _,name in ipairs(names) do
                    local bone=ply:LookupBone("ValveBiped.Bip01_"..name)
                    if bone then ply:ManipulateBoneAngles(bone,angle_zero) end
                end
                ply:InvalidateBoneCache()
            end
            ply.IKResult=nil ply.IKResetManipulationBones=true
        end
    end
end
install()
hook.Add("InitPostEntity","PPFootIK.Install",install)
hook.Add("OnReloaded","PPFootIK.Install",function() I.Clear() install() end)
timer.Remove("PPFootIK.Install")
timer.Simple(0,install)
hook.Add("PreCleanupMap","PPFootIK.Cleanup",I.Clear)
hook.Add("ShutDown","PPFootIK.Cleanup",I.Clear)

end

