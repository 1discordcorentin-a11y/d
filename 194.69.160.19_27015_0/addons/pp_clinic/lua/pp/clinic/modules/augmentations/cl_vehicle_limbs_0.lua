-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/cl_vehicle_limbs.lua
local A=PP_Augmentations
if A.ClearVehicleLimbs then A.ClearVehicleLimbs() end
local states={}

local meta=FindMetaTable("Entity")
A.VehicleNativeDraw=A.VehicleNativeDraw or meta.DrawModel
local nativeDraw=A.VehicleNativeDraw
meta.DrawModel=function(model,...)
    local state=states[model]
    if state and not state.drawing then
        state.drawing=true
        local args={...}
        local ok,err=xpcall(function() A.DrawVehicleLimbs(model,state,unpack(args)) end,debug.traceback)
        state.drawing=false
        if not ok then
            A.RestoreLimbBones(model)
            if (A.NextVehicleLimbError or 0)<RealTime() then
                A.NextVehicleLimbError=RealTime()+5 ErrorNoHalt("[PP Implants véhicule] "..tostring(err).."\n")
            end
            return nativeDraw(model,...)
        end
        return
    end
    return nativeDraw(model,...)
end
local function releaseParts(state)
    for slot,part in pairs(state.parts) do if IsValid(part) then part:Remove() end state.parts[slot]=nil end
end
function A.ClearVehicleLimbs()
    for model,state in pairs(states) do
        releaseParts(state)
        if IsValid(model) then
            A.RestoreLimbBones(model)
        end
        states[model]=nil
    end
end
function A.VehicleLimbsVisible(ply)
    if not A.CanDrawWorldLimbs() or not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or not ply:InVehicle() then return false end

    if ply:GetColor().a<50 or ply:GetMaterial()=="models/effects/vol_light001" then return false end
    for _,key in ipairs({"PP_CoreStaffNoClipActive","CloakActive","PP_Aug_Cloak","sam_cloaked","PPChar_NoActiveCharacter","PPRaven_InDimension"}) do
        if A.ReadState(ply,key,"Bool",false) then return false end
    end
    if PPMiniEvents and PPMiniEvents.ShouldHideGasOriginalLimbs and PPMiniEvents.ShouldHideGasOriginalLimbs(ply) then return false end
    return true
end
function A.DrawVehicleLimbs(model,state,...)
    local ply=state.ply
    if not A.VehicleLimbsVisible(ply) then A.RestoreLimbBones(model) releaseParts(state) return state.original(model,...) end
    local slots,sources,covers={},{},{}
    for slot=1,4 do
        local source=ply:GetNW2Entity("PP_Aug_Visual"..slot)
        local cover=A.ReadState(ply,"PP_Aug_Limb"..slot.."Hide","Int",0)
        local valid=IsValid(source) and source:GetClass()=="pp_aug_limb"
            and source:GetImplantPlayer()==ply and source:GetImplantSlot()==slot and not source:IsDormant()
            and source:GetImplantID()==A.ReadState(ply,"PP_Aug_Limb"..slot,"Int",0)
            and cover<3 and util.IsValidModel(source:GetModel())
        local part=state.parts[slot]
        if IsValid(part) and (not valid or part:GetModel()~=source:GetModel()) then part:Remove() part=nil state.parts[slot]=nil end
        if valid and not IsValid(part) then
            part=ClientsideModel(source:GetModel(),RENDERGROUP_TRANSLUCENT)
            if IsValid(part) then
                part:SetNoDraw(true) part:DrawShadow(false)
                part:AddCallback("BuildBonePositions",A.ApplyLimbPoseMatrices)
                state.parts[slot]=part
            end
        end
        if valid and IsValid(part) then covers[slot]=cover sources[slot]=source end
    end
    if not next(sources) then return state.original(model,...) end
    A.RestoreLimbBones(model)
    model:InvalidateBoneCache() model:SetupBones()
    local matrices={}
    for bone=0,model:GetBoneCount()-1 do
        local matrix=model:GetBoneMatrix(bone)
        if matrix then matrices[model:GetBoneName(bone)]=Matrix(matrix) end
    end
    for slot,source in pairs(sources) do
        local part=state.parts[slot]
        part:SetPos(model:GetRenderOrigin() or model:GetPos())
        part:SetAngles(model:GetRenderAngles() or model:GetAngles())
        A.SyncLimbAppearance(part,source)
        if A.PrepareLimbCopy(part,matrices) then slots[slot]=covers[slot] else sources[slot]=nil end
    end
    if not next(slots) then return state.original(model,...) end
    local args={...}
    local r,g,b=render.GetColorModulation()
    local blend=render.GetBlend()
    local ok,err=xpcall(function()
        A.HideLimbBones(model,slots)
        state.original(model,unpack(args))
        A.RestoreLimbBones(model)
        for slot,source in pairs(sources) do
            local part=state.parts[slot]
            local color=source:GetColor()
            render.SetColorModulation(r*color.r/255,g*color.g/255,b*color.b/255)
            render.SetBlend(blend*color.a/255)
            part:DrawModel()
        end
    end,debug.traceback)
    A.RestoreLimbBones(model)
    render.SetColorModulation(r,g,b) render.SetBlend(blend)
    if not ok and (A.NextVehicleLimbError or 0)<RealTime() then
        A.NextVehicleLimbError=RealTime()+5 ErrorNoHalt("[PP Implants véhicule] "..tostring(err).."\n")
    end
end
function A.AttachVehicleLimbs(model,ply)
    if not IsValid(model) or not IsValid(ply) then return end
    local state=states[model]
    if not state then
        state={ply=ply,parts={},original=nativeDraw}
        states[model]=state
    elseif state.ply~=ply then releaseParts(state) state.ply=ply end
end
timer.Create("PP.Augmentations.VehicleLimbs",1,0,function()
    for model,state in pairs(states) do
        if not IsValid(model) or not A.VehicleLimbsVisible(state.ply) then
            releaseParts(state)
            if not IsValid(model) then states[model]=nil end
        end
    end
end)
hook.Add("PreCleanupMap","PP.Augmentations.VehicleLimbs",A.ClearVehicleLimbs)
hook.Add("ShutDown","PP.Augmentations.VehicleLimbs",A.ClearVehicleLimbs)

