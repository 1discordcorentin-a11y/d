-- oink.industries
-- lua source: lua/autorun/gmodrp_map_rails.lua
if SERVER then AddCSLuaFile() end

local rail = {Type = 'anim', Base = 'base_anim', RenderGroup = RENDERGROUP_OPAQUE}

function rail:Initialize()
    local mins, maxs = self:OBBMins(), self:OBBMaxs()
    self:PhysicsInitBox(mins, maxs)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:EnableCustomCollisions(true)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:EnableMotion(false) end
    self:SetCollisionGroup(COLLISION_GROUP_NONE)
    self.PhysgunDisabled = true
    self.DoNotDuplicate = true
end

function rail:Draw() end
function rail:CanTool() return false end
function rail:PhysgunPickup() return false end

scripted_ents.Register(rail, 'gmodrp_map_rail')
if CLIENT or game.GetMap() ~= 'rp_bangclaw_micvol' then return end

local models = {
    'models/props/de_train/handrail_alley-upperdeck.mdl',
    'models/props/de_train/handrail_singlespan_128.mdl',
}
local points = {
    {1, Vector(-624, -1400, 72), 90},
    {2, Vector(-432, -1456, 72), 225},
    {1, Vector(-376, -2168, 72), 180},
    {1, Vector(-376, -1912, 72), 180},
    {1, Vector(-376, -1656, 72), 180},
    {2, Vector(-976, -1456, 72), 315},
    {1, Vector(-784, -1400, 72), 90},
    {1, Vector(-1028, -1648, 72), 180},
    {1, Vector(-1028, -1904, 72), 180},
    {2, Vector(-1028, -2096, 72), 180},
    {2, Vector(-792, 444, 352), 270},
    {2, Vector(-600, 444, 352), 270},
    {2, Vector(-792, 444, 208), 270},
    {2, Vector(-600, 444, 208), 270},
    {1, Vector(3792, -1928, 640), 270},
    {2, Vector(3952, -1928, 640), 270},
    {2, Vector(3664, -1992, 640), 0},
    {2, Vector(4016, -1992, 640), 0},
    {2, Vector(4528, -1992, 640), 0},
    {2, Vector(4464, -1928, 640), 270},
    {1, Vector(4304, -1928, 640), 270},
    {2, Vector(4176, -1992, 640), 0},
    {2, Vector(3664, -1992, 496), 0},
    {1, Vector(3792, -1928, 496), 270},
    {2, Vector(4016, -1992, 496), 0},
    {2, Vector(4176, -1992, 496), 0},
    {2, Vector(4464, -1928, 496), 270},
    {2, Vector(4528, -1992, 496), 0},
    {2, Vector(3664, -1992, 352), 0},
    {1, Vector(3792, -1928, 352), 270},
    {2, Vector(4016, -1992, 352), 0},
    {2, Vector(4176, -1992, 352), 0},
    {2, Vector(4464, -1928, 352), 270},
    {2, Vector(4528, -1992, 352), 0},
    {2, Vector(3664, -1992, 208), 0},
    {1, Vector(3792, -1928, 208), 270},
    {2, Vector(4016, -1992, 208), 0},
    {2, Vector(4176, -1992, 208), 0},
    {2, Vector(4464, -1928, 208), 270},
    {2, Vector(4528, -1992, 208), 0},
    {2, Vector(3952, -1928, 496), 270},
    {2, Vector(3952, -1928, 208), 270},
    {1, Vector(4304, -1928, 496), 270},
    {1, Vector(4304, -1928, 352), 270},
    {1, Vector(4304, -1928, 208), 270},
    {2, Vector(3144, -1544, 640), 270},
    {1, Vector(3016, -1544, 640), 270},
    {1, Vector(2888, -1672, 640), 0},
    {2, Vector(8257, -2242, 208), 0},
    {2, Vector(8574, -2177, 208), 270},
    {2, Vector(8639, -2242, 208), 0},
    {1, Vector(8639, -2366, 208), 0},
    {1, Vector(8257, -2370, 208), 0},
    {2, Vector(8574, -2494, 208), 270},
    {1, Vector(2432, -708, 216), 270},
    {1, Vector(2688, -708, 216), 270},
    {1, Vector(2300, -576, 216), 0},
    {1, Vector(2820, -576, 216), 0},
    {1, Vector(2432, -444, 216), 270},
    {1, Vector(2688, -444, 216), 270},
    {1, Vector(5572, -2228, 200), 270},
    {1, Vector(5572, -2068, 200), 270},
    {2, Vector(5444, -2132, 200), 0},
    {2, Vector(5444, -2164, 200), 0},
    {2, Vector(5700, -2164, 200), 0},
    {2, Vector(5700, -2132, 200), 0},
    {2, Vector(5564, -2004, 200), 270},
    {2, Vector(5500, -1940, 200), 0},
    {2, Vector(3952, -1928, 352), 270},
    {1, Vector(8386, -2177, 208), 270},
}

local function setup()
    for _, ent in ipairs(ents.FindByClass('gmodrp_map_rail')) do ent:Remove() end
    for _, point in ipairs(points) do
        if not util.IsInWorld(point[2]) then continue end
        local ent = ents.Create('gmodrp_map_rail')
        ent:SetModel(models[point[1]])
        ent:SetPos(point[2])
        ent:SetAngles(Angle(0, point[3], 0))
        ent:Spawn()
    end
end

hook.Add('InitPostEntity', 'GmodRP.MapRails', setup)
hook.Add('PostCleanupMap', 'GmodRP.MapRails', setup)

