-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/bombs/sh_electronic_fuse.lua
if SERVER then AddCSLuaFile() end

-- Une échéance positive tourne en temps de jeu. Une valeur négative garde la durée
-- restante, y compris si la charge se colle à sa cible au milieu d'une coupure.
local function setClock(self, value)
    self.PPFuseClock = value
    if self.SetPPFuseTime then self:SetPPFuseTime(value) end
end

local function remaining(self)
    local value = SERVER and (self.PPFuseClock or 0) or self:GetPPFuseTime()
    if value <= 0 then return -value end
    return math.max(0, value - CurTime())
end

local function start(self, seconds)
    if self.PPFusePaused or self.PPWaitForPin and not self.isPinned then
        setClock(self, -seconds)
    else
        setClock(self, CurTime() + seconds)
    end
end

local function pause(self, state)
    self.PPFusePaused = true
    local deadline = self.PPFuseClock
    if deadline and deadline > 0 then setClock(self, -math.max(0, deadline - state.started)) end
    if not self.PPKeepThinkCadence then self:NextThink(state.expires) end
    if self.PPFusePower then self:PPFusePower(false) end
end

local function resume(self, state)
    if not self.PPFusePaused then return end
    self.PPFusePaused = nil
    local value = self.PPFuseClock
    if value and value < 0 and not (self.PPWaitForPin and not self.isPinned) then
        setClock(self, math.min(CurTime(), state.expires) - value)
    end
    if not self.PPKeepThinkCadence then self:NextThink(CurTime()) end
    if self.PPFusePower then self:PPFusePower(true) end
end

local function setup(self)
    self:NetworkVar("Float", 0, "PPFuseTime")
end

return function(definition, replicated)
    definition.PPElectronic = true
    if replicated then definition.SetupDataTables = setup end
    definition.GetLifeTime = remaining
    if SERVER then
        definition.SetLifeTime = start
        definition.PPOnEMPStart = pause
        definition.PPOnEMPEnd = resume
    end
end

