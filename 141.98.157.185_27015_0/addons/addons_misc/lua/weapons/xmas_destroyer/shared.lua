-- oink.industries
-- lua source: addons/addons_misc/lua/weapons/xmas_destroyer/shared.lua
SWEP.PrintName = "X-mas Destroyer"
SWEP.Author = "LaNN9k"
SWEP.Instructions = "Spas-12"
SWEP.Category = "Pixel gun 3D"
SWEP.Base = "weapon_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.HoldType = "shotgun"
SWEP.ViewModelFOV = 70.35175879397
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_shotgun.mdl"
SWEP.WorldModel = "models/weapons/w_shotgun.mdl"

SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 2
SWEP.SlotPos = 2
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = 2
SWEP.Primary.DefaultClip = 2
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "buckshot"
SWEP.Primary.Delay = 0.28
SWEP.Primary.Damage = 35
SWEP.Primary.Pellets = 9
SWEP.Primary.Cone = 0.15
SWEP.Primary.KickUp = 3
SWEP.Primary.KickDown = 5
SWEP.Primary.KickHorizontal = 5

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local SHOOT_SOUND = Sound("weapons/xmas_destroyer/x-mas_destroyer_shoot.wav")
local SHELL_SOUND = Sound("weapons/xmas_destroyer/pg_shotg_rel.wav")
local RELOAD_START = 0.5
local SHELL_TIME = 0.5
local RELOAD_FINISH = 0.5
local BREAK_DISTANCE = 250

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Reloading")
	self:NetworkVar("Float", 0, "NextShell")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	if self:GetReloading() then
		if self:Clip1() < 1 then return end
		self:SetReloading(false)
	end
	if !self:CanPrimaryAttack() then return end

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:ShootBullet(self:RollDamage(), self.Primary.Pellets, self.Primary.Cone)
	self:Kick()
	self:EmitSound(SHOOT_SOUND)
	self:TakePrimaryAmmo(1)
	self:BreakDoor()
end

function SWEP:RollDamage()
	local multiplier = GetConVar("M9KDamageMultiplier")
	return self.Primary.Damage * (multiplier && multiplier:GetFloat() || 1) * math.Rand(0.85, 1.3) * 1.2
end

function SWEP:Kick()
	local owner = self:GetOwner()
	local down, up, side = self.Primary.KickDown, self.Primary.KickUp, self.Primary.KickHorizontal
	owner:ViewPunch(Angle(util.SharedRandom("xmas_punch_p", -down, -up), util.SharedRandom("xmas_punch_y", -side, side), 0))

	if CLIENT && IsFirstTimePredicted() then
		local eyes = owner:EyeAngles()
		eyes.pitch = eyes.pitch + util.SharedRandom("xmas_kick_p", -down, -up) / 3
		eyes.yaw = eyes.yaw + util.SharedRandom("xmas_kick_y", -side, side) / 3
		owner:SetEyeAngles(eyes)
	end
end

function SWEP:BreakDoor()
	if CLIENT then return end

	local owner = self:GetOwner()
	local trace = owner:GetEyeTrace()
	if trace.HitPos:DistToSqr(owner:GetShootPos()) >= BREAK_DISTANCE * BREAK_DISTANCE then return end

	local m9k = weapons.GetStored("bobs_gun_base")
	if m9k && m9k.BreakDoor then m9k.BreakDoor(self, trace) end
end

function SWEP:SecondaryAttack()
end

function SWEP:HasShellsToLoad()
	return self:Clip1() < self.Primary.ClipSize && self:GetOwner():GetAmmoCount(self.Primary.Ammo) > 0
end

function SWEP:Reload()
	if self:GetReloading() || !self:HasShellsToLoad() then return end

	self:SetReloading(true)
	self:SetNextShell(CurTime() + RELOAD_START)
	self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_START)
	self:GetOwner():SetAnimation(PLAYER_RELOAD)
end

function SWEP:LoadShell()
	self:SetClip1(self:Clip1() + 1)
	self:GetOwner():RemoveAmmo(1, self.Primary.Ammo)
	self:SendWeaponAnim(ACT_VM_RELOAD)
	self:EmitSound(SHELL_SOUND)
	self:SetNextShell(CurTime() + SHELL_TIME)
end

function SWEP:FinishReload()
	self:SetReloading(false)
	self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_FINISH)
	self:SetNextPrimaryFire(CurTime() + RELOAD_FINISH)
end

function SWEP:Think()
	if !self:GetReloading() || self:GetNextShell() > CurTime() then return end

	if self:HasShellsToLoad() then
		self:LoadShell()
	else
		self:FinishReload()
	end
end

function SWEP:Holster()
	self:SetReloading(false)
	if CLIENT then self:ResetViewModelBones() end
	return true
end

function SWEP:OnRemove()
	if CLIENT then
		self:ResetViewModelBones()
		self:RemoveProps()
	end
end

function SWEP:ShouldDropOnDie()
	return false
end

if SERVER then return end

local MODEL = "models/xmas_destoyer/x-mas_destroyer.mdl"
local ICON = "pg3d/sprites/xmas_destroyer_icon_wep"
local HIDDEN_GUN = Vector(0.009, 0.009, 0.009)
local NORMAL_SCALE = Vector(1, 1, 1)
local VIEW = {bone = "ValveBiped.Gun", pos = Vector(-0.519, 0.8, -2.597), ang = Angle(87.662, -1.17, -92.338), size = Vector(0.949, 0.949, 0.949)}
local WORLD = {bone = "ValveBiped.Bip01_R_Hand", pos = Vector(12.987, 1.557, -3.636), ang = Angle(-12.858, 0, 180), size = Vector(0.85, 0.85, 0.85)}

SWEP.WepSelectIcon = surface.GetTextureID(ICON)
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
killicon.Add("xmas_destroyer", ICON, Color(255, 255, 255))

local function BoneMatrix(ent, name)
	local bone = ent:LookupBone(name)
	return bone && ent:GetBoneMatrix(bone)
end

local function DrawProp(prop, matrix, element)
	local pos, ang = matrix:GetTranslation(), matrix:GetAngles()
	prop:SetPos(pos + ang:Forward() * element.pos.x + ang:Right() * element.pos.y + ang:Up() * element.pos.z)
	ang:RotateAroundAxis(ang:Up(), element.ang.y)
	ang:RotateAroundAxis(ang:Right(), element.ang.p)
	ang:RotateAroundAxis(ang:Forward(), element.ang.r)
	prop:SetAngles(ang)

	local scale = Matrix()
	scale:Scale(element.size)
	prop:EnableMatrix("RenderMultiply", scale)
	prop:DrawModel()
end

function SWEP:Prop(key)
	if IsValid(self[key]) then return self[key] end
	if !file.Exists(MODEL, "GAME") then return end

	local prop = ClientsideModel(MODEL, RENDER_GROUP_VIEW_MODEL_OPAQUE)
	if !IsValid(prop) then return end

	prop:SetPos(self:GetPos())
	prop:SetAngles(self:GetAngles())
	prop:SetParent(self)
	prop:SetNoDraw(true)
	self[key] = prop
	return prop
end

function SWEP:RemoveProps()
	for _, key in ipairs({"ViewProp", "WorldProp"}) do
		if IsValid(self[key]) then self[key]:Remove() end
		self[key] = nil
	end
end

local function UnderGun(vm, bone, gun)
	while bone >= 0 do
		if bone == gun then return true end
		bone = vm:GetBoneParent(bone)
	end
	return false
end

local function HideStockGun(vm)
	local gun = vm:LookupBone(VIEW.bone)
	if !gun then return end

	for bone = 0, vm:GetBoneCount() - 1 do
		local scale = UnderGun(vm, bone, gun) && HIDDEN_GUN || NORMAL_SCALE
		if vm:GetManipulateBoneScale(bone) != scale then
			vm:ManipulateBoneScale(bone, scale)
		end
	end
end

function SWEP:ResetViewModelBones()
	local owner = self:GetOwner()
	local vm = IsValid(owner) && owner:IsPlayer() && owner:GetViewModel()
	if !IsValid(vm) then return end

	for bone = 0, vm:GetBoneCount() - 1 do
		vm:ManipulateBoneScale(bone, NORMAL_SCALE)
		vm:ManipulateBoneAngles(bone, angle_zero)
		vm:ManipulateBonePosition(bone, vector_origin)
	end
end

function SWEP:ViewModelDrawn(vm)
	local matrix = BoneMatrix(vm, VIEW.bone)
	local prop = matrix && self:Prop("ViewProp")
	if !prop then return end

	HideStockGun(vm)
	DrawProp(prop, matrix, VIEW)
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	local matrix = BoneMatrix(IsValid(owner) && owner || self, WORLD.bone)
	local prop = matrix && self:Prop("WorldProp")
	if prop then
		DrawProp(prop, matrix, WORLD)
	else
		self:DrawModel()
	end
end

