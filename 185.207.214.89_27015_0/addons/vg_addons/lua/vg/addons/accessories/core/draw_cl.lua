-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/accessories/core/draw_cl.lua
local a = vg.accessories
local attached = {}
local unavailable = {}
local headBounds = {}
local drawingMerged = false

function a.trackHeadTop(owner, model, target)
    if not owner:IsPlayer() or (target ~= a.categories.hats.targetBone and target ~= "Head") then return end

    local path, sequence = model:GetModel(), model:GetSequence()
    local bySequence = headBounds[path]
    if not bySequence then
        bySequence = {}
        headBounds[path] = bySequence
    end
    local bounds = bySequence[sequence]
    if not bounds then
        local info = model:GetSequenceInfo(sequence)
        local mins, maxs = info and info.bbmin, info and info.bbmax
        if not mins or not maxs or mins == maxs then mins, maxs = model:GetModelBounds() end
        if mins == maxs then return end
        bounds = {mins, maxs}
        bySequence[sequence] = bounds
    end

    local mins, maxs = bounds[1], bounds[2]
    local ang, scale, shape = model:GetAngles(), model:GetModelScale(), model.vgAccessoryShape
    local x = ang:Forward().z * scale * (shape and shape.x or 1)
    local y = -ang:Right().z * scale * (shape and shape.y or 1)
    local z = ang:Up().z * scale * (shape and shape.z or 1)
    local top = model:GetPos().z + math.max(mins.x * x, maxs.x * x)
        + math.max(mins.y * y, maxs.y * y) + math.max(mins.z * z, maxs.z * z)

    local frame = FrameNumber()
    if owner.vgAccessoryHeadTopFrame ~= frame or top > owner.vgAccessoryHeadTop then
        owner.vgAccessoryHeadTop, owner.vgAccessoryHeadTopFrame = top, frame
    end
end

function a.getSequenceBounds(ent)
    local sequence = ent:GetSequenceInfo(ent:GetSequence())
    if sequence and sequence.bbmin and sequence.bbmax and sequence.bbmin ~= sequence.bbmax then
        local shape = ent.vgAccessoryShape
        if shape then return sequence.bbmin * shape, sequence.bbmax * shape end
        return sequence.bbmin, sequence.bbmax
    end
end

function a.applyAppearance(ent, item, merged, depth)
    if not IsValid(ent) or not item then return end
    local previous = ent.vgBaseShape or ent.vgAccessoryShape
    if not merged and (previous ~= item.shape or ent.vgHairDepth ~= depth) then
        local shape = item.shape
        if depth then shape = Vector((shape and shape.x or 1) * depth, shape and shape.y or 1, shape and shape.z or 1) end
        if shape then
            local transform = Matrix()
            transform:SetScale(shape)
            ent:EnableMatrix("RenderMultiply", transform)
        else
            ent:DisableMatrix("RenderMultiply")
        end
        ent.vgAccessoryShape, ent.vgBaseShape, ent.vgHairDepth = shape, item.shape, depth
    end
    local skin = item.skin or 0
    if ent:GetSkin() ~= skin then ent:SetSkin(skin) end
    local bySkin = item.materialsBySkin
    local materials = bySkin and (bySkin[skin] or bySkin[tostring(skin)]) or item.materials
    if ent.vgAccessoryMaterials == materials then return end
    for index in pairs(ent.vgAccessoryMaterials or {}) do
        ent:SetSubMaterial(tonumber(index) - 1, nil)
    end
    for index, path in pairs(materials or {}) do
        ent:SetSubMaterial(tonumber(index) - 1, path)
    end
    ent.vgAccessoryMaterials = materials
end

local function removeModel(model)
    if IsValid(model) then model:Remove() end
end

function a.clearPreview(owner)
    local pieces = attached[owner]
    if not pieces then return end
    attached[owner] = nil
    for _, model in pairs(pieces) do removeModel(model) end
end

hook.Add("EntityRemoved", "vg.accessories.release", a.clearPreview)
hook.Add("ShutDown", "vg.accessories.release", function()
    for owner in pairs(attached) do a.clearPreview(owner) end
end)

local headCos, headSin = math.cos(math.rad(5)), math.sin(math.rad(5))
function a.fitEyeHeight(owner, anchor, headAngle, glasses)
    local id = owner:LookupAttachment("eyes")
    local eye = id and id > 0 and owner:GetAttachment(id)
    if not eye then return anchor end
    local up = headAngle:Forward()
    local scale = owner:GetModelScale()
    local delta = eye.Pos - anchor
    anchor = anchor + up * math.Clamp(delta:Dot(up) - 3.37 * scale, -1.35 * scale, 1.35 * scale)
    if glasses then
        local forward = headAngle:Right() * headCos + headAngle:Up() * headSin
        anchor = anchor + forward * math.Clamp(delta:Dot(forward) - 3.85 * scale, -0.6 * scale, 0.6 * scale)
    end
    return anchor
end

local femaleBodyAnchors = {
    ["ValveBiped.Bip01_Neck1"] = {Vector(-0.978, 0.549, -0.013), Angle(0, -16.62, 0)},
    ["ValveBiped.Bip01_Spine2"] = {Vector(-0.738, -1.266, 0.016), Angle(0, 4.51, 0)},
    ["ValveBiped.Bip01_R_Clavicle"] = {Vector(0.422, -0.14, 1.191), Angle(-3.16, -3.24, -5.67)},
    ["ValveBiped.Bip01_Pelvis"] = {Vector(-0.029, 0.101, 0.197), Angle(0, -1.62, 0)}
}
local femaleCitizenModels = {}
for _, folder in ipairs({"player", "humans"}) do
    for _, group in ipairs({"group01", "group02", "group03", "group03m"}) do
        for index = 1, 7 do
            femaleCitizenModels[string.format("models/%s/%s/female_%02d.mdl", folder, group, index)] = index
        end
    end
end

local ponytailFit = {
    ["models/headgear/models/balaclava.mdl"] = {depth = 1.15, front = 4.39},
    ["models/sal/halloween/headwrap1.mdl"] = {depth = 1.08, front = 5.80},
    ["models/sal/halloween/headwrap2.mdl"] = {depth = 1.08, front = 6.21}
}

function a.fitMaskDepth(owner, item, pos, ang, scale)
    local fit = ponytailFit[item.model]
    if not fit or femaleCitizenModels[string.lower(owner:GetModel() or "")] ~= 2 then return pos end
    local shift = fit.front * (fit.depth - 1) * (item.shape and item.shape.x or 1) * scale
    return pos - ang:Forward() * shift, fit.depth
end

function a.getHatFit(owner, anchor, headAngle, scale)
    if femaleCitizenModels[string.lower(owner:GetModel() or "")] then
        return anchor + (headAngle:Right() * 0.48 - headAngle:Forward() * 0.33) * scale, scale * 0.93
    end
    return anchor, scale
end

function a.getBodyAnchor(owner, boneName, matrix)
    local pos, ang = matrix:GetTranslation(), matrix:GetAngles()
    local fit = femaleBodyAnchors[boneName]
    if fit and femaleCitizenModels[string.lower(owner:GetModel() or "")] then
        return LocalToWorld(fit[1] * owner:GetModelScale(), fit[2], pos, ang)
    end
    return pos, ang
end

local mergeUnitScale = Vector(1, 1, 1)

local function transformMergedBones(model, count)
    local transform = model.vgMergeTransform
    if not transform then return end

    for bone = 0, count - 1 do
        local matrix = model:GetBoneName(bone) ~= "__INVALIDBONE__" and model:GetBoneMatrix(bone)
        if matrix then model:SetBoneMatrix(bone, transform * matrix) end
    end
end

local function place(owner, model, item, offset, target)
    local bone = owner:LookupBone(target)
    local matrix = bone and owner:GetBoneMatrix(bone)
    if not matrix then return false end
    local anchor, ang = a.getBodyAnchor(owner, target, matrix)
    local scale = owner:GetModelScale()
    if item.category == "hats" and target == a.categories.hats.targetBone then
        anchor, scale = a.getHatFit(owner, anchor, ang, scale)
    end
    if (item.eyeFit or item.category == "glasses") and target == a.categories.glasses.targetBone then
        anchor = a.fitEyeHeight(owner, anchor, ang, item.category == "glasses")
    end
    local rot = item.ang or angle_zero
    ang:RotateAroundAxis(ang:Forward(), rot.p + 270)
    ang:RotateAroundAxis(ang:Right(), rot.y + 270)
    ang:RotateAroundAxis(ang:Up(), rot.r - 5)
    local p = (item.pos or vector_origin) + offset
    local delta = (ang:Forward() * p.x + ang:Right() * p.y + ang:Up() * p.z) * scale
    local depth
    if item.bonemerge then
        if model:GetParent() ~= owner then
            model:SetParent(owner)
            model:AddEffects(EF_BONEMERGE)
        end
        local shape = (item.shape or mergeUnitScale) * (item.scale or 1)
        local transform
        if rot ~= angle_zero or shape ~= mergeUnitScale then
            local pivot = Matrix()
            pivot:SetAngles(owner:GetAngles())
            pivot:SetTranslation(anchor)
            local adjustment = Matrix()
            adjustment:Rotate(rot)
            adjustment:Scale(shape)
            transform = pivot * adjustment * pivot:GetInverseTR()
        elseif delta ~= vector_origin then
            transform = Matrix()
        end
        if transform then transform:SetTranslation(transform:GetTranslation() + delta) end
        model.vgMergeTransform = transform
        model:InvalidateBoneCache()
    else
        local size = (item.scale or 1) * scale
        local pos
        pos, depth = a.fitMaskDepth(owner, item, anchor + delta, ang, size)
        model:SetPos(pos)
        model:SetAngles(ang)
        model:SetModelScale(size, 0)
    end
    return true, depth
end

local function drawPiece(owner, pieces, cat, item, offset)
    local model = pieces[cat]
    if not IsValid(model) or model.vgPath ~= item.model or model.vgMerged ~= item.bonemerge then
        removeModel(model)
        pieces[cat] = nil
        if (unavailable[item.model] or 0) > RealTime() then return end
        if not file.Exists(item.model, "GAME") then
            unavailable[item.model] = RealTime() + 5
            return
        end
        model = ClientsideModel(item.model, RENDERGROUP_BOTH)
        if not IsValid(model) then return end
        model:SetNoDraw(true)
        model.vgPath, model.vgMerged = item.model, item.bonemerge
        if item.bonemerge then model:AddCallback("BuildBonePositions", transformMergedBones) end
        pieces[cat] = model
    end
    local target = item.bone or a.categories[cat].targetBone
    local placed, depth = place(owner, model, item, offset or vector_origin, target)
    if not placed then return end
    a.applyAppearance(model, item, item.bonemerge, depth)
    model:SetupBones()
    local col = item.color or color_white
    local r, g, b = render.GetColorModulation()
    render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
    local drawn, drawError = true
    if item.bonemerge then
        drawingMerged = true
        drawn, drawError = pcall(model.DrawModel, model)
        drawingMerged = false
    else
        model:DrawModel()
    end
    render.SetColorModulation(r, g, b)
    if not drawn then error(drawError, 0) end
    if not item.bonemerge then a.trackHeadTop(owner, model, target) end
end

local function drawSet(owner, slots, selected, offset)
    if not IsValid(owner) then return end
    if not selected and not next(slots) then
        a.clearPreview(owner)
        return
    end
    local pieces = attached[owner] or {}
    attached[owner] = pieces
    for category in pairs(a.categories) do
        local slot = slots[category]
        if selected and selected.category == category then
            drawPiece(owner, pieces, category, selected, offset)
        elseif slot and a.get(slot.id) then
            drawPiece(owner, pieces, category, a.get(slot.id), slot.pos)
        elseif pieces[category] then
            removeModel(pieces[category])
            pieces[category] = nil
        end
    end
end

function a.drawPreview(owner, selected, offset, slots)
    drawSet(owner, slots or a.getSlots(LocalPlayer()), selected, offset)
    local pieces = attached[owner]
    return selected and pieces and pieces[selected.category]
end

hook.Add("PostPlayerDraw", "vg.accessories.render", function(ply)
    if drawingMerged or not a.ready or not IsValid(LocalPlayer()) then return end
    if not ply:GetNW2Bool("vg_acc_wearing") then
        if attached[ply] then a.clearPreview(ply) end
        return
    end
    if EyePos():DistToSqr(ply:GetPos()) > a.settings.draw_distance ^ 2 then return end
    drawSet(ply, a.getSlots(ply))
end)

