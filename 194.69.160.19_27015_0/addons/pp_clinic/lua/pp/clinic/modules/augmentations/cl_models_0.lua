-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/cl_models.lua
local A=PP_Augmentations
if A.CleanupModels then A.CleanupModels() end
local hidden,eyeCache={},{}
local worldPlans=setmetatable({},{__mode="k"})
local opaqueParts=setmetatable({},{__mode="k"})
local rigCache=setmetatable({},{__mode="k"})
-- La pose du corps n'est modifiée que pour son propre dessin. Les jambes
-- utilisent le même masque temporaire que les bras, sans échelle non finie.
local roots={
    [1]={[0]="UpperArm","Forearm","Hand","Finger2"},
    [2]={[0]="Thigh","Calf","Foot","Toe0"}
}
-- VMatrix compare ses seize composantes en natif. Une matrice absente
-- ne représente jamais un masque que nous pouvons restaurer.
local function sameMatrix(left,right)
    return left ~= nil and right ~= nil and left == right
end
local function limbPlan(ent,slot,cover)
    local model,count=ent:GetModel(),ent:GetBoneCount()
    local rig=rigCache[ent]
    if not rig or rig.model~=model or rig.count~=count then
        rig={model=model,count=count,parents={},names={},plans={{},{},{},{}}}
        for bone=0,count-1 do
            rig.parents[bone]=ent:GetBoneParent(bone)
            rig.names[bone]=ent:GetBoneName(bone)
        end
        rigCache[ent]=rig
    end
    if rig.plans[slot][cover]~=nil then return rig.plans[slot][cover] or nil end
    local chain=roots[slot<=2 and 1 or 2]
    local part=cover<3 and chain[cover]
    if not part then rig.plans[slot][cover]=false return end
    local side=slot%2==1 and "R" or "L"
    local prefix="ValveBiped.Bip01_"..side.."_"
    local root=ent:LookupBone(prefix..part)
    if not root or rig.names[root]=="__INVALIDBONE__" then return end
    local distal=ent:LookupBone(prefix..chain[cover+1])
    if not distal and slot<=2 and cover==2 then distal=ent:LookupBone(prefix.."Finger0") end
    local included={[root]=true}
    local cmo=A.IsCMORig(ent)
    for name,on in pairs(A.LimbBones[slot][cover] or {}) do
        local bone=on and ent:LookupBone(name)
        -- Les trapèzes des GOC pilotent aussi le haut du torse.
        if bone and not (cmo and name:find("_Trapezius",1,true)) then included[bone]=true end
    end
    local bones={}
    for bone=0,count-1 do
        local parent,remaining=bone,count
        while parent and parent>=0 and remaining>0 and not included[parent] do
            parent=rig.parents[parent] remaining=remaining-1
        end
        if parent and included[parent] and rig.names[bone]~="__INVALIDBONE__" then bones[#bones+1]=bone end
    end
    -- Sur les GOC l'épaule, et non UpperArm, porte la manche droite.
    local seam = cover == 0 and slot <= 2 and ent:LookupBone(prefix.."Shoulder")
    local plan={root=root,distal=distal,bones=bones,seam=seam,cover=cover}
    rig.plans[slot][cover]=plan
    return plan
end
local function unmasked(ent, state, bone)
    local value = ent:GetBoneMatrix(bone)
    if state.applied and sameMatrix(value, state.applied[bone]) then return state.original[bone] end
    return value
end

local reduced = Vector(.001, .001, .001)
local function limbMatrix(ent, plan, state, center, scale2)
    local proximal=unmasked(ent,state,plan.root)
    if not proximal then return end
    local origin=proximal:GetTranslation()
    local distal=plan.distal and unmasked(ent,state,plan.distal)
    -- La comparaison positive écarte aussi les coordonnées non finies.
    if not (origin:DistToSqr(center) <= scale2 * 16384) then return end
    if distal then
        local tip=distal:GetTranslation()
        if tip:DistToSqr(origin) <= scale2 * 2304 then origin = LerpVector(.02, origin, tip) end
    end
    local matrix=Matrix()
    -- Conserver une base inversible pour les contrôleurs procéduraux des bras.
    matrix:SetScale(reduced)
    matrix:SetTranslation(origin)
    return matrix
end
-- Les sommets à la jonction sont pondérés sur les deux os. Garder une
-- section transversale à la couture au lieu de tirer le tissu vers un point.
local sleeveScale = Vector(.012, .54, .54)
local extremityScale = Vector(.012, .36, .36)
local function jointMatrix(original, anchor, cover)
    local matrix = Matrix(original)
    matrix:Scale(cover == 2 and extremityScale or sleeveScale)
    matrix:SetTranslation(anchor:GetTranslation())

    return matrix
end

local function applyLimbMask(ent)
    local state=hidden[ent]
    if not state or state.model~=ent:GetModel() or state.count~=ent:GetBoneCount() then return end
    local applied = {}
    local center = ent:GetRenderOrigin() or ent:GetPos()
    local scale2 = math.max(1, ent:GetModelScale()) ^ 2
    for _,plan in ipairs(state.limbPlans) do
        local matrix = limbMatrix(ent, plan, state, center, scale2)
        if matrix then
            for _,bone in ipairs(plan.bones) do
                local original=unmasked(ent,state,bone)
                if original and original:GetTranslation():LengthSqr() < math.huge then
                    state.original[bone]=original
                    if bone == plan.root or bone == plan.seam then
                        applied[bone] = jointMatrix(original, matrix, plan.cover)
                    else
                        applied[bone] = matrix
                    end
                end
            end
        end
    end
    state.applied=applied
    for bone,matrix in pairs(applied) do
        -- La liste du plan exclut déjà les os invalides de ce modèle.
        ent:SetBoneMatrix(bone, matrix)
    end
end
function A.RestoreLimbBones(ent)
    local state=hidden[ent]
    if not state then return end
    hidden[ent]=nil
    if not IsValid(ent) then rigCache[ent]=nil return end
    if state.callback then ent:RemoveCallback("BuildBonePositions",state.callback) end
    if state.model==ent:GetModel() and state.count==ent:GetBoneCount() then
        for bone,matrix in pairs(state.original) do
            if sameMatrix(ent:GetBoneMatrix(bone),state.applied[bone]) then
                ent:SetBoneMatrix(bone,matrix)
            end
        end
    else rigCache[ent]=nil end
    ent:InvalidateBoneCache()
end
function A.HideLimbBones(ent,slots)
    A.RestoreLimbBones(ent)
    if not next(slots) then return end
    if A.Config.InvalidModels[ent:GetModel()] then return end
    -- Seul un nouveau squelette nécessite une initialisation avant de
    -- rechercher les os. La reconstruction avec le masque suit juste après.
    local rig=rigCache[ent]
    if not rig or rig.model~=ent:GetModel() or rig.count~=ent:GetBoneCount() then ent:SetupBones() end
    local limbPlans={}
    for slot,cover in pairs(slots) do
        if slot>=1 and slot<=4 and cover<3 then
            local plan=limbPlan(ent,slot,math.Clamp(cover,0,3))
            if plan then limbPlans[#limbPlans+1]=plan end
        end
    end
    if not next(limbPlans) then return end
    local state={model=ent:GetModel(),count=ent:GetBoneCount(),original={},limbPlans=limbPlans}
    hidden[ent]=state
    state.callback=ent:AddCallback("BuildBonePositions",applyLimbMask)
    ent:InvalidateBoneCache()
    ent:SetupBones()
    -- Une pose physique déjà calculée peut ne pas rappeler BuildBonePositions.
    -- Appliquer alors le même masque aux matrices disponibles pour ce dessin.
    if not state.applied then applyLimbMask(ent) end
end
local function restoreEyes(ply)
    local eye=eyeCache[ply]
    if not eye then return end
    if IsValid(ply) and ply:GetModel()==eye.model then
        for index,old in pairs(eye.previous) do
            if ply:GetSubMaterial(index)==eye.applied then ply:SetSubMaterial(index,old) end
        end
    end
    eyeCache[ply]=nil
end

function A.RestoreWorldLimbs()
    for ply in pairs(hidden) do A.RestoreLimbBones(ply) end
    worldPlans=setmetatable({},{__mode="k"})
    opaqueParts=setmetatable({},{__mode="k"})
end
function A.CleanupModels()
    A.RestoreWorldLimbs()
    for ply in pairs(eyeCache) do restoreEyes(ply) end
    rigCache=setmetatable({},{__mode="k"})
end
local cullingOwner
function A.ShouldPrepareCulling(ply,flags)
    local api=PPPerformanceCulling
    if not api or not api.RenderEvaluationEnabled or not api.RenderEvaluationEnabled("implants_pose") then return true end
    if cullingOwner~=api then
        local admitted=api.RegisterRenderAdapter("implants_pose",{owner="pp.clinic.implants_pose",classes={"player","prop_ragdoll"},
            channel="manual_pose",admitted=false,bounds=function(ent) return api.RenderBounds(ent,128) end})
        if admitted then cullingOwner=api end
    end
    local allowed=true
    local ok=api.WithCurrentRenderView("pp.clinic.implants_pose","main",{studio=flags},function(token)
        allowed=api.ShouldProcessRenderEntity(ply,"implants_pose",token)
    end)
    return not ok or allowed
end
-- Certaines tenues FIM déclenchent deux passages au cours de la même vue.
-- On redessine toujours les prothèses. Seule la pose déjà calculée dans la
-- passe opaque peut resservir pour la passe translucide qui lui correspond.
local opaquePass=bit.bor(STUDIO_RENDER or 1,STUDIO_TWOPASS or 8)
local transparentPass=bit.bor(opaquePass,STUDIO_TRANSPARENCY or 0x80000000)
local function normalPass(ent)
    local _,_,_,alpha=ent:GetColor4Part()
    return alpha==255 and ent:GetRenderMode()==RENDERMODE_NORMAL and ent:GetMaterial()==""
end
local function standardParts(ply,plan)
    local uniform=PPChar and PPChar.Uniform
    local model=plan.context.model
    if not uniform or (model~=uniform.Male and model~=uniform.Female) or plan.pose
        or plan.context.squad or plan.context.refuge or not normalPass(ply)
        or render.GetBlend()~=1 or ply.RenderOverride then return false end
    for slot,ent in pairs(plan.limbs) do
        local id=ent:GetImplantID()
        if id<1 or id>2 or ent:GetSkin()>2 or not normalPass(ent)
            or ent:GetSubMaterial(0)~="" or ent:GetSubMaterial(1)~="" or ent.RenderOverride then return false end
    end
    return true
end
local function rememberPose(ply,plan)
    plan.eye,plan.angles=EyePos(),EyeAngles()
    plan.scale,plan.sequence,plan.cycle=ply:GetModelScale(),ply:GetSequence(),ply:GetCycle()
    plan.models={}
    for slot,ent in pairs(plan.limbs) do
        plan.models[slot]=ent:GetModel()
        plan.models[slot+4]=plan.parents[slot]:GetModel()
    end
end
local function pairedPass(ply,previous,plan)
    if not previous or not A.SameLimbPoseContext(previous.context,plan.context) then return false end
    if previous.eye~=EyePos() or previous.angles~=EyeAngles() or previous.scale~=ply:GetModelScale()
        or previous.sequence~=ply:GetSequence() or previous.cycle~=ply:GetCycle() then return false end
    for slot=1,4 do
        if plan.limbs[slot]~=previous.limbs[slot] or plan.slots[slot]~=previous.slots[slot]
            or plan.parents[slot]~=previous.parents[slot] then return false end
        local ent=plan.limbs[slot]
        if ent and (previous.models[slot]~=ent:GetModel()
            or previous.models[slot+4]~=plan.parents[slot]:GetModel()) then return false end
    end
    return true
end
hook.Add("PrePlayerDraw","PP.Augmentations.Limbs",function(ply,flags)
    A.RestoreLimbBones(ply)
    worldPlans[ply]=nil
    if flags == 0 and ARC9 and ARC9.PPWorldModelOwner == ply then return end
    local plan=A.PrepareWorldLimbs(ply,flags,true)
    local previous=opaqueParts[ply]
    opaqueParts[ply]=nil
    if not plan then return end
    local pass=flags and bit.tobit(flags)
    if pass==transparentPass and pairedPass(ply,previous,plan) and standardParts(ply,plan) then
        plan.reuse=true
        worldPlans[ply]=plan
        -- La tenue conserve des brassards translucides sur les bras.
        -- Les jambes du modèle standard n'ont plus de peau à masquer ici.
        if plan.slots[1] or plan.slots[2] then
            plan.slots[3],plan.slots[4]=nil,nil
            A.HideLimbBones(ply,plan.slots)
        end
        return
    end
    plan.opaque=pass==opaquePass and standardParts(ply,plan)
    if plan.opaque then rememberPose(ply,plan) end
    worldPlans[ply]=plan
    A.HideLimbBones(ply,plan.slots)
end)
function A.DrawPlayerLimbs(ply)
    A.RestoreLimbBones(ply)
    local plan=worldPlans[ply] worldPlans[ply]=nil
	if PPChar and PPChar.Disguise and PPChar.Disguise.DrawingPlayer == ply then return end
    if not plan or not A.CanDrawWorldLimbs() or not A.LimbVisible(ply)
        or not A.SameLimbPoseContext(plan.context,A.LimbPoseContext(ply)) then return end
    local previous=A.DrawingPlayerLimbs
    A.DrawingPlayerLimbs=true
    local ok,err=xpcall(function()
        for slot,ent in pairs(plan.limbs) do
            local parent=plan.parents[slot]
            if IsValid(ent) and IsValid(parent) and ent:GetParent()==parent and parent:GetParent()==ply then
                A.DrawLimbPose(ply,parent,ent,plan.reuse)
            else
                plan.opaque=false
            end
        end
    end,debug.traceback)
    A.DrawingPlayerLimbs=previous
    if ok and plan.opaque then opaqueParts[ply]=plan end
    A.RestoreLimbBones(ply)
    if not ok and (A.NextPlayerLimbError or 0)<RealTime() then
        A.NextPlayerLimbError=RealTime()+5 ErrorNoHalt("[PP Implants joueur] "..tostring(err).."\n")
    end
end
hook.Add("PostPlayerDraw","PP.Augmentations.Limbs",A.DrawPlayerLimbs)
local function restoreAll()
    for ply in pairs(hidden) do A.RestoreLimbBones(ply) end
end

hook.Add("PreDrawTranslucentRenderables","PP.Augmentations.RestoreBones",restoreAll)
hook.Add("PreRender","PP.Augmentations.RestoreBones",restoreAll)
timer.Create("PP.Augmentations.ModelsAudit",1,0,function()
    for _,ply in player.Iterator() do
        local def=A.Items[6][A.ReadState(ply,"PP_Aug_Eyes","Int",0)]
        local mat=def and def.EyeMaterial
        if istable(mat) then mat=mat[A.ReadState(ply,"PP_Aug_EyeVariant","Int",1)] end
        local old=eyeCache[ply]
        if old and (old.model~=ply:GetModel() or old.applied~=mat) then restoreEyes(ply) old=nil end
        if mat and not old then
            old={model=ply:GetModel(),applied=mat,previous={}} eyeCache[ply]=old
            for i,path in ipairs(ply:GetMaterials()) do
                if path:find("/eyeball_",1,true) then
                    old.previous[i-1]=ply:GetSubMaterial(i-1)
                    ply:SetSubMaterial(i-1,mat)
                end
            end
        end
    end
    for ply in pairs(eyeCache) do if not IsValid(ply) then eyeCache[ply]=nil end end
end)
hook.Add("ShutDown","PP.Augmentations.Models",A.CleanupModels)
hook.Add("PreCleanupMap","PP.Augmentations.Models",A.CleanupModels)

