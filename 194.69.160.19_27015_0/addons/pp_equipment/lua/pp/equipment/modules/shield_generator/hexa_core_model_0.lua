-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/hexa_core_model.lua
if SERVER then
    AddCSLuaFile()
    return
end

CORAL_HEXA_CORE = CORAL_HEXA_CORE or {}
local CORE = CORAL_HEXA_CORE

CORE.BODY_RADIUS = 7.72
CORE.BODY_HEIGHT = 3.30

CORE.MESH_ASSET = "data_static/coral_shield/hexa_core_mesh.txt"
CORE.MESH_CANDIDATES = {
    { "data_static/coral_shield/hexa_core_mesh.txt", "GAME" },
    { "coral_shield/hexa_core_mesh.txt",             "DATA" },
    { "coral_shield/hexa_core_mesh.txt",             "GAME" },
    { "materials/coral_shield/hexa_core_mesh.txt",   "GAME" },
}

local MATERIALS = {
    [0] = Material("models/coral_shield/hexa_core/hexa_shell"),
    [1] = Material("models/coral_shield/hexa_core/hexa_panel"),
    [2] = Material("models/coral_shield/hexa_core/hexa_steel"),
    [3] = Material("models/coral_shield/hexa_core/hexa_rubber"),
    [4] = Material("models/coral_shield/hexa_core/hexa_copper"),
    [5] = Material("models/coral_shield/hexa_core/hexa_scifi"),
    [6] = Material("models/coral_shield/hexa_core/hexa_glass"),

    [9] = Material("models/coral_shield/hexa_core/hexa_base_solid_v6"),
}
local MAT_BLUE = Material("models/coral_shield/hexa_core/hexa_light_blue")
local MAT_ORANGE = Material("models/coral_shield/hexa_core/hexa_light_orange")
local MAT_LENS_BLUE = Material("models/coral_shield/hexa_core/hexa_lens_blue")
local MAT_LENS_ORANGE = Material("models/coral_shield/hexa_core/hexa_lens_orange")
local MAT_DOME_BLUE = Material("models/coral_shield/hexa_core/hexa_energy_dome_blue")
local MAT_DOME_ACTIVE = Material("models/coral_shield/hexa_core/hexa_energy_dome_active")
local MAT_GLOW = Material("sprites/light_glow02_add")
local VEC_ONE = Vector(1, 1, 1)

local DOME_RADIUS = 1.38
local DOME_HEIGHT = 0.68
local DOME_BASE_Z = 2.84
local DOME_SEGMENTS = 32
local DOME_RINGS = 8

local VIEW_SCALE_MIN = 0.60
local VIEW_SCALE_MAX = 0.66

local VIEW_RIM_CLEARANCE = 0.18

local VIEW_CONTACT_HEIGHT = 0.52

local VIEW_HAND_INSET_RIGHT = 1.42
local VIEW_HAND_INSET_LEFT = 1.30

local VIEW_CONTACT_EXTRA_RIGHT = 0.70
local VIEW_CONTACT_EXTRA_LEFT = 0.58
local VIEW_FINGER_RADIUS = 0.56
local VIEW_CONTACT_SAFETY = 0.02

local function smoothstep(value)
    value = math.Clamp(value or 0, 0, 1)
    return value * value * (3 - 2 * value)
end

local function destroyGroups(groups)
    if not groups then return end
    for _, group in ipairs(groups) do
        if group.mesh and group.mesh.Destroy then group.mesh:Destroy() end
    end
end

destroyGroups(CORE.StaticGroups)
destroyGroups(CORE.PetalGroups)
destroyGroups(CORE.ButtonGroups)
if CORE.EnergyDomeMesh and CORE.EnergyDomeMesh.Destroy then
    CORE.EnergyDomeMesh:Destroy()
end

CORE.StaticGroups = {}
CORE.PetalGroups = {}
CORE.ButtonGroups = {}
CORE.EnergyDomeMesh = nil
CORE.LoadError = nil

local function makeMesh(vertices)
    if #vertices < 3 then return nil end
    local result = Mesh()
    result:BuildFromTriangles(vertices)
    return result
end

local function buildEnergyDome()
    local vertices = {}

    local function point(theta, phi)
        local sinTheta = math.sin(theta)
        local cosTheta = math.cos(theta)
        local cosPhi = math.cos(phi)
        local sinPhi = math.sin(phi)
        local normal = Vector(
            cosPhi * sinTheta / DOME_RADIUS,
            sinPhi * sinTheta / DOME_RADIUS,
            cosTheta / DOME_HEIGHT
        )
        normal:Normalize()
        return {
            pos = Vector(
                cosPhi * sinTheta * DOME_RADIUS,
                sinPhi * sinTheta * DOME_RADIUS,
                DOME_BASE_Z + cosTheta * DOME_HEIGHT
            ),
            normal = normal,
            u = 0.5 + cosPhi * sinTheta * 0.5,
            v = 0.5 + sinPhi * sinTheta * 0.5,
        }
    end

    local function add(vertex)
        vertices[#vertices + 1] = vertex
    end

    local firstTheta = math.pi * 0.5 / DOME_RINGS
    local top = {
        pos = Vector(0, 0, DOME_BASE_Z + DOME_HEIGHT),
        normal = Vector(0, 0, 1),
        u = 0.5,
        v = 0.5,
    }

    for segment = 0, DOME_SEGMENTS - 1 do
        local phi0 = segment * math.pi * 2 / DOME_SEGMENTS
        local phi1 = (segment + 1) * math.pi * 2 / DOME_SEGMENTS
        add(top)
        add(point(firstTheta, phi0))
        add(point(firstTheta, phi1))
    end

    for ring = 1, DOME_RINGS - 1 do
        local theta0 = ring * math.pi * 0.5 / DOME_RINGS
        local theta1 = (ring + 1) * math.pi * 0.5 / DOME_RINGS
        for segment = 0, DOME_SEGMENTS - 1 do
            local phi0 = segment * math.pi * 2 / DOME_SEGMENTS
            local phi1 = (segment + 1) * math.pi * 2 / DOME_SEGMENTS
            local upper0 = point(theta0, phi0)
            local upper1 = point(theta0, phi1)
            local lower0 = point(theta1, phi0)
            local lower1 = point(theta1, phi1)
            add(upper0)
            add(lower0)
            add(lower1)
            add(upper0)
            add(lower1)
            add(upper1)
        end
    end

    return makeMesh(vertices)
end

CORE.EnergyDomeMesh = buildEnergyDome()

local function buildFallback()
    local vertices = {}
    local segments = 12
    local radius = CORE.BODY_RADIUS
    local z0, z1 = 0, 1.55

    local function add(pos, normal, u, v)
        vertices[#vertices + 1] = { pos = pos, normal = normal, u = u, v = v }
    end

    for index = 0, segments - 1 do
        local a0 = index * math.pi * 2 / segments
        local a1 = (index + 1) * math.pi * 2 / segments
        local p0 = Vector(math.cos(a0) * radius, math.sin(a0) * radius, z0)
        local p1 = Vector(math.cos(a1) * radius, math.sin(a1) * radius, z0)
        local q0 = Vector(p0.x, p0.y, z1)
        local q1 = Vector(p1.x, p1.y, z1)
        local normal = Vector(math.cos((a0 + a1) * 0.5), math.sin((a0 + a1) * 0.5), 0)

        add(Vector(0, 0, z1), Vector(0, 0, 1), 0.5, 0.5)
        add(q0, Vector(0, 0, 1), q0.x * 0.06 + 0.5, q0.y * 0.06 + 0.5)
        add(q1, Vector(0, 0, 1), q1.x * 0.06 + 0.5, q1.y * 0.06 + 0.5)
        add(p0, normal, index / segments, 0)
        add(p1, normal, (index + 1) / segments, 0)
        add(q1, normal, (index + 1) / segments, 1)
        add(p0, normal, index / segments, 0)
        add(q1, normal, (index + 1) / segments, 1)
        add(q0, normal, index / segments, 1)
    end
    return makeMesh(vertices)
end

local function loadMesh()

    local data, usedPath
    local tried = {}
    for _, entry in ipairs(CORE.MESH_CANDIDATES) do
        local path, searchPath = entry[1], entry[2]
        tried[#tried + 1] = searchPath .. ":" .. path
        local raw = file.Read(path, searchPath)
        if raw and #raw >= 16 then
            data, usedPath = raw, searchPath .. ":" .. path
            break
        end
    end
    CORE.MESH_PATH_USED = usedPath
    if not data then
        CORE.LoadError = "fichier absent ou trop court (essayes : "
            .. table.concat(tried, ", ") .. ")"
        return false
    end
    if string.sub(data, 1, 4) ~= "HXC1" then
        CORE.LoadError = "signature HXC1 invalide"
        return false
    end

    local cursor = 5
    local function readU8()
        local value = string.byte(data, cursor)
        cursor = cursor + 1
        return value
    end
    local function readI8()
        local value = readU8()
        if value >= 128 then value = value - 256 end
        return value
    end
    local function readU16()
        local low, high = string.byte(data, cursor, cursor + 1)
        cursor = cursor + 2
        return low + high * 256
    end
    local function readI16()
        local value = readU16()
        if value >= 32768 then value = value - 65536 end
        return value
    end
    local function readU32()
        local a, b, c, d = string.byte(data, cursor, cursor + 3)
        cursor = cursor + 4
        return a + b * 256 + c * 65536 + d * 16777216
    end

    local groupCount = readU16()
    CORE.PETAL_COUNT = readU8()
    readU8()
    local positionQ = readU16()
    local uvQ = readU16()
    CORE.PETAL_PIVOT_RADIUS = readI16() / positionQ
    CORE.PETAL_PIVOT_Z = readI16() / positionQ

    if groupCount < 1 or groupCount > 64
       or CORE.PETAL_COUNT ~= 6
       or positionQ < 1 or uvQ < 1 then
        CORE.LoadError = "entete hors limites"
        return false
    end

    for _ = 1, groupCount do
        if cursor + 7 > #data then
            CORE.LoadError = "groupe tronque"
            return false
        end
        local kind = readU8()
        local material = readU8()
        readU16()
        local vertexCount = readU32()

        if vertexCount < 3 or vertexCount % 3 ~= 0 or vertexCount > 30000 then
            CORE.LoadError = "nombre de sommets invalide"
            return false
        end
        if cursor + vertexCount * 13 - 1 > #data then
            CORE.LoadError = "donnees de sommets tronquees"
            return false
        end

        local vertices = {}
        for index = 1, vertexCount do
            vertices[index] = {
                pos = Vector(readI16() / positionQ, readI16() / positionQ, readI16() / positionQ),
                normal = Vector(readI8() / 127, readI8() / 127, readI8() / 127),
                u = readI16() / uvQ,
                v = readI16() / uvQ,
            }
        end

        local group = { mesh = makeMesh(vertices), material = material }
        if kind == 0 then
            CORE.StaticGroups[#CORE.StaticGroups + 1] = group
        elseif kind == 1 then
            CORE.PetalGroups[#CORE.PetalGroups + 1] = group
        elseif kind == 2 then
            CORE.ButtonGroups[#CORE.ButtonGroups + 1] = group
        else
            if group.mesh and group.mesh.Destroy then group.mesh:Destroy() end
            CORE.LoadError = "type de groupe inconnu"
            return false
        end
    end

    if cursor - 1 ~= #data then
        CORE.LoadError = "taille finale incoherente"
        return false
    end
    return true
end

if not loadMesh() then
    ErrorNoHalt("[Coral Shield] Hexa-Core non charge : " .. tostring(CORE.LoadError) .. "\n")
    CORE.StaticGroups = { { mesh = buildFallback(), material = 0 } }
    CORE.PetalGroups = {}
    CORE.ButtonGroups = {}
    CORE.PETAL_COUNT = 6
    CORE.PETAL_PIVOT_RADIUS = 4.92
    CORE.PETAL_PIVOT_Z = 2.20
end

local function materialFor(index, active)
    if index == 7 then return active and MAT_ORANGE or MAT_BLUE end
    if index == 8 then return active and MAT_LENS_ORANGE or MAT_LENS_BLUE end
    return MATERIALS[index] or MATERIALS[0]
end

local function drawGroups(groups, active)
    for _, group in ipairs(groups) do
        if group.mesh then
            render.SetMaterial(materialFor(group.material, active))
            group.mesh:Draw()
        end
    end
end

local function drawButtonHousing(active)
    for _, group in ipairs(CORE.ButtonGroups) do

        if group.material ~= 8 and group.mesh then
            render.SetMaterial(materialFor(group.material, active))
            group.mesh:Draw()
        end
    end
end

local function drawEnergyDome(active)
    if not CORE.EnergyDomeMesh then
        drawGroups(CORE.ButtonGroups, active)
        return
    end
    render.SetMaterial(active and MAT_DOME_ACTIVE or MAT_DOME_BLUE)
    CORE.EnergyDomeMesh:Draw()
end

function CORE.Draw(root, active, openAmount)
    if not root then return end
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)

    cam.PushModelMatrix(root)
        drawGroups(CORE.StaticGroups, active)
        drawButtonHousing(active)
        drawEnergyDome(active)
    cam.PopModelMatrix()

    local petalAngle = -smoothstep(openAmount) * 68
    for index = 0, (CORE.PETAL_COUNT or 6) - 1 do
        local degrees = index * 360 / (CORE.PETAL_COUNT or 6)
        local yaw = math.rad(degrees)
        local localMatrix = Matrix()
        localMatrix:Translate(Vector(
            math.cos(yaw) * CORE.PETAL_PIVOT_RADIUS,
            math.sin(yaw) * CORE.PETAL_PIVOT_RADIUS,
            CORE.PETAL_PIVOT_Z
        ))
        localMatrix:Rotate(Angle(0, degrees, 0))
        localMatrix:Rotate(Angle(petalAngle, 0, 0))

        cam.PushModelMatrix(root)
        cam.PushModelMatrix(localMatrix, true)
            drawGroups(CORE.PetalGroups, active)
        cam.PopModelMatrix()
        cam.PopModelMatrix()
    end

    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
end

function CORE.EntityMatrix(ent)
    local root = Matrix()
    root:Translate(ent:GetPos())
    root:Rotate(ent:GetAngles())
    return root
end

function CORE.DrawEntity(ent)
    if not IsValid(ent) then return end
    local state = ent:GetShieldState()
    local active = state ~= ent.STATE_JAMMED and (state ~= ent.STATE_GRENADE
        or ent:GetNW2Bool("CoralGeneratorArmed", false))
    local openAmount = 0
    if state == ent.STATE_ACTIVE or state == ent.STATE_DYING then
        openAmount = math.Clamp((CurTime() - ent:GetDeployTime()) / 0.78, 0, 1)
    end
    CORE.Draw(CORE.EntityMatrix(ent), active, openAmount)
end

function CORE.DrawWorldWeapon(weapon)
    if not IsValid(weapon) then return end
    local owner = weapon:GetOwner()
	if IsValid(owner) and owner:GetNWBool("PP_CoreStaffNoClipActive", false) then return end
    local source = nil

    if IsValid(owner) then
        owner:SetupBones()
        local hand = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        source = hand and owner:GetBoneMatrix(hand) or nil
    end

    local root = Matrix()
    if source then
        root:Translate(source:GetTranslation())
        root:Rotate(source:GetAngles())

        root:Translate(Vector(7.40, -0.90, -0.80))
        root:Rotate(Angle(8, 88, 4))
    else
        root:Translate(weapon:GetPos())
        root:Rotate(weapon:GetAngles())
    end
    root:Scale(VEC_ONE * 0.62)
    CORE.Draw(root, weapon:GetNW2Bool("CoralGeneratorArmed", false), 0)
end

local function contactPoint(vm, names, fallback)
    local total = Vector(0, 0, 0)
    local count = 0
    for _, name in ipairs(names) do
        local id = vm:LookupBone(name)
        local matrix = id and vm:GetBoneMatrix(id) or nil
        if matrix then
            total = total + matrix:GetTranslation()
            count = count + 1
        end
    end
    if count == 0 then return fallback end
    return total / count
end

local function measureViewGrip(vm)
    if not IsValid(vm) then return end
    vm:SetupBones()
    local rightBone = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local leftBone = vm:LookupBone("ValveBiped.Bip01_L_Hand")
    if not rightBone or not leftBone then return end

    local rightHand = vm:GetBoneMatrix(rightBone)
    local leftHand = vm:GetBoneMatrix(leftBone)
    if not rightHand or not leftHand then return end

    local rightPos = rightHand:GetTranslation()
    local leftPos = leftHand:GetTranslation()

    local rightContact = contactPoint(vm, {
        "ValveBiped.Bip01_R_Finger02",
        "ValveBiped.Bip01_R_Finger12",
    }, rightPos)
    local leftContact = contactPoint(vm, {
        "ValveBiped.Bip01_L_Finger02",
        "ValveBiped.Bip01_L_Finger12",
    }, leftPos)

    local gripAxis = leftContact - rightContact
    local gripSpan = gripAxis:Length()
    if gripSpan < 0.001 then return end
    gripAxis:Normalize()

    local viewScale = math.Clamp(
        (gripSpan - VIEW_RIM_CLEARANCE * 2) / (CORE.BODY_RADIUS * 2),
        VIEW_SCALE_MIN,
        VIEW_SCALE_MAX
    )

    return {
        rightBone = rightBone,
        leftBone = leftBone,
        rightHand = rightHand,
        leftHand = leftHand,
        rightPos = rightPos,
        leftPos = leftPos,
        rightContact = rightContact,
        leftContact = leftContact,
        gripAxis = gripAxis,
        gripSpan = gripSpan,
        viewScale = viewScale,
    }
end

function CORE.GetViewHandInset(vm)
    local grip = measureViewGrip(vm)
    if not grip then return end

    local currentClearance = grip.gripSpan * 0.5
        - CORE.BODY_RADIUS * grip.viewScale
    local safeInset = math.max(
        0, currentClearance + VIEW_FINGER_RADIUS - VIEW_CONTACT_SAFETY
    )
    local rightInset = math.min(
        VIEW_HAND_INSET_RIGHT, safeInset + VIEW_CONTACT_EXTRA_RIGHT
    )
    local leftInset = math.min(
        VIEW_HAND_INSET_LEFT, safeInset + VIEW_CONTACT_EXTRA_LEFT
    )

    return grip.gripAxis, rightInset, leftInset
end

function CORE.DrawViewModel(vm, active, weapon, actionElapsed)
	if LocalPlayer():GetNWBool("PP_CoreStaffNoClipActive", false) then return end
    local grip = measureViewGrip(vm)
    if not grip then return end

    local rightHand = grip.rightHand
    local rightPos = grip.rightPos
    local rightContact = grip.rightContact
    local leftContact = grip.leftContact
    local gripAxis = grip.gripAxis
    local viewScale = grip.viewScale

    local centre = (rightContact + leftContact) * 0.5
    local topNormal = EyePos() - centre
    topNormal = topNormal - gripAxis * topNormal:Dot(gripAxis)
    if topNormal:LengthSqr() < 0.001 then
        topNormal = -EyeAngles():Forward()
        topNormal = topNormal - gripAxis * topNormal:Dot(gripAxis)
    end
    if topNormal:LengthSqr() < 0.001 then return end
    topNormal:Normalize()

    local root = Matrix()
    root:Translate(centre - topNormal * (
        CORE.BODY_HEIGHT * viewScale * VIEW_CONTACT_HEIGHT
    ))
    root:Rotate(gripAxis:AngleEx(topNormal))
    root:Scale(VEC_ONE * viewScale)

    if IsValid(weapon) and actionElapsed and actionElapsed >= 0 then
        if not weapon.CoralViewGripLocalPos or not weapon.CoralViewGripLocalAng then
            weapon.CoralViewGripLocalPos, weapon.CoralViewGripLocalAng = WorldToLocal(
                root:GetTranslation(),
                root:GetAngles(),
                rightPos,
                rightHand:GetAngles()
            )
            weapon.CoralViewGripScale = viewScale
        end

        local throwPos, throwAng = LocalToWorld(
            weapon.CoralViewGripLocalPos,
            weapon.CoralViewGripLocalAng,
            rightPos,
            rightHand:GetAngles()
        )
        root = Matrix()
        root:Translate(throwPos)
        root:Rotate(throwAng)
        root:Scale(VEC_ONE * (weapon.CoralViewGripScale or viewScale))
    elseif IsValid(weapon) then
        weapon.CoralViewGripLocalPos = nil
        weapon.CoralViewGripLocalAng = nil
        weapon.CoralViewGripScale = nil
    end

    CORE.Draw(root, active, 0)
end

function CORE.DrawActivationGlow(ent, progress)
    if not IsValid(ent) then return end
    progress = smoothstep(progress)
    if progress <= 0 then return end
    local origin = ent:GetPos() + ent:GetUp() * 3.1
    local pulse = 0.88 + math.sin(CurTime() * 20) * 0.12
    render.SetMaterial(MAT_GLOW)
    render.DrawSprite(origin, 13 * progress * pulse, 13 * progress * pulse,
        Color(255, 104, 28, 190 * progress))
end

