-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/shared/sh_animation_safety.lua
if SERVER then AddCSLuaFile() end
PPAnimationSafety=PPAnimationSafety or {}
local A=PPAnimationSafety
local wrappers=setmetatable({},{__mode="k"})
local reloadGestures={}
local reloadRequests={}
local gestureRequests={}
for name,value in pairs(_G) do
    if isstring(name) and name:find("^ACT_") and isnumber(value) then
        if name:find("RELOAD",1,true) then reloadGestures[value]=true end
        if name:find("^ACT_MP_RELOAD_") then reloadRequests[value]=true end
        if name:find("^ACT_MP_ATTACK_") or name:find("^ACT_MP_RELOAD_")
            or name:find("^ACT_GMOD_GESTURE_") then gestureRequests[value]=true end
    end
end
A.Originals=A.Originals or setmetatable({},{__mode="k"})
local neutral={
    [ACT_MP_STAND_IDLE]=ACT_HL2MP_IDLE,[ACT_MP_WALK]=ACT_HL2MP_WALK,[ACT_MP_RUN]=ACT_HL2MP_RUN,
    [ACT_MP_CROUCH_IDLE]=ACT_HL2MP_IDLE_CROUCH,[ACT_MP_CROUCHWALK]=ACT_HL2MP_WALK_CROUCH,
    [ACT_MP_JUMP]=ACT_HL2MP_JUMP,[ACT_MP_SWIM]=ACT_HL2MP_SWIM,
}
local validSequenceNames = {[""] = false, unknown = false, ragdoll = false, reference = false, ref = false}
local cachedNames = 0
function A.ValidSequence(ply,seq)
    if not isnumber(seq) or seq~=seq or seq<0 or seq>=ply:GetSequenceCount() then return false end
    local name=ply:GetSequenceName(seq) or ""
    local known=validSequenceNames[name]
    if known~=nil then return known end
    local valid=validSequenceNames[string.lower(name)]~=false
    if cachedNames<512 and isstring(name) then
        validSequenceNames[name]=valid
        cachedNames=cachedNames+1
    end
    return valid
end
function A.ValidResult(event,ply,activity,sequence,requested)

    if event=="TranslateActivity" and activity==ACT_INVALID then return true end
    if event=="CalcMainActivity" and sequence~=nil and sequence~=-1 then return A.ValidSequence(ply,sequence) end
    if not isnumber(activity) or activity~=activity or activity<0 or activity==math.huge then return false end

    if event=="CalcMainActivity" then return true end

    if reloadRequests[requested] and reloadGestures[activity] then return true end
    local seq=ply:SelectWeightedSequence(activity)
    return A.ValidSequence(ply,seq)
end
function A.Fallback(ply,activity)
    local translated=neutral[activity] or ACT_HL2MP_IDLE
    if A.ValidSequence(ply,ply:SelectWeightedSequence(translated)) then return translated end
    return ACT_HL2MP_IDLE
end
function A.Wrap(event,id,fn,gamemode)
    if not isfunction(fn) or wrappers[fn] then return fn end

    fn=A.Originals[fn] or fn
    local translate=event=="TranslateActivity"
    local k9Main=gamemode and event=="CalcMainActivity"
	-- La plupart des hooks d'animation n'ont rien à proposer pour le joueur courant.
	if not gamemode then
		local function optional(...)
			local ply, requested = ...
			local first, second = fn(...)
			if first == nil then return end
			if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return first, second end
			if A.ValidResult(event, ply, first, second, requested) then return first, second end
			if translate and gestureRequests[requested] then return ACT_INVALID end
		end
		wrappers[optional] = true
		A.Originals[optional] = fn

		return optional
	end
    local wrapped=function(...)
		local _, ply, requested = ...
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return fn(...) end
        if k9Main and A.K9Activity then
            local activity,sequence=A.K9Activity(ply,requested or vector_origin)
            if sequence~=nil then return activity,sequence end
        end
        local first,second=fn(...)

        if first == nil and translate then return end
        if A.ValidResult(event,ply,first,second,requested) then return first,second end

        if translate and gestureRequests[requested] then
            return ACT_INVALID
        end
        if translate then return A.Fallback(ply,requested) end
        local velocity=requested or vector_origin
        local activity=velocity:Length2DSqr()>1 and ACT_MP_WALK or ACT_MP_STAND_IDLE
        local seq=ply:SelectWeightedSequence(A.Fallback(ply,activity))
        return activity,A.ValidSequence(ply,seq) and seq or -1
    end
    wrappers[wrapped]=true A.Originals[wrapped]=fn return wrapped
end
function A.Install()
    local hooks = hook.GetTable()
    for _,event in ipairs({"CalcMainActivity","TranslateActivity"}) do
        for id,fn in pairs(hooks[event] or {}) do
            if isstring(id) then
                local wrapped = A.Wrap(event,id,fn,false)
                if wrapped ~= fn then hook.Add(event,id,wrapped) end
            end
        end
        if GAMEMODE and isfunction(GAMEMODE[event]) then GAMEMODE[event]=A.Wrap(event,"GAMEMODE",GAMEMODE[event],true) end
    end
end
timer.Create("PP.Animations.Guards",3,0,A.Install)
hook.Add("InitPostEntity","PP.Animations.Guards",A.Install)
hook.Add("OnReloaded","PP.Animations.Guards",A.Install)
if CLIENT then
    local seen = setmetatable({}, {__mode = "k"})
    local function refresh(ply, model, identity)
        local state = seen[ply]
        if state and state.model == model and (not identity or state.id == identity.id
            and state.selection == identity.selection and state.epoch == identity.epoch) then return end
        if not state then
            state = {}
            seen[ply] = state
        end
        state.model = model
        if identity then
            state.id, state.selection, state.epoch = identity.id, identity.selection, identity.epoch
        end
        ply:InvalidateBoneCache()
        local weapon = ply:GetActiveWeapon()
        if IsValid(weapon) and weapon.ARC9 and PP_ARC9 and PP_ARC9.ResetPoseCache then
            PP_ARC9.ResetPoseCache(weapon, ply, NULL)
        end
    end

    -- Un autre personnage peut porter le même modèle. La sélection arrive
    -- dans la fiche contrôlée avant les variables historiques du joueur.
    hook.Add("PPChar_IdentityUpdated", "PP.Animations.Character", function(ply, identity, changes)
        if changes or not identity or not IsValid(ply) then return end
        refresh(ply, ply:GetModel(), identity)
    end)
    timer.Create("PP.Animations.ModelEpoch", 1, 0, function()
        for _, ply in player.Iterator() do
            local model = ply:GetModel()
            local state = seen[ply]
            if not state or state.model ~= model then
                refresh(ply, model, PPChar and PPChar.GetClientIdentity and PPChar.GetClientIdentity(ply))
            end
        end
    end)
    hook.Add("InitPostEntity", "PP.Animations.Reset", function()
        seen = setmetatable({}, {__mode = "k"})
    end)
end

