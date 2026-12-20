-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/grapple/cl_piggyback.lua
local Grapple = Cloud.Grapple

local WRAP_REACH = 0.97
local BONES = {"Pelvis", "Spine4", "L_UpperArm", "R_UpperArm", "L_Forearm", "R_Forearm", "L_Hand", "R_Hand", "L_Thigh", "R_Thigh", "L_Calf", "R_Calf", "L_Foot", "R_Foot"}
local SIDES = {"L", "R"}
local hintColor = Color(170, 170, 170, 220)
local boneCache = {}

local function boneIds(ent)
	local model = ent:GetModel()
	if !model then return false end
	local ids = boneCache[model]
	if !ids then
		ids = {}
		for _, name in ipairs(BONES) do
			local id = ent:LookupBone("ValveBiped.Bip01_" .. name)
			if !id then return false end
			ids[name] = id
		end
		boneCache[model] = ids
	end
	return ids
end

local function toMatrix(frame)
	return Matrix({{frame.x.x, frame.y.x, frame.z.x, frame.pos.x}, {frame.x.y, frame.y.y, frame.z.y, frame.pos.y}, {frame.x.z, frame.y.z, frame.z.z, frame.pos.z}, {0, 0, 0, 1}})
end

local function rebase(frame, oldParent, newParent)
	local function toLocal(vec)
		return Vector(vec:Dot(oldParent.x) / math.max(oldParent.x:LengthSqr(), 1e-9), vec:Dot(oldParent.y) / math.max(oldParent.y:LengthSqr(), 1e-9), vec:Dot(oldParent.z) / math.max(oldParent.z:LengthSqr(), 1e-9))
	end
	local function toWorld(vec)
		return newParent.x * vec.x + newParent.y * vec.y + newParent.z * vec.z
	end
	return {pos = newParent.pos + toWorld(toLocal(frame.pos - oldParent.pos)), x = toWorld(toLocal(frame.x)), y = toWorld(toLocal(frame.y)), z = toWorld(toLocal(frame.z))}
end

local function limbFrame(direction, hinge, origin, old)
	local x = direction:GetNormalized()
	local z = (hinge - x * hinge:Dot(x)):GetNormalized()
	return {pos = origin, x = x * old.x:Length(), y = z:Cross(x) * old.y:Length(), z = z * old.z:Length()}
end

local function bendLimb(upper, lower, tip, target, pole, side)
	local start = upper.pos
	local upperLength, lowerLength = start:Distance(lower.pos), lower.pos:Distance(tip.pos)
	local toTarget = target - start
	local distance = toTarget:Length()
	if distance < 0.001 || upperLength < 0.001 || lowerLength < 0.001 then return end
	local direction = toTarget / distance
	local reach = math.Clamp(distance, math.abs(upperLength - lowerLength) + 0.01, upperLength + lowerLength - 0.01)
	local bend = pole - direction * pole:Dot(direction)
	if bend:LengthSqr() < 0.000001 then
		bend = (lower.pos - start) - direction * (lower.pos - start):Dot(direction)
	end
	bend:Normalize()
	local cosStart = math.Clamp((upperLength * upperLength + reach * reach - lowerLength * lowerLength) / (2 * upperLength * reach), -1, 1)
	local joint = start + direction * (cosStart * upperLength) + bend * (math.sqrt(1 - cosStart * cosStart) * upperLength)
	local hinge = bend:Cross(direction) * side
	return limbFrame(joint - start, hinge, start, upper), limbFrame(start + direction * reach - joint, hinge, joint, lower)
end

local function aimLimb(upper, lower, tip, jointTarget, tipTarget, side)
	local start = upper.pos
	local joint = start + (jointTarget - start):GetNormalized() * start:Distance(lower.pos)
	local finish = joint + (tipTarget - joint):GetNormalized() * lower.pos:Distance(tip.pos)
	local hinge = (joint - start):Cross(finish - joint)
	if hinge:LengthSqr() < 0.000001 then return end
	hinge:Normalize()
	return limbFrame(joint - start, hinge * side, start, upper), limbFrame(finish - joint, hinge * side, joint, lower)
end

local function slideIntoReach(start, wanted, fallback, reach)
	if start:Distance(wanted) <= reach then return 0 end
	if start:Distance(fallback) > reach then return 1 end
	local inside, outside = 1, 0
	for _ = 1, 16 do
		local middle = (inside + outside) * 0.5
		if start:Distance(wanted + (fallback - wanted) * middle) <= reach then
			inside = middle
		else
			outside = middle
		end
	end
	return inside
end

local function readFrames(ent)
	local frames = {}
	for bone = 0, ent:GetBoneCount() - 1 do
		local matrix = ent:GetBoneMatrix(bone)
		if matrix then
			frames[bone] = Grapple.PiggybackFrame(matrix)
		end
	end
	return frames
end

local function placeBody(frames, ids, plan)
	local chest = frames[ids.Spine4]
	local riderUp, riderForward, riderLeft = chest.x:GetNormalized(), chest.y:GetNormalized(), chest.z:GetNormalized()
	local function turn(vec)
		return plan.up * vec:Dot(riderUp) + plan.forward * vec:Dot(riderForward) + plan.left * vec:Dot(riderLeft)
	end
	local pivot = chest.pos
	local move = Grapple.PiggybackChestTarget(plan, chest, frames[ids.L_UpperArm].pos, frames[ids.R_UpperArm].pos) - pivot
	for bone, frame in pairs(frames) do
		frames[bone] = {pos = turn(frame.pos - pivot) + pivot + move, x = turn(frame.x), y = turn(frame.y), z = turn(frame.z)}
	end
end

local function poseArms(frames, ids, plan, placed)
	local reach = WRAP_REACH * (frames[ids.L_UpperArm].pos:Distance(frames[ids.L_Forearm].pos) + frames[ids.L_Forearm].pos:Distance(frames[ids.L_Hand].pos))
	plan.wrapped = 0
	for _, side in ipairs(SIDES) do
		local upper, lower, tip = frames[ids[side .. "_UpperArm"]], frames[ids[side .. "_Forearm"]], frames[ids[side .. "_Hand"]]
		local slide = slideIntoReach(upper.pos, plan.hands[side], plan.grips[side], reach)
		plan.wrapped = plan.wrapped + (slide < 0.5 && 1 || 0)
		local target = plan.hands[side] + (plan.grips[side] - plan.hands[side]) * slide
		local pole = plan.armPole[side] + (plan.gripPole[side] - plan.armPole[side]) * slide
		local upperFrame, lowerFrame = bendLimb(upper, lower, tip, target, pole, -1)
		if upperFrame then
			placed[ids[side .. "_UpperArm"]], placed[ids[side .. "_Forearm"]] = upperFrame, lowerFrame
		end
	end
end

local function poseLegs(frames, ids, plan, placed)
	for _, side in ipairs(SIDES) do
		local upperFrame, lowerFrame = aimLimb(frames[ids[side .. "_Thigh"]], frames[ids[side .. "_Calf"]], frames[ids[side .. "_Foot"]], plan.knees[side], plan.feet[side], 1)
		if upperFrame then
			placed[ids[side .. "_Thigh"]], placed[ids[side .. "_Calf"]] = upperFrame, lowerFrame
		end
	end
end

local function writeFrames(ent, frames, placed)
	local final, moved = {}, {}
	for bone = 0, ent:GetBoneCount() - 1 do
		local frame = frames[bone]
		if frame then
			local parent = ent:GetBoneParent(bone)
			if placed[bone] then
				frame = placed[bone]
				moved[bone] = true
			elseif parent && parent >= 0 && moved[parent] then
				frame = rebase(frame, frames[parent], final[parent])
				moved[bone] = true
			end
			final[bone] = frame
			ent:SetBoneMatrix(bone, toMatrix(frame))
		end
	end
end

function Grapple.PiggybackApply(ent, ids, plan)
	local frames = readFrames(ent)
	for _, id in pairs(ids) do
		if !frames[id] then return end
	end
	placeBody(frames, ids, plan)
	local placed = {}
	poseArms(frames, ids, plan, placed)
	poseLegs(frames, ids, plan, placed)
	writeFrames(ent, frames, placed)
end

local function riderOf(ply)
	local weapon = ply:GetActiveWeapon()
	local rider = IsValid(weapon) && weapon.GetRider && weapon:GetRider()
	if IsValid(rider) then
		return rider
	end
end

local function faceView(ply)
	local frame = FrameNumber()
	if ply.GrappleFacedFrame == frame then return end
	ply.GrappleFacedFrame = frame
	ply:SetRenderAngles(Angle(0, ply:EyeAngles().y, 0))
	ply:InvalidateBoneCache()
end

local function capture(carrier)
	local ids = boneIds(carrier)
	if !ids then return end
	faceView(carrier)
	carrier:SetupBones()
	local bones = {Root = Matrix()}
	bones.Root:SetAngles(carrier:GetRenderAngles())
	for name, id in pairs(ids) do
		local matrix = carrier:GetBoneMatrix(id)
		if !matrix then return end
		bones[name] = matrix
	end
	return bones
end

local function poseRider(rider)
	local ids = rider.GrapplePiggyPlan && boneIds(rider)
	if ids then
		Grapple.PiggybackApply(rider, ids, rider.GrapplePiggyPlan)
	end
end

hook.Add("PrePlayerDraw", "Grapple.Piggyback", function(ply)
	if riderOf(ply) then
		faceView(ply)
	end
	local carrier = Grapple.CarrierOf(ply)
	if carrier == LocalPlayer() && !carrier:ShouldDrawLocalPlayer() then
		ply:DrawShadow(false)
		return true
	end
	local bones = carrier && boneIds(ply) && capture(carrier)
	if !bones then
		if ply.GrapplePiggyPlan then
			ply.GrapplePiggyPlan = nil
			ply:SetRenderOrigin()
			ply:DrawShadow(true)
		end
		return
	end
	if !ply.GrapplePiggyHooked then
		ply.GrapplePiggyHooked = true
		ply:AddCallback("BuildBonePositions", poseRider)
	end
	local plan = Grapple.PiggybackPlan(bones, Grapple.PiggybackSize(carrier), Grapple.PiggybackSize(ply))
	ply.GrapplePiggyPlan = plan
	ply:SetRenderOrigin(plan.origin)
	ply:DrawShadow(false)
	ply:InvalidateBoneCache()
	ply:SetupBones()
end)

hook.Add("CalcView", "Grapple.Piggyback", function(ply, origin, angles, fov)
	local carrier = Grapple.CarrierOf(ply)
	local bones = carrier && capture(carrier)
	if !bones then return end
	return {origin = Grapple.PiggybackPlan(bones, Grapple.PiggybackSize(carrier), Grapple.PiggybackSize(ply)).eye, angles = angles, fov = fov, drawviewer = false}
end)

hook.Add("HUDPaint", "Grapple.Piggyback", function()
	local ply = LocalPlayer()
	local rider, carrier = riderOf(ply), Grapple.CarrierOf(ply)
	local text, hint
	if rider then
		text, hint = "Carrying " .. rider:Nick(), "Right-click - put down"
	elseif carrier then
		text, hint = "On " .. carrier:Nick() .. "'s back", "Jump - get off"
	else
		return
	end
	surface.SetFont("dank_ui.small")
	local width = surface.GetTextSize(text) + surface.GetTextSize(hint) + 40
	local x, y = ScrW() - width - 10, 10
	draw.RoundedBox(0, x, y, width, 32, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, width, 32)
	draw.SimpleText(text, "dank_ui.small", x + 10, y + 6, DankUI.TextColor)
	draw.SimpleText(hint, "dank_ui.small", x + width - 10, y + 6, hintColor, TEXT_ALIGN_RIGHT)
end)

