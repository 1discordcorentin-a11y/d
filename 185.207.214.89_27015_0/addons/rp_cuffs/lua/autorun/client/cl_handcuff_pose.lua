-- oink.industries
-- lua source: addons/rp_cuffs/lua/autorun/client/cl_handcuff_pose.lua
local cuffModel = 'models/sterling/w_enhanced_handcuffs.mdl'
local cuffSpread = 1.45
local tracked = {}
local boneNames = {
    pelvis = {'ValveBiped.Bip01_Pelvis', 'pelvis', 'Hips', 'mixamorig:Hips'},
    left = {
        {'ValveBiped.Bip01_L_UpperArm', 'LeftArm', 'mixamorig:LeftArm', 'upperarm_l'},
        {'ValveBiped.Bip01_L_Forearm', 'LeftForeArm', 'mixamorig:LeftForeArm', 'lowerarm_l'},
        {'ValveBiped.Bip01_L_Hand', 'LeftHand', 'mixamorig:LeftHand', 'hand_l'},
    },
    right = {
        {'ValveBiped.Bip01_R_UpperArm', 'RightArm', 'mixamorig:RightArm', 'upperarm_r'},
        {'ValveBiped.Bip01_R_Forearm', 'RightForeArm', 'mixamorig:RightForeArm', 'lowerarm_r'},
        {'ValveBiped.Bip01_R_Hand', 'RightHand', 'mixamorig:RightHand', 'hand_r'},
    },
}

local function isCuffed(ply)
    return ply:Alive() and ply:GetNWBool('isHandcuffed')
end

local function findBone(ply, names)
    for _, name in ipairs(names) do
        local bone = ply:LookupBone(name)
        if bone and ply:GetBoneName(bone) ~= '__INVALIDBONE__' then return bone end
    end
end

local function getSkeleton(ply)
    local pelvis = findBone(ply, boneNames.pelvis)
    if not pelvis then return end
    local skeleton = {pelvis = pelvis, arms = {}}
    for i, side in ipairs({'left', 'right'}) do
        local arm = {groups = {{}, {}, {}}, side = i == 1 and -1 or 1}
        for j, names in ipairs(boneNames[side]) do
            arm[j] = findBone(ply, names)
            if not arm[j] then return end
        end
        local prefix = 'ValveBiped.Bip01_' .. (i == 1 and 'L' or 'R')
        arm.index = findBone(ply, {prefix .. '_Finger1'})
        arm.pinky = findBone(ply, {prefix .. '_Finger4'})
        for bone = 0, ply:GetBoneCount() - 1 do
            local parent = bone
            while parent and parent >= 0 do
                local group = parent == arm[3] and 3 or parent == arm[2] and 2 or parent == arm[1] and 1
                if group then
                    if ply:GetBoneName(bone) ~= '__INVALIDBONE__' then
                        table.insert(arm.groups[group], bone)
                    end
                    break
                end
                parent = ply:GetBoneParent(parent)
            end
        end
        skeleton.arms[i] = arm
    end
    return skeleton
end

local function frame(position, direction, normal)
    local matrix = Matrix()
    matrix:SetTranslation(position)
    matrix:SetAngles(direction:AngleEx(normal))
    return matrix
end

local cuffTransform = frame(Vector(2.65145146, -4.39235798, 0.58142187),
    Vector(0.185733283, 0.171588424, -0.967502228),
    Vector(-0.982067758, 0.000006531, -0.188528298)):GetInverse()

local function solveArm(shoulder, target, upperLength, lowerLength, pole)
    local offset = target - shoulder
    local distance = offset:Length()
    if distance < 0.001 then return end
    distance = math.Clamp(distance, math.abs(upperLength - lowerLength) + 0.001, upperLength + lowerLength - 0.001)
    local direction = offset:GetNormalized()
    local bend = (pole - direction * pole:Dot(direction)):GetNormalized()
    local along = (upperLength * upperLength - lowerLength * lowerLength + distance * distance) / (2 * distance)
    local height = math.sqrt(math.max(0, upperLength * upperLength - along * along))
    return shoulder + direction * along + bend * height, shoulder + direction * distance
end

local function buildPose(ply)
    local state = ply.GmodRPCuffPose
    if not state then return end
    state.cuffs = nil
    if state.model ~= ply:GetModel() or not isCuffed(ply) then return end
    local skeleton = state.skeleton
    if not skeleton then return end
    local pelvis = ply:GetBoneMatrix(skeleton.pelvis)
    if not pelvis then return end
    local arms = {}
    for i, arm in ipairs(skeleton.arms) do
        local matrices, positions = {}, {}
        for j = 1, 3 do
            matrices[j] = ply:GetBoneMatrix(arm[j])
            if not matrices[j] then return end
            positions[j] = matrices[j]:GetTranslation()
        end
        local upperLength = positions[1]:Distance(positions[2])
        local lowerLength = positions[2]:Distance(positions[3])
        if upperLength < 0.01 or lowerLength < 0.01 then return end
        local index = arm.index and ply:GetBoneMatrix(arm.index)
        local pinky = arm.pinky and ply:GetBoneMatrix(arm.pinky)
        local width = index and pinky and index:GetTranslation():Distance(pinky:GetTranslation()) or 0
        arms[i] = {matrices = matrices, positions = positions, upper = upperLength, lower = lowerLength, width = width}
    end

    local shoulders = (arms[1].positions[1] + arms[2].positions[1]) * 0.5
    local up = shoulders - pelvis:GetTranslation()
    if up:LengthSqr() < 0.01 then return end
    up:Normalize()
    local right = arms[2].positions[1] - arms[1].positions[1]
    right = right - up * right:Dot(up)
    if right:LengthSqr() < 0.01 then return end
    right:Normalize()
    local forward = up:Cross(right):GetNormalized()
    local scale = math.max(math.min(arms[1].lower, arms[2].lower) / 18, math.max(arms[1].width, arms[2].width) * 0.24)
    local reach = math.min(arms[1].upper + arms[1].lower, arms[2].upper + arms[2].lower)
    local center = shoulders - forward * math.min(arms[1].upper, arms[2].upper) * 0.7
    local drop = math.min(reach * 0.84, shoulders:Distance(pelvis:GetTranslation()) * 1.35)
    for i, arm in ipairs(skeleton.arms) do
        local offset = center + right * arm.side * 4 * scale * cuffSpread - arms[i].positions[1]
        local vertical = offset:Dot(up)
        local lateral = offset - up * vertical
        local available = (arms[i].upper + arms[i].lower) * 0.98
        drop = math.min(drop, vertical + math.sqrt(math.max(0, available * available - lateral:LengthSqr())))
    end
    center = center - up * drop
    local transforms = {}
    local cuffDirection = Vector(0, 0, 0)
    for i, arm in ipairs(skeleton.arms) do
        local source = arms[i]
        local positions = source.positions
        local target = center + right * arm.side * 4 * scale * cuffSpread
        local elbow, wrist = solveArm(positions[1], target, source.upper, source.lower, right * arm.side * 0.5 - up - forward * 0.15)
        if not elbow or wrist:DistToSqr(target) > scale * scale * 0.25 then return end
        cuffDirection = cuffDirection + (wrist - elbow):GetNormalized()
        local oldNormal = (positions[2] - positions[1]):Cross(positions[3] - positions[2])
        if oldNormal:LengthSqr() < 0.001 then oldNormal = source.matrices[1]:GetAngles():Up() end
        oldNormal:Normalize()
        local normal = (elbow - positions[1]):Cross(wrist - elbow):GetNormalized()
        local upper = frame(positions[1], elbow - positions[1], normal)
            * frame(positions[1], positions[2] - positions[1], oldNormal):GetInverse()
        local lower = frame(elbow, wrist - elbow, normal)
            * frame(positions[2], positions[3] - positions[2], oldNormal):GetInverse()
        for group, transform in ipairs({upper, lower, lower}) do
            for _, bone in ipairs(arm.groups[group]) do
                local matrix = ply:GetBoneMatrix(bone)
                if matrix then transforms[bone] = transform * matrix end
            end
        end
    end
    for bone, matrix in pairs(transforms) do ply:SetBoneMatrix(bone, matrix) end
    state.cuffs = frame(center, right, right:Cross(-cuffDirection):GetNormalized())
    state.scale = scale
end

local function clearPose(ply)
    local state = ply.GmodRPCuffPose
    if not state then return end
    ply:RemoveCallback('BuildBonePositions', state.callback)
    if IsValid(state.entity) then state.entity:Remove() end
    ply.GmodRPCuffPose = nil
    ply:InvalidateBoneCache()
    tracked[ply] = nil
end

for _, ply in ipairs(player.GetAll()) do clearPose(ply) end

hook.Add('Think', 'GmodRP_HandcuffPose', function()
    for ply in pairs(tracked) do
        if not IsValid(ply) then
            local state = tracked[ply]
            if IsValid(state.entity) then state.entity:Remove() end
            tracked[ply] = nil
        elseif not isCuffed(ply) or ply:IsDormant() or tracked[ply].model ~= ply:GetModel() then
            clearPose(ply)
        end
    end
    for _, ply in ipairs(player.GetAll()) do
        if isCuffed(ply) and not ply:IsDormant() and not ply.GmodRPCuffPose then
            local state = {model = ply:GetModel(), skeleton = getSkeleton(ply)}
            ply.GmodRPCuffPose = state
            state.callback = ply:AddCallback('BuildBonePositions', buildPose)
            tracked[ply] = state
            ply:InvalidateBoneCache()
        end
    end
end)

hook.Add('PostPlayerDraw', 'GmodRP_HandcuffModel', function(ply)
    local state = ply.GmodRPCuffPose
    if not state or not state.cuffs or state.model ~= ply:GetModel() or not isCuffed(ply) then return end
    if not IsValid(state.entity) then
        if not util.IsValidModel(cuffModel) then return end
        state.entity = ClientsideModel(cuffModel, RENDERGROUP_OPAQUE)
        if not IsValid(state.entity) then return end
        state.entity:SetNoDraw(true)
    end
    state.entity:SetPos(state.cuffs:GetTranslation())
    state.entity:SetAngles(state.cuffs:GetAngles())
    local scale = Matrix()
    scale:SetScale(Vector(state.scale * cuffSpread, state.scale, state.scale))
    state.entity:EnableMatrix('RenderMultiply', scale * cuffTransform)
    state.entity:SetupBones()
    state.entity:DrawModel()
end)

hook.Add('ShutDown', 'GmodRP_HandcuffPose', function()
    for ply in pairs(tracked) do
        if IsValid(ply) then clearPose(ply) end
    end
end)

