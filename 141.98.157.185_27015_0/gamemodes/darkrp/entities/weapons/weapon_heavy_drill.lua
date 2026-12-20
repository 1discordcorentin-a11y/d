-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_heavy_drill.lua
AddCSLuaFile()

SWEP.Base = "weapon_drill"
SWEP.PrintName = "Heavy Vault Drill"
SWEP.Category = "CG"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Instructions = "Left click on the bank's large map vault door to deploy the drill."
SWEP.ViewModel = Model("models/dannio/cloudgaming/drill_c_hands.mdl")
SWEP.WorldModel = Model("models/dannio/cloudgaming/drillentity.mdl")
SWEP.HandsModel = SWEP.ViewModel
SWEP.HoldType = "physgun"

if CLIENT then
	local spineName = "ValveBiped.Bip01_Spine4"
	local carryScale = 0.6
	local carrySize = Matrix()
	carrySize:SetScale(Vector(carryScale, carryScale, carryScale))

	local function BoneAngles(matrix)
		local rotation = Matrix(matrix)
		rotation:SetScale(Vector(1, 1, 1))
		return rotation:GetAngles()
	end

	local function AimBone(original, position, from, to)
		from, to = from:GetNormalized(), to:GetNormalized()
		local axis = from:Cross(to)
		local dot = math.Clamp(from:Dot(to), -1, 1)
		if axis:LengthSqr() < 0.000001 then
			axis = from:Cross(Vector(0, 0, 1))
			if axis:LengthSqr() < 0.000001 then axis = from:Cross(Vector(0, 1, 0)) end
		end
		local angles = BoneAngles(original)
		angles:RotateAroundAxis(axis:GetNormalized(), math.deg(math.acos(dot)))
		local result = Matrix()
		result:SetAngles(angles)
		result:SetScale(original:GetScale())
		result:SetTranslation(position)
		return result
	end

	local function FitArm(owner, arm, transform)
		-- Snapshot the player's skeleton before moving it; viewmodel limb lengths do not fit players.
		local original = {}
		for _, bone in ipairs(arm.bones) do
			if owner:GetBoneName(bone.id) == "__INVALIDBONE__" then return end
			local matrix = owner:GetBoneMatrix(bone.id)
			if !matrix then return end
			original[bone.id] = Matrix(matrix)
		end
		local upper, lower, hand = original[arm.upper], original[arm.lower], original[arm.hand]
		local shoulder, elbow, wrist = upper:GetTranslation(), lower:GetTranslation(), hand:GetTranslation()
		local upperLength, lowerLength = shoulder:Distance(elbow), elbow:Distance(wrist)
		if upperLength < 0.01 || lowerLength < 0.01 then return end

		local grip = transform * arm.grip
		local direction = grip:GetTranslation() - shoulder
		local distance = direction:Length()
		if distance < 0.001 then direction = wrist - shoulder end
		if direction:LengthSqr() < 0.000001 then direction = elbow - shoulder end
		direction = direction:GetNormalized()
		-- Solve the elbow with fixed upper/lower arm lengths, clamping out-of-reach grips.
		distance = math.Clamp(distance, math.abs(upperLength - lowerLength) + 0.001, upperLength + lowerLength - 0.001)
		local along = (upperLength * upperLength - lowerLength * lowerLength + distance * distance) / (2 * distance)
		local height = math.sqrt(math.max(0, upperLength * upperLength - along * along))
		local bend = (transform * arm.elbow):GetTranslation() - shoulder
		bend = bend - direction * bend:Dot(direction)
		if bend:LengthSqr() < 0.000001 then
			bend = elbow - shoulder
			bend = bend - direction * bend:Dot(direction)
		end
		if bend:LengthSqr() < 0.000001 then bend = direction:Cross(BoneAngles(upper):Up()) end
		if bend:LengthSqr() < 0.000001 then bend = direction:Cross(BoneAngles(upper):Right()) end
		local targetElbow = shoulder + direction * along + bend:GetNormalized() * height
		local targetWrist = shoulder + direction * distance
		local posed = {
			[arm.upper] = AimBone(upper, shoulder, elbow - shoulder, targetElbow - shoulder),
			[arm.lower] = AimBone(lower, targetElbow, wrist - elbow, targetWrist - targetElbow),
		}
		local targetHand = Matrix()
		targetHand:SetAngles(BoneAngles(grip))
		targetHand:SetScale(hand:GetScale())
		targetHand:SetTranslation(targetWrist)
		posed[arm.hand] = targetHand
		-- Fingers and twist bones follow their parent, retaining the player's original proportions.
		for _, bone in ipairs(arm.bones) do
			if !posed[bone.id] then
				posed[bone.id] = posed[bone.parent] * original[bone.parent]:GetInverse() * original[bone.id]
			end
			owner:SetBoneMatrix(bone.id, posed[bone.id])
		end
	end

	local function BuildCarryPose(owner)
		local weapon = owner.HeavyDrillCarryWeapon
		if !IsValid(weapon) || owner:GetActiveWeapon() != weapon || !owner:Alive() then return end
		local model = weapon.HandsEnt
		if !IsValid(model) || !model.CarryArms then return end
		local spine = owner:GetBoneMatrix(model.CarrySpine)
		if !spine then return end

		local transform = spine * carrySize * model.CarryOrigin
		for _, arm in ipairs(model.CarryArms) do FitArm(owner, arm, transform) end
		weapon.CarryTransform = transform
		weapon.CarryFrame = FrameNumber()
	end

	function SWEP:RemoveHandsModel()
		local owner = self.CarryOwner
		if IsValid(owner) then
			if self.CarryCallback then owner:RemoveCallback("BuildBonePositions", self.CarryCallback) end
			if owner.HeavyDrillCarryWeapon == self then owner.HeavyDrillCarryWeapon = nil end
			owner:InvalidateBoneCache()
		end
		if IsValid(self.HandsEnt) then self.HandsEnt:Remove() end
		self.HandsEnt, self.CarryOwner, self.CarryCallback = nil, nil, nil
		self.CarryTransform, self.CarryFrame = nil, nil
	end

	function SWEP:PrepareCarryPose(owner)
		if self.HandsEnt && (!IsValid(self.HandsEnt) || !self.HandsEnt.CarryArms || self.CarryOwner != owner || self.CarryPlayerModel != owner:GetModel()) then
			self:RemoveHandsModel()
		end
		if IsValid(self.HandsEnt) then return true end

		local spine = owner:LookupBone(spineName)
		if !spine then return false end
		local model = ClientsideModel(self.HandsModel)
		if !IsValid(model) then return false end
		model:SetNoDraw(true)
		model:SetPos(vector_origin)
		model:SetAngles(angle_zero)
		model:ResetSequence("idle")
		model:SetCycle(0)
		model:SetPlaybackRate(0)
		model:SetupBones()

		local sourceSpine = model:LookupBone(spineName)
		local sourceMatrix = sourceSpine && model:GetBoneMatrix(sourceSpine)
		if !sourceMatrix then model:Remove() return false end
		model.CarryOrigin = sourceMatrix:GetInverse()
		model.CarrySpine = spine
		model.CarryArms = {}
		for _, side in ipairs({"R", "L"}) do
			local prefix = "ValveBiped.Bip01_" .. side .. "_"
			local arm = {
				upper = owner:LookupBone(prefix .. "UpperArm"),
				lower = owner:LookupBone(prefix .. "Forearm"),
				hand = owner:LookupBone(prefix .. "Hand"),
			}
			local sourceHand, sourceElbow = model:LookupBone(prefix .. "Hand"), model:LookupBone(prefix .. "Forearm")
			if !arm.upper || !arm.lower || !arm.hand || !sourceHand || !sourceElbow then model:Remove() return false end
			arm.grip, arm.elbow = model:GetBoneMatrix(sourceHand), model:GetBoneMatrix(sourceElbow)
			if !arm.grip || !arm.elbow then model:Remove() return false end
			arm.bones = {{id = arm.upper}}
			local function AddChildren(parent)
				for _, id in ipairs(owner:GetChildBones(parent)) do
					arm.bones[#arm.bones + 1] = {id = id, parent = parent}
					AddChildren(id)
				end
			end
			AddChildren(arm.upper)
			model.CarryArms[#model.CarryArms + 1] = arm
		end
		self.HandsEnt = model
		self.CarryOwner = owner
		self.CarryPlayerModel = owner:GetModel()
		self.CarryCallback = owner:AddCallback("BuildBonePositions", BuildCarryPose)
		return true
	end

	hook.Add("PrePlayerDraw", "HeavyDrill.FirstPersonGrip", function(owner)
		local weapon = owner:GetActiveWeapon()
		local previous = owner.HeavyDrillCarryWeapon
		if IsValid(previous) && (previous != weapon || !owner:Alive()) then previous:RemoveHandsModel() end
		if !IsValid(weapon) || weapon:GetClass() != "weapon_heavy_drill" || !owner:Alive() then return end
		if !weapon:PrepareCarryPose(owner) then return end
		owner.HeavyDrillCarryWeapon = weapon
		weapon.CarryTransform = nil
		owner:InvalidateBoneCache()
		owner:SetupBones()
	end)

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()
		if !IsValid(owner) then
			self:RemoveHandsModel()
			self:DrawModel()
			return
		end
		local model, transform = self.HandsEnt, self.CarryTransform
		if !IsValid(model) || !transform || self.CarryFrame != FrameNumber() then return end
		model:SetModelScale(owner:GetModelScale() * carryScale, 0)
		model:SetPos(transform:GetTranslation())
		model:SetAngles(BoneAngles(transform))
		model:SetupBones()
		model:DrawModel()
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if CLIENT then return end

	local owner = self:GetOwner()
	if !IsValid(owner) || !owner:Alive() then return end
	Cloud.Robbery.StartMapVaultDrill(owner, self, owner:GetEyeTrace())
end

Crafting.RegisterRecipe("weapon_heavy_drill", {
	["bronze_ore"] = 8,
	["silver_ore"] = 6,
	["gold_ore"] = 4,
	["platinum_ore"] = 3,
}, "Heavy Vault Drill", "Deploys a large drill to open the map's bank vault.", "weapon_heavy_drill", "weapon_heavy_drill", "models/dannio/cloudgaming/drillentity.mdl", "Tools")

