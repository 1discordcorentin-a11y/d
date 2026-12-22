-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/emitter_mk3_model.lua
if SERVER then
    AddCSLuaFile()
    return
end

CORAL_EMITTER_MK3 = CORAL_EMITTER_MK3 or {}
local MK3 = CORAL_EMITTER_MK3

MK3.MESH_ASSET = "data_static/coral_shield/emitter_mk3_mesh.txt"
MK3.MESH_CANDIDATES = {
    { "data_static/coral_shield/emitter_mk3_mesh.txt", "GAME" },
    { "coral_shield/emitter_mk3_mesh.txt",             "DATA" },
    { "coral_shield/emitter_mk3_mesh.txt",             "GAME" },
}

MK3.LOD0_DISTANCE = 118.11
MK3.LOD1_DISTANCE = 393.70
MK3.ROTOR_Z = 13.54
MK3.LENS_Z = 17.64
MK3.APEX_Z = 21.10

local MATERIALS = {
    [0]  = Material("models/shield/mk3/armor_dark"),
    [1]  = Material("models/shield/mk3/armor_steel"),
    [2]  = Material("models/shield/mk3/trim_steel"),
    [3]  = Material("models/shield/mk3/alloy_amber"),
    [4]  = Material("models/shield/mk3/seal_black"),
    [5]  = Material("models/shield/mk3/composite_panel"),
    [6]  = Material("models/shield/mk3/data_plate_emitter"),
    [7]  = Material("models/shield/mk3/data_plate_reactor"),
    [12] = Material("models/shield/mk3/dome_glass"),
    [13] = Material("models/shield/mk3/port_glass"),
}

local EMISSIVE = {
    [8] = {
        idle = Material("models/shield/mk3/emissive_lens_idle"),
        active = Material("models/shield/mk3/emissive_lens_active"),
    },
    [9] = {
        idle = Material("models/shield/mk3/emissive_core_idle"),
        active = Material("models/shield/mk3/emissive_core_active"),
    },
    [10] = {
        idle = Material("models/shield/mk3/emissive_vent_idle"),
        active = Material("models/shield/mk3/emissive_vent_active"),
    },
    [11] = {
        idle = Material("models/shield/mk3/emissive_reactor_idle"),
        active = Material("models/shield/mk3/emissive_reactor_active"),
    },
}

local EXPECTED_MATERIALS = {
    "armor_dark",
    "armor_steel",
    "trim_steel",
    "alloy_amber",
    "seal_black",
    "composite_panel",
    "data_plate_emitter",
    "data_plate_reactor",
    "emissive_lens",
    "emissive_core",
    "emissive_vent",
    "emissive_reactor",
    "dome_glass",
    "port_glass",
}

local MAT_GLOW = Material("sprites/light_glow02_add")
local LOD0_DISTANCE_SQR = MK3.LOD0_DISTANCE * MK3.LOD0_DISTANCE
local LOD1_DISTANCE_SQR = MK3.LOD1_DISTANCE * MK3.LOD1_DISTANCE

local function destroyLods(lods)
    if not lods then return end
    for _, groups in pairs(lods) do
        for _, group in ipairs(groups) do
            if group.mesh and group.mesh.Destroy then group.mesh:Destroy() end
        end
    end
end

destroyLods(MK3.Lods)
MK3.Lods = {}
MK3.TriangleCounts = {}
MK3.LoadError = nil
MK3.Loaded = false

local function makeMesh(vertices)
    if #vertices < 3 then return nil end
    local result = Mesh()
    result:BuildFromTriangles(vertices)
    return result
end

local function loadAsset()
    local data, usedPath
    local tried = {}
    for _, entry in ipairs(MK3.MESH_CANDIDATES) do
        local path, searchPath = entry[1], entry[2]
        tried[#tried + 1] = searchPath .. ":" .. path
        local raw = file.Read(path, searchPath)
        if raw and #raw >= 32 then
            data, usedPath = raw, searchPath .. ":" .. path
            break
        end
    end

    MK3.MESH_PATH_USED = usedPath
    if not data then
        MK3.LoadError = "fichier absent (essayés : " .. table.concat(tried, ", ") .. ")"
        return false
    end
    if string.sub(data, 1, 4) ~= "MK31" then
        MK3.LoadError = "signature MK31 invalide"
        return false
    end

    local cursor = 5
    local function need(bytes)
        if cursor + bytes - 1 > #data then
            error("flux tronqué à l'octet " .. cursor)
        end
    end
    local function readU8()
        need(1)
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
        need(2)
        local lo, hi = string.byte(data, cursor, cursor + 1)
        cursor = cursor + 2
        return lo + hi * 256
    end
    local function readI16()
        local value = readU16()
        if value >= 32768 then value = value - 65536 end
        return value
    end
    local function readU32()
        need(4)
        local a, b, c, d = string.byte(data, cursor, cursor + 3)
        cursor = cursor + 4
        return a + b * 256 + c * 65536 + d * 16777216
    end
    local function skip(bytes)
        need(bytes)
        cursor = cursor + bytes
    end

    local ok, message = pcall(function()
        local version = readU16()
        local lodCount = readU8()
        local materialCount = readU8()
        local positionQ = readU16()
        local uvQ = readU16()

        if version ~= 1 or lodCount ~= 3 or materialCount ~= #EXPECTED_MATERIALS
           or positionQ < 1 or uvQ < 1 then
            error("entête MK31 hors limites")
        end

        for index = 1, materialCount do
            local length = readU8()
            need(length)
            local name = string.sub(data, cursor, cursor + length - 1)
            cursor = cursor + length
            if name ~= EXPECTED_MATERIALS[index] then
                error("matériau inattendu #" .. index .. " : " .. name)
            end
        end

        for _ = 1, lodCount do
            local lodIndex = readU8()
            local groupCount = readU8()
            readU16()
            local triangleCount = readU32()
            skip(4)

            if lodIndex > 2 or groupCount < 1 or groupCount > 64 then
                error("LOD ou nombre de groupes invalide")
            end

            local groups = {}
            for _group = 1, groupCount do
                local kind = readU8()
                local material = readU8()
                readU16()
                local vertexCount = readU32()

                if kind > 2 or material >= materialCount
                   or vertexCount < 3 or vertexCount % 3 ~= 0
                   or vertexCount > 30000 then
                    error("groupe MK31 hors limites")
                end

                need(vertexCount * 13)
                local vertices = {}
                for index = 1, vertexCount do
                    vertices[index] = {
                        pos = Vector(
                            readI16() / positionQ,
                            readI16() / positionQ,
                            readI16() / positionQ
                        ),
                        normal = Vector(
                            readI8() / 127,
                            readI8() / 127,
                            readI8() / 127
                        ),
                        u = readI16() / uvQ,
                        v = readI16() / uvQ,
                    }
                end

                groups[#groups + 1] = {
                    mesh = makeMesh(vertices),
                    kind = kind,
                    material = material,
                }
            end

            MK3.Lods[lodIndex] = groups
            MK3.TriangleCounts[lodIndex] = triangleCount
        end

        if cursor - 1 ~= #data then
            error("taille finale incohérente")
        end
    end)

    if not ok then
        destroyLods(MK3.Lods)
        MK3.Lods = {}
        MK3.LoadError = tostring(message)
        return false
    end

    return MK3.Lods[0] and MK3.Lods[1] and MK3.Lods[2]
end

MK3.Loaded = loadAsset()
if not MK3.Loaded then
    ErrorNoHalt("[Coral Shield] MK-III non chargé : " .. tostring(MK3.LoadError) .. "\n")
end

local function materialFor(index, active)
    local pair = EMISSIVE[index]
    if pair then return active and pair.active or pair.idle end
    return MATERIALS[index] or MATERIALS[0]
end

local function chooseLod(ent)
    local distanceSqr = EyePos():DistToSqr(ent:GetPos())
    if distanceSqr <= LOD0_DISTANCE_SQR then return 0 end
    if distanceSqr <= LOD1_DISTANCE_SQR then return 1 end
    return 2
end

local function entityMatrix(ent)
    local root = Matrix()
    root:Translate(ent:GetPos())
    root:Rotate(ent:GetAngles())
    return root
end

local function rotorMatrix(active)
    local rotor = Matrix()
    rotor:Translate(Vector(0, 0, MK3.ROTOR_Z))
    rotor:Rotate(Angle(0, (CurTime() * (active and 210 or 34)) % 360, 0))
    rotor:Translate(Vector(0, 0, -MK3.ROTOR_Z))
    return rotor
end

local function drawGroups(ent, translucent)
    if not MK3.Loaded then return false end

    local active = ent:GetDeployed() or (ent.GetSpinningUp and ent:GetSpinningUp())
    local groups = MK3.Lods[chooseLod(ent)] or MK3.Lods[2]
    local root = entityMatrix(ent)
    local rotor = rotorMatrix(active)

    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)

    cam.PushModelMatrix(root)
        for _, group in ipairs(groups) do

            local glass = group.material == 12 or group.material == 13
            if glass == translucent and group.mesh then
                render.SetMaterial(materialFor(group.material, active))

                if group.kind == 1 then
                    cam.PushModelMatrix(rotor, true)
                        group.mesh:Draw()
                    cam.PopModelMatrix()
                else
                    group.mesh:Draw()
                end
            end
        end
    cam.PopModelMatrix()

    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    return true
end

local function drawGlow(ent)
    local active = ent:GetDeployed() or (ent.GetSpinningUp and ent:GetSpinningUp())

    local load      = ent.GetLoad and ent:GetLoad() or 0
    local integrity = ent.GetIntegrity and ent:GetIntegrity() or 1
    local spinning  = ent.GetSpinningUp and ent:GetSpinningUp() or false

    local speed, amp = 2.2, 0.06
    if spinning then
        speed, amp = 3 + CurTime() % 3 * 4, 0.16
    elseif active then
        speed = 6 + load * 16
        amp   = 0.05 + load * 0.22
        if integrity < 1 then amp = amp + (1 - integrity) * 0.10 end
    end

    local pulse = 0.94 + math.sin(CurTime() * speed) * amp

    if load > 0.6 then
        pulse = pulse + math.sin(CurTime() * 37) * 0.09 * load
    end
    local lens = ent:LocalToWorld(Vector(0, 0, MK3.LENS_Z))
    local apex = ent:LocalToWorld(Vector(0, 0, MK3.APEX_Z))

    render.SetMaterial(MAT_GLOW)
    if active then
        render.DrawSprite(lens, 18 * pulse, 18 * pulse, Color(255, 146, 48, 185))
        render.DrawSprite(apex, 11 * pulse, 11 * pulse, Color(255, 206, 135, 220))
    else
        render.DrawSprite(lens, 7 * pulse, 7 * pulse, Color(255, 138, 45, 72))
        render.DrawSprite(apex, 3.5 * pulse, 3.5 * pulse, Color(255, 184, 105, 82))
    end
end

function MK3.DrawOpaque(ent)
    if not IsValid(ent) then return false end
    return drawGroups(ent, false)
end

function MK3.DrawTranslucent(ent)
    if not IsValid(ent) or not MK3.Loaded then return false end
    drawGroups(ent, true)
    drawGlow(ent)
    return true
end

