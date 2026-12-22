-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/util/ents_sh.lua
function ENTITY:InBox(p1, p2)
	return self:GetPos():WithinAABox(p1, p2)
end

local s = rp.cfg.Spawns[game.GetMap()]
function ENTITY:InSpawn()
	if not s then return false end
	if self.IsInSpawn and (self.IsInSpawn >= CurTime()) then return true end
	return self:InBox(s[1], s[2])
end

local wep_classes = {
	weapon_taser		= true,
	weapon_crowbar 		= true,
	weapon_stunstick 	= true,
	weapon_rpg 			= true,
	weapon_crossbow 	= true,
	weapon_slam 		= true,
}
function ENTITY:IsIllegalWeapon()
	return wep_classes[self:GetClass()] and wep_classes[self:GetClass()] or (string.sub(self:GetClass(), 0, 3) == 'swb') or (string.sub(self:GetClass(), 0, 3) == 'm9k')
end

function rp.IsIllegalWeapon(class)
	return wep_classes[class] or (string.sub(class, 0, 3) == 'swb') or (string.sub(self:GetClass(), 0, 3) == 'm9k')
end

--
--	Модели игроков идут без ACT_IDLE, стойка у каждой называется по-своему,
--	а AI перебивает последовательность уже после Initialize, поэтому имя ищем
--	перебором и держим позу тиком
--
local idles = {'idle_all_01', 'idle_subtle', 'pose_standing_01', 'menu_combine'}

local function findIdle(ent)
	for _, name in ipairs(idles) do
		local seq = ent:LookupSequence(name)
		if seq and (seq > 0) then return seq end
	end

	for i = 1, (ent:GetSequenceCount() or 0) - 1 do
		if string.find(string.lower(ent:GetSequenceName(i) or ''), 'idle', 1, true) then return i end
	end

	return ent:SelectWeightedSequence(ACT_IDLE)
end

function ENTITY:HoldIdlePose()
	self:NextThink(CurTime())

	if not self.IdlePose then
		if ((self:GetSequenceCount() or 0) < 2) then return true end

		self.IdlePose = findIdle(self)
	end

	if (self.IdlePose > 0) then
		self:ResetSequence(self.IdlePose)
	end

	return true
end

-- Sight checks
if (SERVER) then return end

-- I try too hard
local LocalPlayer 			= LocalPlayer
local GetPos 				= ENTITY.GetPos
local EyePos 				= ENTITY.EyePos
local DistToSqr 			= VECTOR.DistToSqr
local IsLineOfSightClear 	= ENTITY.IsLineOfSightClear
local util_TraceLine 		= util.TraceLine
local GetAimVector 			= PLAYER.GetAimVector
local DotProduct 			= VECTOR.DotProduct

local lp
local trace = {
	mask 	= -1,
	filter 	= {},
}

-- Check if the ent is in your line of sight, fastish
function ENTITY:InSight()
	return false
end

function PLAYER:InSight()
	return false
end

-- Check if the ent is in your line of sight, very slow
function ENTITY:InTrace()
	return false
end

function PLAYER:InTrace()
	return false
end

-- Check if the ent is on your screen, very fast
function ENTITY:InView()
	return false
end

function ENTITY:InDistance()
	return false
end

hook('Think', 'VisChecks', function()
	if IsValid(LocalPlayer()) then
		lp = LocalPlayer()
		trace.filter[1] = LocalPlayer()

		function ENTITY:InSight()
			if (DistToSqr(GetPos(self), GetPos(lp)) < 250000) then
				return IsLineOfSightClear(lp, self)
			end
			return false
		end

		function PLAYER:InSight()
			if (DistToSqr(EyePos(self), EyePos(lp)) < 250000) then
				return IsLineOfSightClear(lp, self)
			end
			return false
		end

		function ENTITY:InTrace()
			trace.start 	= EyePos(lp)
			trace.endpos 	= GetPos(self)
			trace.filter[2] = self

			return not util_TraceLine(trace).Hit
		end

		function PLAYER:InTrace()
			trace.start 	= EyePos(lp)
			trace.endpos 	= EyePos(self)
			trace.filter[2] = self

			return not util_TraceLine(trace).Hit
		end

		function ENTITY:InView()
			return (DotProduct(GetPos(self) - GetPos(lp), GetAimVector(lp)) > 0)
		end

		function ENTITY:InDistance(maxDistance)
			local dist = DistToSqr(GetPos(self), GetPos(lp))
			return (dist < (maxDistance or 250000)), dist
		end

		hook.Remove('Think', 'VisChecks')
	end
end)
