-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/sh_visuals.lua
local A=PP_Augmentations
if CLIENT then
    local preference=CreateClientConVar("pp_aug_draw_limbs","1",true,false,"Afficher les prothèses des joueurs",0,1)
    function A.CanDrawWorldLimbs() return A.Config.DrawLimbs and preference:GetBool() end
    cvars.AddChangeCallback("pp_aug_draw_limbs",function()
        if A.RestoreWorldLimbs then A.RestoreWorldLimbs() end
        if A.ClearLimbPoseModels then A.ClearLimbPoseModels() end
        if A.ClearVehicleLimbs then A.ClearVehicleLimbs() end
        hook.Run("PP.Augmentations.WorldLimbsChanged")
    end,"PP.Augmentations.WorldLimbs")
else
    function A.CanDrawWorldLimbs() return A.Config.DrawLimbs end
end
function A.SetLimbCover(ent,cover,model)
    if cover ~= 0 and cover ~= 1 and cover ~= 2 and cover ~= 3 then
        cover=math.Clamp(tonumber(cover) or 0,0,3)
    end
    local first, second = cover > 0 and 1 or 0, cover > 1 and 1 or 0
    local last = cover > 2 and 1 or 0
    if (model or ent:GetModel() or ""):find("/myomere/myomere_leg_",1,true) then
        first, second = cover, first
    end
    if ent:GetBodygroup(0) ~= first then ent:SetBodygroup(0,first) end
    if ent:GetBodygroup(1) ~= second then ent:SetBodygroup(1,second) end
    if ent:GetBodygroup(2) ~= last then ent:SetBodygroup(2,last) end
end
function A.IsLimbBody(ent)
    return IsValid(ent) and ent:GetClass()=="prop_ragdoll" and ent:GetNW2Bool("PP_Aug_Body",false)
end
function A.LimbVisible(ply)
    if not A.Config.DrawLimbs or not IsValid(ply) then return false end
    if A.IsK9(ply) then return false end
    local _,_,_,alpha=ply:GetColor4Part()
    if A.IsLimbBody(ply) then return not ply:GetNoDraw() and alpha>0 end
    if not ply:IsPlayer() or not ply:Alive() then return false end
    if ply:GetNoDraw() or alpha<50 then return false end
    if ply:GetNWBool("PP_CoreStaffNoClipActive") or ply:GetNWBool("CloakActive") or A.ReadState(ply,"PP_Aug_Cloak","Bool",false) then return false end
    if PPPathfinder and PPPathfinder.IsInvisible and PPPathfinder.IsInvisible(ply) then return false end
    if CLIENT and PPMiniEvents and PPMiniEvents.ShouldHideGasOriginalLimbs
        and PPMiniEvents.ShouldHideGasOriginalLimbs(ply) then return false end
    if CLIENT and ply==LocalPlayer() and not ply:ShouldDrawLocalPlayer()
        and not (PP_SquadView and PP_SquadView.Rendering)
        and not (PPRaven and PPRaven.RefugeDrawViewer) then return false end
    return true
end
local function initialize(ent)
    ent:SetMoveType(MOVETYPE_NONE) ent:SetSolid(SOLID_NONE)
    ent:DrawShadow(false)
    if CLIENT then ent:AddEffects(EF_BONEMERGE+EF_BONEMERGE_FASTCULL)
    else ent:RemoveEffects(EF_BONEMERGE+EF_BONEMERGE_FASTCULL) end
    ent.DoNotDuplicate=true ent.DisableDuplicator=true
end
local skeleton={Type="anim",Base="base_anim",Spawnable=false,DisableDuplicator=true,
    DoNotDuplicate=true,RenderGroup=RENDERGROUP_TRANSLUCENT,Initialize=initialize}

function skeleton:Draw() end
function skeleton:DrawTranslucent() end
scripted_ents.Register(skeleton,"pp_aug_skeleton")
local limb={Type="anim",Base="base_anim",Spawnable=false,DisableDuplicator=true,
    DoNotDuplicate=true,RenderGroup=RENDERGROUP_TRANSLUCENT,Initialize=initialize}
function limb:SetupDataTables()
    self:NetworkVar("Entity",0,"ImplantPlayer")
    self:NetworkVar("Int",0,"ImplantSlot")
    self:NetworkVar("Int",1,"ImplantID")
end
if CLIENT then
    if A.ClearLimbPoseModels then A.ClearLimbPoseModels() end
    local poseModels={}
    local poseUsed={}
    function A.ReleaseLimbPose(ent)
        if IsValid(poseModels[ent]) then poseModels[ent]:Remove() end
        poseModels[ent]=nil
        poseUsed[ent]=nil
    end
    function A.ClearLimbPoseModels()
        for ent in pairs(poseModels) do A.ReleaseLimbPose(ent) end
    end
    function A.IsKneeling(ply)
        return (ply.mvp_phands_animationID=="kneel" or ply.mvp_phands_animationID_old=="kneel")
            and (ply.mvp_phands_animation_progress or 0)>0
    end
    function A.IsCMORig(ply)
        return string.StartWith(ply:GetModel() or "","models/hassty/scp5k/goc/goc_")
    end
    function A.UsesLimbPose(ply)
        -- Capturer le squelette animé avant le masquage des articulations GOC.
        return A.IsCMORig(ply) or A.IsLimbBody(ply) or A.IsKneeling(ply) or (PPFootIK and isfunction(PPFootIK.HasPose) and PPFootIK.HasPose(ply))
    end
    -- GetRenderTarget peut créer deux objets Lua pour la même texture.
    -- Une copie de la caméra doit retrouver son propre masque au PostPlayerDraw.
    -- Laisser les cibles anonymes ou invalides distinctes par précaution.
    local function poseTarget()
        local target=render.GetRenderTarget and render.GetRenderTarget()
        if not target or not target.GetName or target:IsErrorTexture() then return target end
        local name=target:GetName()
        if name and name~="" then return name end
        return target
    end
    function A.LimbPoseContext(ply)
        local origin=ply:GetRenderOrigin() or ply:GetPos()
        local angles=ply:GetRenderAngles() or ply:GetAngles()
        return {frame=FrameNumber(),model=ply:GetModel(),character=A.CharacterID(ply),
            x=origin.x,y=origin.y,z=origin.z,p=angles.p,yaw=angles.y,r=angles.r,
            target=poseTarget(),
            squad=PP_SquadView and PP_SquadView.Rendering,refuge=PPRaven and PPRaven.RefugeDrawViewer}
    end
    function A.SameLimbPoseContext(left,right)
        if not left or not right then return false end
        for key,value in pairs(left) do if right[key]~=value then return false end end
        for key,value in pairs(right) do if left[key]~=value then return false end end
        return true
    end
    function A.CaptureLimbPose(ply)
        if PPFootIK and isfunction(PPFootIK.Prepare) and not A.IsLimbBody(ply) then PPFootIK.Prepare(ply) end
        if not A.UsesLimbPose(ply) then ply.PPAugRenderPose=nil return end
        local context=A.LimbPoseContext(ply)
        if ply.PPAugRenderPose and A.SameLimbPoseContext(ply.PPAugRenderPose.context,context) then return end
        if A.RestoreLimbBones then A.RestoreLimbBones(ply) end
        if not A.IsLimbBody(ply) then hook.Run("PPHands.PrepareRenderPose",ply) end
        ply:InvalidateBoneCache() ply:SetupBones()
        local matrices={}
        local center=ply:GetRenderOrigin() or ply:GetPos()
        local maxDistance=math.max(1,ply:GetModelScale())^2*16384
        for bone=0,ply:GetBoneCount()-1 do
            local name=ply:GetBoneName(bone)
            local matrix=name~="__INVALIDBONE__" and ply:GetBoneMatrix(bone)
            if matrix and matrix:GetTranslation():DistToSqr(center)<=maxDistance then
                matrices[name]=matrix
            end
        end
        ply.PPAugRenderPose={frame=FrameNumber(),model=ply:GetModel(),
            origin=Vector(ply:GetRenderOrigin() or ply:GetPos()),matrices=matrices,context=context}
    end

    local function poseModel(ent)
        local model=poseModels[ent]
        if IsValid(model) and model:GetModel()~=ent:GetModel() then A.ReleaseLimbPose(ent) model=nil end
        if not IsValid(model) then
            model=ClientsideModel(ent:GetModel(),RENDERGROUP_TRANSLUCENT)
            if not IsValid(model) then return end
            model:SetNoDraw(true) model:DrawShadow(false)
            model:AddCallback("BuildBonePositions",A.ApplyLimbPoseMatrices)
            if model:GetBoneCount()==0 then model:SetupBones() end
            poseModels[ent]=model
        end
        poseUsed[ent]=RealTime()
        return model
    end
    local visualKeys, limbKeys, hideKeys = {}, {}, {}
    for slot = 1, 4 do
        visualKeys[slot] = "PP_Aug_Visual" .. slot
        limbKeys[slot] = "PP_Aug_Limb" .. slot
        hideKeys[slot] = limbKeys[slot] .. "Hide"
    end

    -- La seconde passe de la même image peut réutiliser une absence
    -- constatée. Ne jamais mémoriser la pose, le masquage ou la visibilité.
    local emptyFrame = setmetatable({}, {__mode="k"})
    function A.PrepareWorldLimbs(ply, flags, playerPass)
        local frame = playerPass and FrameNumber()
        if frame and emptyFrame[ply] == frame then return end
        if not A.CanDrawWorldLimbs() or not IsValid(ply) then return end
        local plan, checked
        -- Les quatre références répliquées font foi, même après un retour en PVS.
        -- Pas de calcul de vue, de pose ou de droits d'affichage sans prothèse.
        for slot = 1, 4 do
            local ent = ply:GetNW2Entity(visualKeys[slot])
            if not IsValid(ent) or ent:IsDormant() or ent:GetClass() ~= "pp_aug_limb" then continue end
            if not checked then
                if ply:IsDormant() or not A.LimbVisible(ply) then return end
                if playerPass and not A.ShouldPrepareCulling(ply, flags) then return end
                checked = true
            end
            if ent:GetImplantPlayer() ~= ply or ent:GetImplantSlot() ~= slot then continue end
            local id = ent:GetImplantID()
            if id <= 0 or id ~= A.ReadState(ply, limbKeys[slot], "Int", 0) then continue end
            local cover = A.ReadState(ply, hideKeys[slot], "Int", 0)
            if cover >= 3 or not util.IsValidModel(ent:GetModel()) then continue end
            local parent = ent:GetParent()
            if IsValid(parent) and not parent:IsDormant() and parent:GetParent() == ply
                and parent:GetBoneCount() > 0 and ent:GetBoneCount() > 0 then
                if not plan then plan = {slots={}, limbs={}, parents={}, context=A.LimbPoseContext(ply)} end
                plan.slots[slot], plan.limbs[slot], plan.parents[slot] = cover, ent, parent
            end
        end
        if not plan then
            if frame and not checked then emptyFrame[ply] = frame end
            return
        end
        A.CaptureLimbPose(ply)
        plan.pose=A.UsesLimbPose(ply)
        if plan.pose then
            if not ply.PPAugRenderPose or not next(ply.PPAugRenderPose.matrices or {}) then return end
            for slot,ent in pairs(plan.limbs) do
                local model=poseModel(ent)
                if not IsValid(model) or model:GetBoneCount()==0 then plan.slots[slot]=nil plan.limbs[slot]=nil plan.parents[slot]=nil end
            end
        end
        if next(plan.slots) then return plan end
    end

    -- Les copies de membres partagent la pose du personnage, jamais le masque
    -- réduit du vêtement. Sur une articulation manquante ou aberrante, garder
    -- la liaison locale du modèle de la prothèse avec son parent animé.
    local function usableJoint(matrix, reference, limit)
        if not matrix or not (matrix:GetTranslation():DistToSqr(reference) <= limit) then return false end
        local scale = matrix:GetScale()
        return scale.x > .04 and scale.y > .04 and scale.z > .04 and scale:LengthSqr() < 192
    end

    function A.ApplyLimbPoseMatrices(model, count)
        local source = model.PPAugSourceMatrices
        if not source or not next(source) then return end
        local rig = model.PPAugPoseRig
        if not rig or rig.model ~= model:GetModel() or rig.count ~= count then
            rig = {model = model:GetModel(), count = count, names = {}, parents = {}, limits = {}, final = {}}
            for bone = 0, count - 1 do
                local name = model:GetBoneName(bone)
                if name ~= "__INVALIDBONE__" then
                    rig.names[bone] = name
                    rig.parents[bone] = model:GetBoneParent(bone)
                end
            end
            model.PPAugPoseRig = rig
        end
        local final = rig.final
        local origin = model:GetRenderOrigin() or model:GetPos()
        local scale2 = math.max(1, model:GetModelScale()) ^ 2
        local function resolve(bone)
            if final[bone] ~= nil then return final[bone] end
            local name = rig.names[bone]
            if not name then return end
            final[bone] = false
            local parent = rig.parents[bone]
            local base = parent and parent >= 0 and resolve(parent)
            local limit = rig.limits[bone]
            local original, joint
            if base and not limit then
                original, joint = model:GetBoneMatrix(bone), model:GetBoneMatrix(parent)
                if original and joint then
                    -- Tolérance aux proportions du personnage et aux os auxiliaires.
                    local length = original:GetTranslation():Distance(joint:GetTranslation())
                    limit = (length * 1.65 + 5) ^ 2
                    rig.limits[bone] = limit
                end
            end
            local value = source[name]
            if not usableJoint(value, base and base:GetTranslation() or origin, (limit or 16384) * scale2) then
                original = original or model:GetBoneMatrix(bone)
                if base and original then
                    joint = joint or model:GetBoneMatrix(parent)
                    local inverse = joint and joint:GetInverse()
                    value = inverse and base * inverse * original or base
                else
                    value = original
                end
            end
            final[bone] = value or false
            return value
        end
        -- Attendre d'avoir lu toutes les matrices locales avant de les remplacer.
        for bone = 0, count - 1 do resolve(bone) end
        for bone = 0, count - 1 do
            if final[bone] then model:SetBoneMatrix(bone, final[bone]) end
            final[bone] = nil
        end
        model.PPAugPoseBuild = (model.PPAugPoseBuild or 0) + 1
    end
    function A.SyncLimbAppearance(model,source)
        local state=model.PPAugAppearance
        if not state or state.source~=source or state.model~=source:GetModel() then
            state={source=source,model=source:GetModel(),groups=source:GetNumBodyGroups(),materials=#source:GetMaterials(),body={},sub={}}
            model.PPAugAppearance=state
        end
        local skin,material=source:GetSkin(),source:GetMaterial()
        if state.skin~=skin then model:SetSkin(skin) state.skin=skin end
        if state.material~=material then model:SetMaterial(material) state.material=material end
        for index=0,state.groups-1 do
            local value=source:GetBodygroup(index)
            if state.body[index]~=value then model:SetBodygroup(index,value) state.body[index]=value end
        end
        for index=0,state.materials-1 do
            local value=source:GetSubMaterial(index)
            if not state.ready or state.sub[index]~=value then model:SetSubMaterial(index,value) state.sub[index]=value end
        end
        state.ready=true
    end
    function A.PrepareLimbCopy(model,matrices)
        if not IsValid(model) or not istable(matrices) or not next(matrices) then return false end
        local ok,ready=xpcall(function()
            local count=model:GetBoneCount()
            if count==0 then model:SetupBones() count=model:GetBoneCount() end
            if count<=0 then return false end
            local matched=false
            for bone=0,count-1 do
                local name=model:GetBoneName(bone)
                if name~="__INVALIDBONE__" and matrices[name] then matched=true break end
            end
            if not matched then return false end
            model.PPAugSourceMatrices=matrices
            local build=model.PPAugPoseBuild
            model:InvalidateBoneCache() model:SetupBones()
            if model.PPAugPoseBuild==build then A.ApplyLimbPoseMatrices(model,count) end
            for bone=0,count-1 do
                local name=model:GetBoneName(bone)
                if matrices[name] and model:GetBoneMatrix(bone) then return true end
            end
            return false
        end,debug.traceback)
        if not ok and (A.NextCopyError or 0)<RealTime() then
            A.NextCopyError=RealTime()+5 ErrorNoHalt("[PP Implants copie] "..tostring(ready).."\n")
        end
        return ok and ready==true
    end
    local drawingLimb
    function A.DrawLimbPose(ply,parent,ent,reuse)
        local kneel=A.UsesLimbPose(ply)
        if not kneel then
            -- DrawModel peut rappeler DrawTranslucent pendant ce même dessin.
            -- Conserver sa modulation mais ne pas recalculer deux fois le squelette.
            local previous = drawingLimb
            if previous ~= ent and not reuse then
                parent:AddEffects(EF_BONEMERGE+EF_BONEMERGE_FASTCULL)
                ent:AddEffects(EF_BONEMERGE+EF_BONEMERGE_FASTCULL)
                ply:SetupBones() parent:InvalidateBoneCache() parent:SetupBones()
                ent:InvalidateBoneCache() ent:SetupBones()
            end
            local r,g,b=render.GetColorModulation()
            local blend=render.GetBlend()
            local cr,cg,cb,ca=ent:GetColor4Part()
            render.SetColorModulation(r*cr/255,g*cg/255,b*cb/255)
            render.SetBlend(blend*ca/255)
            drawingLimb = ent
            local ok,err=pcall(ent.DrawModel,ent)
            drawingLimb = previous
            render.SetColorModulation(r,g,b) render.SetBlend(blend)
            if not ok then error(err) end
            return
        end
        local model=poseModel(ent)
        if not IsValid(model) then return end
        local red,green,blue=render.GetColorModulation()
        local blend=render.GetBlend()
        local ok,err=xpcall(function()
            local pose=ply.PPAugRenderPose
            if not pose or not A.SameLimbPoseContext(pose.context,A.LimbPoseContext(ply)) then
                A.CaptureLimbPose(ply) pose=ply.PPAugRenderPose
            end
            if not pose then return end

            model.PPAugSourceMatrices=pose.matrices
            model:SetPos(ply:GetRenderOrigin() or ply:GetPos())
            model:SetAngles(ply:GetRenderAngles() or ply:GetAngles())
            A.SyncLimbAppearance(model,ent)
            local color=ent:GetColor()
            if A.IsLimbBody(ply) then
                local bodyColor=ply:GetColor()
                color=Color(color.r*bodyColor.r/255,color.g*bodyColor.g/255,color.b*bodyColor.b/255,color.a*bodyColor.a/255)
            end
            render.SetColorModulation(red*color.r/255,green*color.g/255,blue*color.b/255)
            render.SetBlend(blend*color.a/255)
            local build=model.PPAugPoseBuild
            model:InvalidateBoneCache() model:SetupBones()
            if model.PPAugPoseBuild==build then A.ApplyLimbPoseMatrices(model,model:GetBoneCount()) end
            model:DrawModel()
        end,debug.traceback)
        render.SetColorModulation(red,green,blue) render.SetBlend(blend)
        if not ok and (A.NextPoseError or 0)<RealTime() then
            A.NextPoseError=RealTime()+5 ErrorNoHalt("[PP Implants pose] "..tostring(err).."\n")
        end
    end
    function limb:DrawTranslucent()
        local ply=self:GetImplantPlayer()

        if IsValid(ply) and ply:IsPlayer() and A.DrawPlayerLimbs and not A.DrawingPlayerLimbs then return end
        local slot=self:GetImplantSlot()
        if not A.CanDrawWorldLimbs() or not A.LimbVisible(ply) or slot<1 or slot>4 or ply:IsDormant() then return end
        if A.IsLimbBody(ply) then
            local plan=ply.PPAugPreparedWorldLimbs
            if not plan or plan.limbs[slot]~=self or not A.SameLimbPoseContext(plan.context,A.LimbPoseContext(ply)) then return end
        end
        if A.ReadState(ply,"PP_Aug_Limb"..slot,"Int",0)~=self:GetImplantID()
            or A.ReadState(ply,"PP_Aug_Limb"..slot.."Hide","Int",0)>=3 then return end
        local parent=self:GetParent()
        if not IsValid(parent) or parent:GetParent()~=ply then return end
        if A.RestoreLimbBones then A.RestoreLimbBones(ply) end
        A.DrawLimbPose(ply,parent,self)
    end
    limb.Draw=limb.DrawTranslucent
    function limb:OnRemove() A.ReleaseLimbPose(self) end
    hook.Add("PreCleanupMap","PP.Augmentations.Pose",A.ClearLimbPoseModels)
    hook.Add("ShutDown","PP.Augmentations.Pose",A.ClearLimbPoseModels)
    timer.Create("PP.Augmentations.Pose",1,0,function()
        for ent in pairs(poseModels) do
            local p=IsValid(ent) and ent:GetImplantPlayer()
            if not IsValid(p) or not A.CanDrawWorldLimbs() or not A.LimbVisible(p)
                or RealTime()-(poseUsed[ent] or 0)>2 then A.ReleaseLimbPose(ent) end
        end
    end)
end
scripted_ents.Register(limb,"pp_aug_limb")
if not SERVER then return end

local visualKeys = {"PP_Aug_Visual1", "PP_Aug_Visual2", "PP_Aug_Visual3", "PP_Aug_Visual4"}
local mergeFlags = EF_BONEMERGE + EF_BONEMERGE_FASTCULL
local slotKeys = {"1", "2", "3", "4"}

function A.RemoveVisuals(ply)
    local state=ply.PP_AugVisuals
    if not state then return end
    for slot,ent in pairs(state.limbs) do
        if IsValid(ent) then ent:Remove() end
        if IsValid(ply) then ply:SetNW2Entity(visualKeys[slot],NULL) end
    end
    if IsValid(state.skeleton) then state.skeleton:Remove() end
    ply.PP_AugVisuals=nil
end
function A.SyncVisuals(ply,data)
    if not IsValid(ply) then return end
    if not A.Config.DrawLimbs or (not A.IsLimbBody(ply) and not ply:Alive()) or not next(data.slots) then A.RemoveVisuals(ply) return end
    local state=ply.PP_AugVisuals
    if state and not IsValid(state.skeleton) then A.RemoveVisuals(ply) state=nil end
    if not state then
        local proxy=ents.Create("pp_aug_skeleton")
        if not IsValid(proxy) then return end
        proxy:SetModel("models/player/breen.mdl") proxy:SetPos(ply:GetPos())
        proxy:Spawn()
        proxy:SetParent(ply)
        proxy:SetLocalPos(vector_origin) proxy:SetLocalAngles(angle_zero)
        ply:DeleteOnRemove(proxy)
        state={skeleton=proxy,limbs={}} ply.PP_AugVisuals=state
    end
    if state.skeleton:GetParent()~=ply then
        state.skeleton:SetParent(ply) state.skeleton:SetLocalPos(vector_origin) state.skeleton:SetLocalAngles(angle_zero)
    end
    if bit.band(state.skeleton:GetEffects(),mergeFlags) ~= 0 then state.skeleton:RemoveEffects(mergeFlags) end
    for slot=1,4 do
        local value=data.slots[slotKeys[slot]]
        local def=value and A.GetDefinition(slot,value.id)
        local ent=state.limbs[slot]
        if not def or not isstring(def.Model) then
            if IsValid(ent) then ent:Remove() end
            state.limbs[slot]=nil
            if ent or ply:GetNW2Entity(visualKeys[slot]) ~= NULL then ply:SetNW2Entity(visualKeys[slot],NULL) end
        else
            if not IsValid(ent) then
                ent=ents.Create("pp_aug_limb")
                if not IsValid(ent) then continue end
                ent:SetModel(def.Model) ent:SetPos(ply:GetPos())
                ent:SetImplantPlayer(ply) ent:SetImplantSlot(slot) ent:SetImplantID(value.id)
                ent:Spawn()
                ent:SetParent(state.skeleton) ent:SetLocalPos(vector_origin) ent:SetLocalAngles(angle_zero)
                state.skeleton:DeleteOnRemove(ent) state.limbs[slot]=ent
            end
            if ent:GetModel()~=def.Model then ent:SetModel(def.Model) end
            if ent:GetParent()~=state.skeleton then
                ent:SetParent(state.skeleton) ent:SetLocalPos(vector_origin) ent:SetLocalAngles(angle_zero)
            end

            if bit.band(ent:GetEffects(),mergeFlags) ~= 0 then ent:RemoveEffects(mergeFlags) end
            if ent:GetImplantPlayer() ~= ply then ent:SetImplantPlayer(ply) end
            if ent:GetImplantSlot() ~= slot then ent:SetImplantSlot(slot) end
            if ent:GetImplantID() ~= value.id then ent:SetImplantID(value.id) end
            local skin = value.skin or 0
            if skin ~= 0 then skin = math.Clamp(skin,0,math.max(0,ent:SkinCount()-1)) end
            if ent:GetSkin() ~= skin then ent:SetSkin(skin) end
            local red,green,blue,alpha = ent:GetColor4Part()
            local tint = value.color
            if red ~= tint.r or green ~= tint.g or blue ~= tint.b or alpha ~= 255 then
                ent:SetColor(Color(tint.r,tint.g,tint.b))
            end
            A.SetLimbCover(ent,value.hide,def.Model)
            if ply:GetNW2Entity(visualKeys[slot]) ~= ent then ply:SetNW2Entity(visualKeys[slot],ent) end
        end
    end
end
hook.Add("PlayerDeath","PP.Augmentations.VisualDeath",A.RemoveVisuals)
hook.Add("PlayerDisconnected","PP.Augmentations.VisualDisconnect",A.RemoveVisuals)
hook.Add("PreCleanupMap","PP.Augmentations.VisualCleanup",function()
    for _,ply in player.Iterator() do A.RemoveVisuals(ply) end
end)

local syncVisuals = A.SyncVisuals
-- Les mutations sont appliquées immédiatement. Répartir uniquement la
-- vérification périodique des parents et des modèles sur les deux secondes.
PPGM.Library.PlayerTimer("PP.Augmentations.VisualAudit", 2, function(ply)
    local data = ply.PP_AugData
    if not data or (A.SyncVisuals == syncVisuals and A.NoLimbSlots(data))
        or A.CharacterID(ply) ~= ply.PP_AugCharacter then
        A.RemoveVisuals(ply)
    else
        A.SyncVisuals(ply, A.Effective(data, ply))
    end
end)

