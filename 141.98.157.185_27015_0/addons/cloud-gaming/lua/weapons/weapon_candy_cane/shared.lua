-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_candy_cane/shared.lua
SWEP.Base = "weapon_lightsaber"
SWEP.Gun = "weapon_candy_cane"

SWEP.PrintName = "Candy Cane"
SWEP.Category = "Christmas"
SWEP.Spawnable = true
SWEP.WorldModel = "models/cg/candy_cane/candy_cane.mdl"
SWEP.Offset = {
	Pos = {Forward = 3.43, Right = 1.68, Up = 5.57},
	Ang = {Up = 0.53, Right = -6.95, Forward = -175.62},
}

local LEAP_FORWARD = 2.6
local LEAP_UP = 2.9
local LEAP_REGEN_TIME = 42

function SWEP:LeapOwner()
	local owner = self:GetOwner()
	if CLIENT || !IsValid(owner) || !owner:IsOnGround() || self:GetPower() < 100 then return end

	self:SetPower(0)
	local power = owner:GetJumpPower()
	owner:SetVelocity(owner:GetAimVector() * (power * LEAP_FORWARD) + Vector(0, 0, power * LEAP_UP))
	self:CallOnClient("ForceJumpAnim", "")
	owner:EmitSound("npc/antlion_guard/foot_heavy1.wav")

	local time = hook.Run("Cloud.MagicSwordRegen", owner, LEAP_REGEN_TIME) || LEAP_REGEN_TIME
	timer.Simple(time, function()
		if !IsValid(self) then return end

		self:SetPower(100)
		local holder = self:GetOwner()
		if IsValid(holder) then holder:EmitSound("HL1/fvox/power_restored.wav") end
	end)
end

if SERVER then return end

local CANE = "models/cg/candy_cane/candy_cane.mdl"
local HIDDEN = Vector(0.001, 0.001, 0.001)

local function Mount(bone, pos, ang)
	local matrix = Matrix()
	matrix:SetTranslation(pos)
	matrix:SetAngles(ang)
	return {bone = bone, matrix = matrix}
end

local VIEW = Mount("handle", Vector(0.14, -2.7, -0.03), Angle(0, 1.47, -90))
local WORLD = Mount("ValveBiped.Bip01_R_Hand", Vector(3.43, -1.68, 5.57), Angle(6.95, 0.53, -175.62))

function SWEP:Cane(key)
	if IsValid(self[key]) then return self[key] end
	if !util.IsValidModel(CANE) then return end

	local prop = ClientsideModel(CANE, RENDER_GROUP_VIEW_MODEL_OPAQUE)
	if !IsValid(prop) then return end

	prop:SetNoDraw(true)
	self[key] = prop
	return prop
end

local function DrawCane(prop, ent, mount)
	local bone = ent:LookupBone(mount.bone)
	local matrix = bone && ent:GetBoneMatrix(bone)
	if !matrix then return false end

	matrix = matrix * mount.matrix
	prop:SetPos(matrix:GetTranslation())
	prop:SetAngles(matrix:GetAngles())
	prop:DrawModel()
	return true
end

function SWEP:PreDrawViewModel(vm)
	local bone = vm:LookupBone(VIEW.bone)
	if bone && self:Cane("ViewCane") && vm:GetManipulateBoneScale(bone) != HIDDEN then
		vm:ManipulateBoneScale(bone, HIDDEN)
	end
end

function SWEP:ViewModelDrawn(vm)
	local prop = self:Cane("ViewCane")
	if prop then DrawCane(prop, vm, VIEW) end
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	local prop = IsValid(owner) && self:Cane("WorldCane")
	if !prop || !DrawCane(prop, owner, WORLD) then
		self:DrawModel()
	end
end

function SWEP:OnRemove()
	for _, key in ipairs({"ViewCane", "WorldCane"}) do
		if IsValid(self[key]) then self[key]:Remove() end
		self[key] = nil
	end

	local owner = self:GetOwner()
	local vm = IsValid(owner) && owner:IsPlayer() && owner:GetViewModel()
	if IsValid(vm) then self:ResetBonePositions(vm) end
end

