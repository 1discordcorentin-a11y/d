-- oink.industries
-- lua source: addons/e2_particle_core_833933309/lua/autorun/client/cl_e2particles.lua
-- local Bounce = {}
-- local Gravity = {}
-- local Collision = {}
-- ^^^ i need to get rid of those and merge them with data, forgive me
local Data = {}
local badparticles = {"effects/ar2_altfire1"} --bad bad particles crashy crashy yes

local function initDefaults(eid)
    if not eid then
        return
    end
    if not Data[eid] then
        Data[eid] = {}
        Data[eid].Path = ""
        Data[eid].Position = Vector(0, 0, 0)
        Data[eid].Pitch = 0
        Data[eid].Color = Vector(255, 255, 255)
        Data[eid].StartAlpha = 255
        Data[eid].EndAlpha = 255
        Data[eid].Velocity = Vector(0, 0, 0)
        Data[eid].Duration = 1
        Data[eid].StartSize = 16
        Data[eid].EndSize = 16
        Data[eid].StartLength = 16
        Data[eid].EndLength = 16

        Data[eid].Collision = 1
        Data[eid].Gravity = Vector(0, 0, -9.8)
        Data[eid].Bounce = 0.3
    end
end

local function set_bounce()
    local eid = net.ReadUInt(16)
    Data[eid].Bounce = net.ReadFloat()
end
net.Receive("e2p_setbounce", set_bounce)

local function set_collision()
    local eid = net.ReadUInt(16)
    Data[eid].Collision = net.ReadBit()
end
net.Receive("e2p_setcollision", set_collision)

local function set_gravity()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].Gravity = net.ReadVector()
end
net.Receive("e2p_setgravity", set_gravity)

local function isSafeMaterial(path)
    -- print(path)
    for k, v in ipairs(badparticles) do
        if (v == path) then
            print("[E2 Particle Core] Particle stopped from spawning on client to prevent crash")
            return false
        end
    end
    return true
end
local function set_material()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    local path = net.ReadString()
    if isSafeMaterial(path) then
        Data[eid].Path = path
    else
        Data[eid].Path = ""
    end
end
net.Receive("e2p_setmaterial", set_material)

local function set_materialList()
    local eid = net.ReadUInt(16)
    initDefaults(eid)

    Data[eid].Path = {}
    length = net.ReadUInt(16)
    for i = 1, length do
        local path = net.ReadString()
        if isSafeMaterial(path) then
            Data[eid].Path[i] = path
        else
            Data[eid].Path[i] = ""
        end
    end
end
net.Receive("e2p_setmaterialList", set_materialList)

local function set_duration()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].Duration = net.ReadFloat()
end
net.Receive("e2p_setduration", set_duration)

local function set_startsize()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].StartSize = net.ReadFloat()
end
net.Receive("e2p_setstartsize", set_startsize)

local function set_endsize()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].EndSize = net.ReadFloat()
end
net.Receive("e2p_setendsize", set_endsize)

-- local function set_3d()
-- 	local eid = net.ReadUInt( 16 )
-- 	initDefaults(eid)
-- 	Data[eid].ThreeD = net.ReadUInt( 4 )
-- end
-- net.Receive( "e2p_set3d", set_3d )

-- local function set_startlength()
-- 	local eid = net.ReadUInt( 16 )
-- 	initDefaults(eid)
-- 	Data[eid].StartLength = net.ReadFloat()
-- -- -- -- -- -- -- -- end
-- net.Receive( "e2p_setstartlength", set_startlength)

-- local function set_endlength()
-- 	local eid = net.ReadUInt( 16 )
-- 	initDefaults(eid)
-- 	Data[eid].EndLength = net.ReadFloat()
-- end
-- net.Receive( "e2p_setendlength", set_endlength)

local function set_startAlpha()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].StartAlpha = net.ReadFloat()
end
net.Receive("e2p_setstartAlpha", set_startAlpha)

local function set_endAlpha()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].EndAlpha = net.ReadFloat()
end
net.Receive("e2p_setendAlpha", set_endAlpha)

local function set_color()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].Color = net.ReadVector()
end
net.Receive("e2p_setcolor", set_color)

local function set_position()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    p = net.ReadVector()
    Data[eid].Position = p
end

net.Receive("e2p_setposition", set_position)

local function set_velocity()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].Velocity = net.ReadVector()
end
net.Receive("e2p_setvelocity", set_velocity)

local function set_pitch()
    local eid = net.ReadUInt(16)
    initDefaults(eid)
    Data[eid].Pitch = net.ReadFloat()
end
net.Receive("e2p_setpitch", set_pitch)

local function create_particle(len)
    local eid = net.ReadUInt(16)
    initDefaults(eid)

    local emitter
    if Data[eid].Emitter then
        emitter = Data[eid].Emitter
    else
        emitter = ParticleEmitter(Data[eid].Position, false)
        Data[eid].Emitter = emitter
    end

    local ent = Entity(eid)

    if not IsValid(ent) then
        return
    end

    if emitter then
        local mat = Data[eid].Path
        if (type(mat) == "table") then
            local r = math.random(table.maxn(mat))
            mat = mat[r]
        end
        mat = Material(mat, nil)
        if (not mat) then
            -- print("Material invalid")
            return
        end
        local particle = emitter:Add(mat, Data[eid].Position)
        -- print("Material: " .. mat)
        -- print(type(mat))

        particle:SetColor(Data[eid].Color.x, Data[eid].Color.y, Data[eid].Color.z)
        particle:SetStartAlpha(Data[eid].StartAlpha)
        particle:SetEndAlpha(Data[eid].EndAlpha)
        particle:SetVelocity(Data[eid].Velocity)
        particle:SetDieTime(Data[eid].Duration)
        particle:SetStartSize(Data[eid].StartSize)
        particle:SetEndSize(Data[eid].EndSize)

        particle:SetAngles(Angle(Data[eid].Pitch, 0, 0))
        particle:SetGravity(Data[eid].Gravity)
        particle:SetCollide(tobool(Data[eid].Collision))
        particle:SetBounce(Data[eid].Bounce)
    end
end
net.Receive("e2p_particle", create_particle)

