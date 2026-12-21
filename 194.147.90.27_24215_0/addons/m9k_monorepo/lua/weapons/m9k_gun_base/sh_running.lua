-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_gun_base/sh_running.lua
AddCSLuaFile()

local SPRINT_MASK=bit.bor(IN_MOVELEFT,IN_MOVERIGHT,IN_FORWARD,IN_BACK)

local function isRunning(self)
local ply=self:GetOwner()


if!ply:IsPlayer()then return false end

 return ply:IsSprinting()&&ply:KeyDown(SPRINT_MASK)
end

function SWEP:UpdateRunning()
local running=isRunning(self)

if running~=self:GetRunning()then
 self[running&&"StartRunning"||"StopRunning"](self)
end

 self:SetRunning(running)
end

function SWEP:StartRunning()
end

function SWEP:StopRunning()
if!self.CanShootWhileRunning then
 self:SetNextPrimaryFire(CurTime()+self.IronSightTime+0.05)
end
end
