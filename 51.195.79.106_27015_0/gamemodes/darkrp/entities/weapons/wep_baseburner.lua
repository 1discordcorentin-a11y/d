-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/wep_baseburner.lua
if SERVER then AddCSLuaFile() end

SWEP.PrintName = "Baseburner"
SWEP.Category = "Blue (Weapons)"
SWEP.Spawnable = true
SWEP.AdminOnly = true
-- The arms rig supplies the grip; the visible payload is shared by both views.
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/Combine_Helicopter/helicopter_bomb01.mdl"
SWEP.UseHands = true
SWEP.DrawAmmo = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("fist")
end

function SWEP:Deploy()
	local vm = self:GetOwner():GetViewModel()
	if IsValid(vm) then vm:SendViewModelMatchingSequence(vm:LookupSequence("fists_idle_01")) end
	return true
end

function SWEP:SecondaryAttack() end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + .3)
	if CLIENT then return end

	local pl = self:GetOwner()
	if not IsValid(pl) or not pl:IsPlayer() then return end

	local start = pl:GetShootPos()
	local tr = util.TraceLine({
		start = start,
		endpos = start + pl:GetAimVector() * 80,
		filter = pl,
		mask = MASK_SOLID
	})
	local prop = tr.Entity

	if not tr.Hit or tr.StartSolid or not IsValid(prop) or prop:GetClass() ~= "prop_physics" then return end

	local burner = ents.Create("baseburner")
	if not IsValid(burner) then return end

	local ang = tr.HitNormal:Angle()
	ang:RotateAroundAxis(ang:Right(), -90)
	burner:SetAngles(ang)
	burner:SetPos(tr.HitPos)
	burner:SetCreator(pl)
	burner.mountProp = prop
	burner:Spawn()
	-- local mins = burner:GetModelBounds()
	-- burner:SetPos(tr.HitPos - tr.HitNormal * mins.z)
	-- burner:SetParent(prop)
	pl:SetAnimation(PLAYER_ATTACK1)
	self:Remove()
end

if not CLIENT then return end

local function drawCarried(self, rig, ang)
	local left = rig:LookupBone("ValveBiped.Bip01_L_Finger2") or rig:LookupBone("ValveBiped.Bip01_L_Hand")
	local right = rig:LookupBone("ValveBiped.Bip01_R_Finger2") or rig:LookupBone("ValveBiped.Bip01_R_Hand")
	local lMatrix = left and rig:GetBoneMatrix(left)
	local rMatrix = right and rig:GetBoneMatrix(right)
	if not lMatrix or not rMatrix then return end

	local model = self.carriedModel

	if not IsValid(model) then
		model = ClientsideModel(self.WorldModel)
		if not IsValid(model) then return end
		model:SetNoDraw(true)
		model:SetModelScale(.4, 0)
		self.carriedModel = model
	end

	model:SetPos((lMatrix:GetTranslation() + rMatrix:GetTranslation()) * .5)
	ang.p = ang.p + 90
	model:SetAngles(ang)
	model:SetupBones()
	model:DrawModel()
end

function SWEP:GetViewModelPosition(pos, ang)
	return pos - ang:Up() * 6, ang
end

function SWEP:ViewModelDrawn(vm)
	drawCarried(self, vm, vm:GetAngles())
end

function SWEP:DrawWorldModel()
	local pl = self:GetOwner()
	if not IsValid(pl) then self:DrawModel() return end
	drawCarried(self, pl, pl:GetAngles())
end

function SWEP:OnRemove()
	if IsValid(self.carriedModel) then self.carriedModel:Remove() end
	self.carriedModel = nil
end

