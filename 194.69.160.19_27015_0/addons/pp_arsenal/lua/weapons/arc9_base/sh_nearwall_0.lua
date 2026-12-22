-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_nearwall.lua
SWEP.NearWallTick = 0
SWEP.NearWallCached = false

local arc9_mod_nearwall = GetConVar("arc9_mod_nearwall")

do
    local traceResults = {}

    local traceData = {
        start = true,
        endpos = true,
        filter = true,
        mask = MASK_SHOT_HULL,
        output = traceResults
    }

    local VECTOR = FindMetaTable("Vector")
    local vectorAdd = VECTOR.Add
    local vectorMul = VECTOR.Mul

    local angleForward = FindMetaTable("Angle").Forward
    local entityGetOwner = FindMetaTable("Entity").GetOwner

    local engineTickCount = engine.TickCount

    function SWEP:GetIsNearWall()
        if !arc9_mod_nearwall:GetBool() then return end

        local now = engineTickCount()

        if self.NearWallTick == now then return self.NearWallCached end

        if (self.NearWallLastCheck or 0) > now then return self.NearWallCached end
        self.NearWallLastCheck = now + 8 -- 8 ticks before next check

        local length = self:GetProcessedValue("BarrelLength", true)

        if length == 0 then return false end

        local startPos = self:GetShootPos()

        local endPos = angleForward(self:GetShootDir())
        vectorMul(endPos, length)
        vectorAdd(endPos, startPos)

        traceData.start = startPos
        traceData.endpos = endPos
        traceData.filter = entityGetOwner(self)

        util.TraceLine(traceData)
        local hit = traceResults.Hit

        self.NearWallCached = hit
        self.NearWallTick = now

        return hit
    end
end

local swepGetIsNearWall = SWEP.GetIsNearWall
local math_Approach = math.Approach
local FrameTime = FrameTime

function SWEP:ThinkNearWall()
    if !arc9_mod_nearwall:GetBool() then return end
    
    local time = self:GetProcessedValue("SprintToFireTime", true) * 0.75 -- less time
    -- Conserver le sondage du monde et toutes les transitions. Au repos
    -- le serveur n'a ni interpolation ni état réseau à réécrire.
    local current = self.dt.NearWallAmount
    local target = swepGetIsNearWall(self) and 1 or 0
    if SERVER and time > 0 and current == target then return end
    if math.abs(self:GetOwner():GetNW2Float("leaning_fraction", 0)) > 0.1 then time = 0.1 end
    self:SetNearWallAmount(math_Approach(current, target, FrameTime() / time))
end
