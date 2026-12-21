-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/deployable_tool/shared.lua
SWEP.UseHands = true
SWEP.WorldModel = ""

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.NoSights = true

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Yaw")
	self:NetworkVar("Bool", 0, "Placeable")
	self:NetworkVar("Int", 1, "ItemID")
end

function SWEP:GetItem()
	return DarkRPEntities[self:GetItemID()]
end

function SWEP:GetDeployableDefinition(item)
	local stored = item.deployable_class and scripted_ents.GetStored(item.deployable_class)
	return stored and stored.t
end

function SWEP:GetPlacementAngle()
	local pl = self:GetOwner()
	local yaw = pl:GetAngles().y - self:GetYaw()
	if pl:KeyDown(IN_SPEED) then yaw = math.Round(yaw / 15) * 15 end

	return Angle(0, yaw, 0)
end

local MIN_GROUND_NORMAL_Z = .7
local MAX_GROUND_LIFT = 32
local GROUND_TRACE_DEPTH = 1
local GROUND_CLEARANCE = .5
local GROUND_LIFT_STEP = 1
local PLACEMENT_TRACE_HULL_SIZE = 4

function SWEP:GetPlacementPos(hitPos, mins, maxs, hitNormal)
	local pos = hitPos + Vector(
		-(mins.x + maxs.x) * .5,
		-(mins.y + maxs.y) * .5,
		-PLACEMENT_TRACE_HULL_SIZE - mins.z + GROUND_CLEARANCE
	)
	if not hitNormal or hitNormal.z < MIN_GROUND_NORMAL_Z then return pos end

	-- Sweep the full upright bounds onto the slope, not just their center.
	local trace = {
		start = pos + Vector(0, 0, MAX_GROUND_LIFT),
		endpos = pos - Vector(0, 0, GROUND_TRACE_DEPTH),
		filter = {self:GetOwner(), self.box, self.prop},
		mins = mins,
		maxs = maxs,
	}
	local ground = util.TraceHull(trace)

	-- A low ceiling can block the maximum lift while a smaller lift still fits.
	if ground.StartSolid then
		for lift = GROUND_LIFT_STEP, MAX_GROUND_LIFT - GROUND_LIFT_STEP, GROUND_LIFT_STEP do
			trace.start = pos + Vector(0, 0, lift)
			ground = util.TraceHull(trace)
			if not ground.StartSolid then break end
		end
	end

	if ground.StartSolid or not ground.HitWorld or ground.HitNormal.z < MIN_GROUND_NORMAL_Z then return pos end

	return ground.HitPos + Vector(0, 0, GROUND_CLEARANCE)
end

