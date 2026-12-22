-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/view/sh_access.lua
PP_SquadView=PP_SquadView or {}
local V=PP_SquadView
V.Config={FPS=10,Width=384,Height=216,HUDWidth=288,HUDX=20,HUDY=0.30,CycleCooldown=1,HoldTime=1}
function V.Owns(ply)
    return IsValid(ply) and PP_Augmentations and PP_Augmentations.EyeID(ply)==6
end
local protectedBranches={spectre=true,alpha1=true}
local function observerSquadPolicy(ply)
    local s=SquadSystem and SquadSystem.PP
    if s and IsValid(ply) and ply:IsPlayer() then return s end
end
local function branch(ply)
    local id=PPChar.ReadPlayerState(ply,"PPChar_Branch","")
    if id~="" then return id end
    local job=Aden_DC and Aden_DC.GetJob and Aden_DC:GetJob(ply:Team())
    return job and job.branch_id or ""
end
local function visibleMember(s,ply,p,headquarters,observerBranch)
    if not IsValid(p) or p==ply or not p:IsPlayer() or s:GetPlayerForce(p)=="EM" then return false end
    local targetBranch=branch(p)
    local protected=protectedBranches[targetBranch]
    if headquarters then
        if not protected then return false end
    elseif protected and observerBranch~=targetBranch then return false end
    return not p:GetNWBool("PP_CoreStaffNoClipActive")
        and not (PPSensors and PPSensors.IdentityHidden(p))
end
function V.Members(ply)
    local result={}
    local s=observerSquadPolicy(ply)
    if not s then return result end
    local headquarters=s:GetPlayerForce(ply)=="EM"
    local observerBranch=not headquarters and branch(ply)
    local members=headquarters and player.GetAll() or s:GetSubSquadMembers(ply)
    for _,p in ipairs(members) do
        if visibleMember(s,ply,p,headquarters,observerBranch) and V.ActorReady(p) then result[#result+1]=p end
    end
    table.sort(result,function(a,b) return a:EntIndex()<b:EntIndex() end)
    return result
end
function V.SameSquad(ply,target)
    if not IsValid(target) or target==ply then return false end
    local s=observerSquadPolicy(ply)
    if not s then return false end
    local headquarters=s:GetPlayerForce(ply)=="EM"
    if not visibleMember(s,ply,target,headquarters,not headquarters and branch(ply)) then return false end
    if headquarters then return true end
    if s.HasSubSquadMember then return s:HasSubSquadMember(ply,target) or false end
    for _,p in ipairs(s:GetSubSquadMembers(ply)) do
        if p==target then return true end
    end
    return false
end
function V.CanObserve(ply)
    if PPGM.EMP.Active(ply) then return false end
    if not V.ActorReady(ply) or not V.Owns(ply) or PP_Augmentations.CharacterID(ply)<=0
        or PP_Augmentations.ReadState(ply,"PPChar_NoActiveCharacter","Bool",false)
        or ply:GetNWBool("WZM_IsSleeping",false)
        or ply:GetNW2Int("PPReprint_State",0)>0 then return false end
    return PP_Augmentations.Powered(ply)
        or (PPReprint and PPReprint.IsDownedHUD and PPReprint.IsDownedHUD(ply)) == true
end
function V.CanStream(ply,target)
    return V.ActorReady(target) and V.CanObserve(ply) and V.SameSquad(ply,target) and PP_Augmentations.Powered(target)
        and not (PPLimbo and PPLimbo.IsSeparated(ply,target))
        and not (PPRaven and PPRaven.CommunicationBlocked and PPRaven.CommunicationBlocked(ply,target))
        and (not ply.GetDreamID or not target.GetDreamID or ply:GetDreamID()==target:GetDreamID())
end
local audioFrame, audioObserver, audioTarget, allowedTarget
function V.AudioPlayer(ply)
    if not IsValid(ply) then return end
    if SERVER then
        local state = V.FullViews and V.FullViews[ply]
        if state and V.LeaseCurrent(ply, state) and V.CanStream(ply, state.target) then return state.target end
        return
    end
    if not ply:GetNW2Bool("PP_SquadView.Fullscreen",false) then return end
    local target = ply:GetNW2Entity("PP_SquadView.Target")
    if not IsValid(target) then return end
    local frame = FrameNumber()
    if frame ~= audioFrame or ply ~= audioObserver or target ~= audioTarget then
        audioFrame, audioObserver, audioTarget = frame, ply, target
        allowedTarget = V.CanStream(ply, target) and target or nil
    end

    return allowedTarget
end
function V.AudioOrigin(ply)
    local target=V.AudioPlayer(ply)
    return IsValid(target) and target:EyePos() or ply:EyePos()
end
local function currentActor(ply)
    local C=PP_Core and PP_Core.Critical
    if not C or not isfunction(C.Actor) or not isfunction(C.ValidActor) then return end
    local a=C.Actor(ply)
    if C.ValidActor(a) then return a,C end
end

function V.Actor(ply)
    local a=currentActor(ply)
    if not a then return end
    return {epoch=a.epoch,user_id=a.user_id,steam_id=a.steam_id,character_id=a.character_id,selection=a.selection}
end

function V.ActorReady(ply)
    local a,C=currentActor(ply)
    if not a or a.character_id<=0 or not PP_Augmentations or PP_Augmentations.CharacterID(ply)~=a.character_id then return false end
    if SERVER then
        if PPChar and PPChar.IsPublicCharacterStateReady then
            local ready = PPChar.IsPublicCharacterStateReady(ply, a)
            if ready ~= nil then return ready end
        end

        return isfunction(C.Describe) and C.Describe(1,ply,ply).status == "ready"
    end
    return isfunction(C.IsReady) and C.IsReady(1,a)
end

function V.LeaseCurrent(ply,state)
    if not state then return false end
    local observer,C=currentActor(ply)
    if not observer or not isfunction(C.SameActor) or not C.SameActor(state.observerActor,observer) then return false end
    local target=currentActor(state.target)
    return C.SameActor(state.targetActor,target) or false
end

return true

