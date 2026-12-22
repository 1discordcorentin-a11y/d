-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/cl_gas_models.lua
local ME=PPMiniEvents
local tracked=setmetatable({},{__mode="k"})
local nextError=0
local badMaterials={}
local function materialExists(path)
    if not isstring(path) or path=="" then return true end
    if badMaterials[path]==nil then badMaterials[path]=Material(path):IsError() end
    return not badMaterials[path]
end
function ME.GasModelHasBody(model)

    return IsValid(model) and model:LookupBone("ValveBiped.Bip01_Pelvis")~=nil
        and model:LookupBone("ValveBiped.Bip01_Head1")~=nil
        and model:LookupBone("ValveBiped.Bip01_L_Foot")~=nil
        and model:LookupBone("ValveBiped.Bip01_R_Foot")~=nil
end
function ME.SafeGasRandomAppearance(model)
    model:SetSkin(math.random(0,math.max(0,model:SkinCount()-1)))

    for _,bg in ipairs(model:GetBodyGroups()) do
        local name=string.lower(bg.name or "")
        local cosmetic=false
        for _,key in ipairs({"helmet","casque","goggle","lunette","pouch","sacoche","backpack","chapeau"}) do
            if string.find(name,key,1,true) then cosmetic=true break end
        end
        if cosmetic then model:SetBodygroup(bg.id,math.random(0,math.max(0,model:GetBodygroupCount(bg.id)-1))) end
    end
end
function ME.SanitizeGasMaterials(model)
    if not materialExists(model:GetMaterial()) then model:SetMaterial("") end
    for i,path in ipairs(model:GetMaterials()) do
        local override=model:GetSubMaterial(i-1)
        if override and override~="" and not materialExists(override) then model:SetSubMaterial(i-1,nil) end
        if not materialExists(path) then

            model:SetSubMaterial(i-1,"models/debug/debugwhite")
        end
    end
end

function ME.RemoveGasModel(body)
    if body==nil then return end
    local state=tracked[body]
    local limbs=state and state.limbs or (IsValid(body) and body.PPMEGasLimbs) or {}
    local A=PP_Augmentations
    if A and A.RestoreLimbBones then A.RestoreLimbBones(body) end
    for _,limb in pairs(limbs) do if IsValid(limb) then limb:Remove() end end
    tracked[body]=nil
    if IsValid(body) then body.PPMEGasLimbs=nil body:Remove() end
end
local function appearance(model,source)
    model:SetSkin(source:GetSkin()) model:SetMaterial(source:GetMaterial())
    model:SetColor(source:GetColor())
    for _,bg in ipairs(model:GetBodyGroups()) do model:SetBodygroup(bg.id,source:GetBodygroup(bg.id)) end
    for i=0,#model:GetMaterials()-1 do model:SetSubMaterial(i,source:GetSubMaterial(i)) end
end
local function syncGasLimbs(body,source)
    local state=tracked[body]
    if not state then return end
    local A=PP_Augmentations
    if A and A.RestoreLimbBones then A.RestoreLimbBones(body) end
    for slot,limb in pairs(state.limbs) do if IsValid(limb) then limb:Remove() end state.limbs[slot]=nil end
    body.PPMEGasLimbs=state.limbs body.PPMEGasCovers={} body.PPMEGasRequestedCovers={}
    if not A or not A.CanDrawWorldLimbs or not A.CanDrawWorldLimbs() or not A.ApplyLimbPoseMatrices or not IsValid(source) then return end
    for slot=1,4 do
        local key="PP_Aug_Limb"..slot
        local id,cover=source:GetNW2Int(key,0),source:GetNW2Int(key.."Hide",0)
        local def=A.GetDefinition(slot,id)
        if not def or not isstring(def.Model) or not util.IsValidModel(def.Model) then continue end

        if cover>=3 then continue end
        local limb=ClientsideModel(def.Model,RENDERGROUP_OPAQUE)
        if not IsValid(limb) then continue end
        body.PPMEGasLimbs[slot]=limb body.PPMEGasRequestedCovers[slot]=cover
        limb:SetNoDraw(true) limb:DrawShadow(false)
        limb:AddCallback("BuildBonePositions",A.ApplyLimbPoseMatrices)
        local visual=source:GetNW2Entity("PP_Aug_Visual"..slot)
        if IsValid(visual) and visual:GetModel()==def.Model then appearance(limb,visual)
        else

            limb:SetSkin(source:GetNW2Int(key.."Skin",0))
            local c=source:GetNW2Vector(key.."Color",Vector(1,1,1))
            limb:SetColor(Color(c.x*255,c.y*255,c.z*255))
            A.SetLimbCover(limb,cover)
        end
        ME.SanitizeGasMaterials(limb)
    end
end
function ME.CopyGasAppearance(body,source)
    tracked[body]={limbs={},source=source} body:DrawShadow(false) body:SetLOD(0)
    body.GetPlayerColor=function() return Vector(.35,.55,.65) end
    if not IsValid(source) then return end
    appearance(body,source)
    ME.SanitizeGasMaterials(body)
    local playerColor=source:GetPlayerColor()
    body.GetPlayerColor=function() return playerColor end
    syncGasLimbs(body,source)
end
hook.Add("PP.Augmentations.WorldLimbsChanged","PPME.GasLimbs",function()
    for body,state in pairs(tracked) do if IsValid(body) then syncGasLimbs(body,state.source) end end
end)
local function animate(body,target)
    body:SetPos(target:GetRenderOrigin() or target:GetPos())
    body:SetAngles(target:GetRenderAngles() or target:GetAngles())
    local seq=body:LookupSequence(target:GetSequenceName(target:GetSequence()))
    if seq and seq>=0 then
        if body:GetSequence()~=seq then body:ResetSequence(seq) end
        body:SetCycle(target:GetCycle())
    end
    for i=0,target:GetNumPoseParameters()-1 do
        local name=target:GetPoseParameterName(i)
        local lo,hi=target:GetPoseParameterRange(i)
        if name then body:SetPoseParameter(name,Lerp(target:GetPoseParameter(name),lo,hi)) end
    end
end
function ME.DrawGasModel(body,target,flags)
    if not IsValid(body) then return false end
    local A=PP_Augmentations
    local red,green,blue=render.GetColorModulation()
    local blend=render.GetBlend()
    local function tint(model)
        local c=model:GetColor()
        render.SetColorModulation(red*c.r/255,green*c.g/255,blue*c.b/255)
        render.SetBlend(blend*c.a/255)
    end
    local ok,err=xpcall(function()
        if IsValid(target) then animate(body,target) end
        if A and A.RestoreLimbBones then A.RestoreLimbBones(body) end
        body:InvalidateBoneCache() body:SetupBones()
        local matrices={}
        local prepared,slots={},{}
        local drawLimbs=A and A.CanDrawWorldLimbs and A.CanDrawWorldLimbs()
        if drawLimbs and next(body.PPMEGasLimbs or {}) then

            for bone=0,body:GetBoneCount()-1 do
                local matrix=body:GetBoneMatrix(bone)
                if matrix then matrices[body:GetBoneName(bone)]=Matrix(matrix) end
            end
            local covers=body.PPMEGasRequestedCovers or body.PPMEGasCovers or {}
            for slot,limb in pairs(body.PPMEGasLimbs) do
                if IsValid(limb) then
                    limb:SetPos(body:GetPos()) limb:SetAngles(body:GetAngles())
                    if A.PrepareLimbCopy(limb,matrices) and covers[slot]~=nil then
                        prepared[slot]=limb slots[slot]=covers[slot]
                    end
                end
            end
        end
        body.PPMEGasCovers=slots
        if next(slots) and A.HideLimbBones then A.HideLimbBones(body,slots) end
        tint(body) body:DrawModel(flags)
        if A and A.RestoreLimbBones then A.RestoreLimbBones(body) end
        for _,limb in pairs(prepared) do
            tint(limb) limb:DrawModel(flags)
        end
    end,debug.traceback)
    if A and A.RestoreLimbBones then A.RestoreLimbBones(body) end
    render.SetColorModulation(red,green,blue) render.SetBlend(blend)
    if not ok and RealTime()>nextError then
        nextError=RealTime()+10 ErrorNoHalt("[PP Gaz / modèle] "..tostring(err).."\n")
    end
    return ok
end
for _,event in ipairs({"ShutDown","PreCleanupMap","PPChar_CharacterMenuOpened","OnReloaded"}) do
    hook.Add(event,"PPME.GasModels",function()
        for body in pairs(tracked) do ME.RemoveGasModel(body) end
    end)
end

