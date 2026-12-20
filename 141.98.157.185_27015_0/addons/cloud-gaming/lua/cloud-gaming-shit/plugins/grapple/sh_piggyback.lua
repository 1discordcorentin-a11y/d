-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/grapple/sh_piggyback.lua
local Grapple = Cloud.Grapple

Cloud.Questions.Register("grapple_piggyback", "Piggyback", "Let %s ride on your back?", 1, true, 10)

function Grapple.CarrierOf(ply)
	if !ply:InVehicle() then return end
	local seat = ply:GetVehicle()
	local carrier = IsValid(seat) && seat:GetParent()
	if IsValid(carrier) && carrier:IsPlayer() then
		return carrier
	end
end

hook.Add("CalcMainActivity", "Grapple.Piggyback", function(ply)
	if !Grapple.CarrierOf(ply) then return end
	local seq = ply:LookupSequence("drive_pd")
	if seq >= 0 then
		return ACT_MP_STAND_IDLE, seq
	end
end)

local DEFAULT_SIZE = {3.8, 10, 8.3, 8.1, 4.6}
local GAP, LIFT, EYE_SIDE, BLADE = -1.5, 3.5, -6, 1
local HAND_OUT, HAND_UP, HAND_SPREAD = 0.5, 1, 3.5
local GRIP_UP, GRIP_FWD = 1, 1
local KNEE_OUT, KNEE_FWD, KNEE_UP = 2.5, 2, 2
local FOOT_OUT, FOOT_FWD, FOOT_DOWN = 1.5, -3, 11

local function column(matrix, index)
	return Vector(matrix:GetField(1, index), matrix:GetField(2, index), matrix:GetField(3, index))
end

local function frameOf(matrix)
	return {pos = matrix:GetTranslation(), x = column(matrix, 1), y = column(matrix, 2), z = column(matrix, 3)}
end

Grapple.PiggybackFrame = frameOf

function Grapple.PiggybackSize(ent)
	local model = string.lower(string.Replace(ent:GetModel() || "", "\\", "/"))
	return Grapple.PiggybackModels && Grapple.PiggybackModels[model] || DEFAULT_SIZE
end

function Grapple.PiggybackPlan(carrier, carrierSize, riderSize)
	local chest, hips = frameOf(carrier.Spine4), frameOf(carrier.Pelvis)
	local chestUp, chestForward, chestLeft = chest.x:GetNormalized(), chest.y:GetNormalized(), chest.z:GetNormalized()
	local hipUp, hipForward, hipLeft = hips.y:GetNormalized(), hips.z:GetNormalized(), hips.x:GetNormalized()
	local up = (chest.pos - hips.pos):GetNormalized()
	local facing = column(carrier.Root, 1)
	local forward = (facing - up * facing:Dot(up)):GetNormalized()
	local left = up:Cross(forward)
	local shoulderL, shoulderR = carrier.L_UpperArm:GetTranslation(), carrier.R_UpperArm:GetTranslation()
	local shoulders = (shoulderL + shoulderR) * 0.5
	local twist = math.min(math.abs(chestForward:Dot(left)), 1)
	local blade = shoulderL:Distance(shoulderR) * 0.5 * BLADE
	local back = carrierSize[1] * math.sqrt(1 - twist ^ 2) + blade * twist
	local hands = chest.pos + chestForward * (carrierSize[3] + HAND_OUT) + chestUp * ((shoulders - chest.pos):Dot(chestUp) + HAND_UP)
	local knees = hips.pos + hipForward * KNEE_FWD + hipUp * KNEE_UP
	local kneeOut = hipLeft * (carrierSize[4] + KNEE_OUT)
	local feet = hips.pos + hipForward * FOOT_FWD - hipUp * FOOT_DOWN
	local footOut = hipLeft * (carrierSize[4] + FOOT_OUT)
	local grip = chestUp * (carrierSize[5] + GRIP_UP) + chestForward * GRIP_FWD
	local plan = {
		up = up, forward = forward, left = left, chest = chest.pos, shoulders = shoulders,
		gap = math.max(carrierSize[1], back) + riderSize[2] + GAP,
		lift = math.max(LIFT, carrierSize[5]),
		hands = {L = hands + chestLeft * HAND_SPREAD, R = hands - chestLeft * HAND_SPREAD},
		grips = {L = shoulderL + grip, R = shoulderR + grip},
		knees = {L = knees + kneeOut, R = knees - kneeOut},
		feet = {L = feet + footOut, R = feet - footOut},
		armPole = {L = chestLeft + chestUp * 0.5, R = chestUp * 0.5 - chestLeft},
		gripPole = {L = chestLeft - chestUp * 0.5, R = -chestLeft - chestUp * 0.5},
	}
	plan.eye = chest.pos + forward * (7 - plan.gap) + up * (plan.lift + 8) + left * EYE_SIDE
	plan.origin = chest.pos - forward * plan.gap - up * 20
	return plan
end

function Grapple.PiggybackChestTarget(plan, chest, shoulderL, shoulderR)
	local rise = ((shoulderL + shoulderR) * 0.5 - chest.pos):Dot(chest.x:GetNormalized())
	return plan.chest - plan.forward * plan.gap + plan.up * ((plan.shoulders - plan.chest):Dot(plan.up) + plan.lift - rise)
end

