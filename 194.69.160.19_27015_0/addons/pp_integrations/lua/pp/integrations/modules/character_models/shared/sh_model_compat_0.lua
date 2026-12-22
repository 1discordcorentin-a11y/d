-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/shared/sh_model_compat.lua
if SERVER then AddCSLuaFile() end
PPAnimationSafety=PPAnimationSafety or {}
local A=PPAnimationSafety
local dogs={
    ["models/fozer/k9_dog_germanshepherd.mdl"]=true,
    ["models/fozer/k9_dog_greatdane.mdl"]=true,
    ["models/pp/fim/k9/fim_k9_germanshepherd.mdl"]=true,
    ["models/pp/fim/k9/fim_k9_greatdane.mdl"]=true
}
local cachedK9Models=0
local igris="models/dsrproject/igrisboss_dialog_pfv/igrisboss_dialog_pfv_male.mdl"
local protectedStates={"WZM_IsSleeping","PP_RopeTravel","IsRappeling"}
local modelKeys=setmetatable({},{__mode="k"})
local function normalizeModel(path)
    return string.lower(string.Replace(path,"\\","/"))
end
local function modelKey(ply)
    local raw=ply:GetModel() or ""
    local previous=modelKeys[ply]
    if previous and previous.raw==raw then return previous.key end
    local key=normalizeModel(raw)
    modelKeys[ply]={raw=raw,key=key}
    return key
end
function A.IsK9Model(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local raw=ply:GetModel() or ""
    local cached=dogs[raw]
    if cached~=nil then return cached end
    local isK9=dogs[normalizeModel(raw)]==true
    if cachedK9Models<512 then
        dogs[raw]=isK9
        cachedK9Models=cachedK9Models+1
    end
    return isK9
end
local standardModel = A.IsK9Model
local function movementAllowed(ply)
    if not ply:Alive() or ply:InVehicle() or ply:GetMoveType()==MOVETYPE_NOCLIP then return false end

    if ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false) then return false end
    for _,key in ipairs(protectedStates) do
        if ply:GetNWBool(key,false) then return false end
    end
    if ply.IsProne and ply:IsProne() then return false end
    if PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply) then return false end
    return true
end
function A.CanAnimateK9(ply)
    return A.IsK9Model(ply) and movementAllowed(ply) or false
end

-- Le gamemode et UpdateAnimation passent un joueur valide. Un modèle
-- humain déjà reconnu n'a pas besoin d'interroger les états de mouvement.
-- Relire le modèle à chaque appel, y compris après un changement de rôle.
local standardAnimation = A.CanAnimateK9
local function canPlay(ply)
    if A.CanAnimateK9 ~= standardAnimation or A.IsK9Model ~= standardModel then return A.CanAnimateK9(ply) end
    local known = dogs[ply:GetModel()]
    if known == nil then known = standardModel(ply) end
    return known and ply:IsPlayer() and movementAllowed(ply)
end
local sequences=setmetatable({},{__mode="k"})
local function sequencesFor(ply)
    local row=sequences[ply]
    local model,count=modelKey(ply),ply:GetSequenceCount()
    if not row or row.model~=model or row.count~=count then
        row={model=model,count=count}
        sequences[ply]=row
    end
    return row
end
local function sequence(ply,row,name)
    if row[name]==nil then
        local id=ply:LookupSequence(name)

        if id and id>=0 then row[name]=id end
    end
    return row[name]
end
function A.K9Activity(ply,velocity)
    if not IsValid(ply) or not canPlay(ply) then return end
    local activity,name
    if ply:WaterLevel()>=2 then activity,name=ACT_MP_SWIM,"swim"
    elseif not ply:OnGround() then activity,name=ACT_MP_JUMP,"jump"
    else

        local state=ply:GetTable()
        state.m_bJumping=false state.m_bFirstJumpFrame=false state.m_fGroundTime=nil
        local speed=velocity:Length2DSqr()
        if ply:Crouching() then
            activity,name=speed>.25 and ACT_MP_CROUCHWALK or ACT_MP_CROUCH_IDLE,speed>.25 and "cwalk_all" or "idle_crouch"
        elseif speed>22500 then activity,name=ACT_MP_RUN,"run_all_01"
        elseif speed>.25 then activity,name=ACT_MP_WALK,"walk_all"
        else activity,name=ACT_MP_STAND_IDLE,"idle" end
    end
    local seq=sequence(ply,sequencesFor(ply),name)
    if seq then
        local state=ply:GetTable()
        state.CalcIdeal,state.CalcSeqOverride=activity,seq
        return activity,seq
    end
end
hook.Add("UpdateAnimation","PPChar.K9Playback",function(ply,velocity,groundSpeed)
    if not canPlay(ply) then return end
    local rate=1
    if ply:OnGround() and velocity:Length2DSqr()>.25 then
        local speed=tonumber(groundSpeed)

        if speed and speed==speed and speed>0 and speed<math.huge then rate=math.Clamp(velocity:Length2D()/speed,.1,2) end
    end
    ply:SetPlaybackRate(rate)

    local current=ply:GetSequence()
    if ply:GetCycle()>=.99 then
        local row=sequencesFor(ply)
        if current==sequence(ply,row,"idle") or current==sequence(ply,row,"idle_crouch")
            or current==sequence(ply,row,"jump") then ply:SetCycle(0) end
    end
    return true
end)

if CLIENT then
    if A.ClearIgrisRigs then A.ClearIgrisRigs() end
    local rigs=setmetatable({},{__mode="k"})
	local PELVIS_BONE = "ValveBiped.Bip01_Pelvis"
    local legBones={"ValveBiped.Bip01_R_Thigh","Bone_R_Leg_Acc","ValveBiped.Bip01_R_Calf",
        "ValveBiped.Bip01_R_Foot","ValveBiped.Bip01_R_Toe0","ValveBiped.Bip01_L_Thigh",
        "Bone_L_Leg_Acc","ValveBiped.Bip01_L_Calf","ValveBiped.Bip01_L_Foot","ValveBiped.Bip01_L_Toe0"}
    local function releaseRig(ply)
        local state=rigs[ply]
        if not state then return end
        rigs[ply]=nil
        if IsValid(state.model) then state.model:Remove() end
		if IsValid(ply) and state.callback then
			ply:RemoveCallback("BuildBonePositions", state.callback)
			ply:InvalidateBoneCache()
		end
    end
    function A.ClearIgrisRigs()
        for ply in pairs(rigs) do releaseRig(ply) end
    end
    function A.RepairIgrisLegMatrices(ply)
        local state=rigs[ply]
        if not state or not IsValid(state.model) or modelKey(ply)~=igris or ply:InVehicle() then return end
        local model=state.model

        model:SetPos(ply:GetRenderOrigin() or ply:GetPos())
        model:SetAngles(ply:GetRenderAngles() or ply:GetAngles())
        model:SetModelScale(ply:GetModelScale(),0)
        model:SetSequence(ply:GetSequence()) model:SetCycle(ply:GetCycle())
        model:SetPlaybackRate(ply:GetPlaybackRate())
        for index=0,ply:GetNumPoseParameters()-1 do
            local mn,mx=ply:GetPoseParameterRange(index)
            model:SetPoseParameter(ply:GetPoseParameterName(index),Lerp(ply:GetPoseParameter(index),mn,mx))
        end
        for bone=0,ply:GetBoneCount()-1 do
            model:ManipulateBoneAngles(bone,ply:GetManipulateBoneAngles(bone))
            model:ManipulateBonePosition(bone,ply:GetManipulateBonePosition(bone))
            model:ManipulateBoneScale(bone,ply:GetManipulateBoneScale(bone))
        end
        model:InvalidateBoneCache() model:SetupBones()
		local pelvis = ply:LookupBone(PELVIS_BONE)
		local sourcePelvis = model:LookupBone(PELVIS_BONE)
		local targetMatrix = pelvis and ply:GetBoneMatrix(pelvis)
		local sourceMatrix = sourcePelvis and model:GetBoneMatrix(sourcePelvis)
		local inverse = sourceMatrix and sourceMatrix:GetInverse()
		if not targetMatrix or not inverse then return end
		local align = targetMatrix * inverse
        for _,name in ipairs(legBones) do
            local bone=ply:LookupBone(name)
            local source=model:LookupBone(name)
            if bone and source and ply:GetBoneName(bone)~="__INVALIDBONE__" then
                local matrix=model:GetBoneMatrix(source)
                if matrix then ply:SetBoneMatrix(bone, align * matrix) end
            end
        end
    end
    local function attachRig(ply)
        if rigs[ply] then
            if IsValid(rigs[ply].model) then return end
            releaseRig(ply)
        end
        local model=ClientsideModel("models/error.mdl",RENDERGROUP_OTHER)
        if not IsValid(model) then return end
        model:SetNoDraw(true) model:DrawShadow(false)
        model:SetIK(false) model:SetModel(igris) model:SetLOD(0)
        local state={model=model} rigs[ply]=state

        state.callback=ply:AddCallback("BuildBonePositions",A.RepairIgrisLegMatrices)
    end
    local changed=setmetatable({},{__mode="k"})
    function A.PrepareModelRig(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if modelKey(ply)==igris then

            if not ply:Alive() or ply:InVehicle() or ply:GetMoveType()==MOVETYPE_NOCLIP then
                changed[ply]=false
                return
            end
            ply:SetIK(false)
            if changed[ply]~=true then
                ply:InvalidateBoneCache()
                changed[ply]=true
            end
            attachRig(ply)
        elseif changed[ply]~=nil then
            releaseRig(ply)
            if ply:GetMoveType()~=MOVETYPE_NOCLIP and not ply:InVehicle() and not (ply.IsProne and ply:IsProne()) then
                ply:SetIK(true) changed[ply]=nil
            end
        end
    end
    hook.Add("PrePlayerDraw","PPChar.ModelRig",A.PrepareModelRig)
    hook.Add("EntityRemoved","PPChar.ModelRigCleanup",releaseRig)
    for _,event in ipairs({"ShutDown","PreCleanupMap","OnReloaded"}) do
        hook.Add(event,"PPChar.ModelRigCleanup",A.ClearIgrisRigs)
    end
end

