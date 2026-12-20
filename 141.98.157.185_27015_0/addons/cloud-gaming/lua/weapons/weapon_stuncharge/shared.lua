-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_stuncharge/shared.lua
SWEP.PrintName = "Stun Charge"
SWEP.Author = "CG"
SWEP.Category = "Government"
SWEP.Slot = 4
SWEP.SlotPos = 12
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
SWEP.Weight = 2
SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 70
SWEP.ViewModel = "models/weapons/2_c4.mdl"
SWEP.WorldModel = "models/weapons/3_c4.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "slam"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "PlantedCount")
end

function SWEP:Initialize()
	self:SetHoldType("slam")
	self.PlantedCharges = {}
end

function SWEP:UpdateViewModel()
	if CLIENT then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	if owner:GetActiveWeapon() ~= self then return end

	local vm = owner:GetViewModel()
	if not IsValid(vm) then return end

	local wantDetonator = self:GetPlantedCount() > 0 or self:Clip1() <= 0
	local target = wantDetonator and "models/weapons/c_slam.mdl" or self.ViewModel
	if vm:GetModel() ~= target then
		vm:SetModel(target)
	end
end

function SWEP:Deploy()
	self:UpdateViewModel()
	return true
end

function SWEP:GetPlantTrace()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local tr = util.TraceLine({
		start = owner:EyePos(),
		endpos = owner:EyePos() + owner:GetAimVector() * 100,
		filter = owner
	})

	if not tr.Hit then return end

	local door = tr.Entity
	if not IsValid(door) then return end
	if not (door:isDoor() or door:GetClass() == "prop_door_rotating" or door:GetClass() == "func_door" or door:GetClass() == "func_door_rotating") then return end

	return tr, door
end

local function PlantTransform(tr)
	local normalAng = tr.HitNormal:Angle()
	local ang = Angle(normalAng.p, normalAng.y, normalAng.r)
	ang:RotateAroundAxis(normalAng:Forward(), -180)
	ang:RotateAroundAxis(normalAng:Right(), 90)
	return tr.HitPos, ang
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)

	if CLIENT then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local detonated = false
	for _, charge in ipairs(self.PlantedCharges or {}) do
		if IsValid(charge) then
			charge:Detonate()
			detonated = true
		end
	end
	self.PlantedCharges = {}
	self:SetPlantedCount(0)
	self:UpdateViewModel()

	if not detonated then
		owner:EmitSound("weapons/pistol/pistol_empty.wav")
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)

	if CLIENT then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if not GAMEMODE.CivilProtection or not GAMEMODE.CivilProtection[owner:Team()] then
		DarkRP.NotifyWithID(owner, "Only government officials can plant stun charges.", "CP")
		return
	end

	if self:Clip1() <= 0 then
		owner:EmitSound("weapons/pistol/pistol_empty.wav")
		return
	end

	local tr, door = self:GetPlantTrace()
	if not door then
		DarkRP.NotifyWithID(owner, "You must place this on a door.", "CP")
		return
	end

	for _, ch in ipairs(door:GetChildren()) do
		if IsValid(ch) and ch:GetClass() == "ent_stun_charge" then
			DarkRP.NotifyWithID(owner, "This door already has a stun charge.", "CP")
			return
		end
	end

	local charge = ents.Create("ent_stun_charge")
	if not IsValid(charge) then return end

	local pos, ang = PlantTransform(tr)
	charge:SetPos(pos)
	charge:SetAngles(ang)
	charge:SetOwner(owner)
	charge.Placer = owner
	charge.TargetDoor = door
	charge:Spawn()
	charge:SetParent(door)

	self.PlantedCharges = self.PlantedCharges or {}
	table.insert(self.PlantedCharges, charge)
	self:SetPlantedCount(self:GetPlantedCount() + 1)

	self:TakePrimaryAmmo(1)
	self:UpdateViewModel()
	owner:EmitSound("weapons/2pr0d_c4/c4_switchon.mp3")
end

function SWEP:OnRemove()
	if CLIENT then
		self:RemoveClientModels()
		return
	end

	for _, charge in ipairs(self.PlantedCharges or {}) do
		if IsValid(charge) then
			charge:Remove()
		end
	end
	self.PlantedCharges = {}
end

if SERVER then
	function SWEP:Think()
		if (self.NextPrune or 0) > CurTime() then return end
		self.NextPrune = CurTime() + 0.5

		if not self.PlantedCharges or #self.PlantedCharges == 0 then return end

		local valid = {}
		for _, charge in ipairs(self.PlantedCharges) do
			if IsValid(charge) then
				table.insert(valid, charge)
			end
		end

		if #valid ~= #self.PlantedCharges then
			self.PlantedCharges = valid
			self:SetPlantedCount(#valid)
			self:UpdateViewModel()
		end
	end
end

if CLIENT then
	local ghostColor = Color(140, 200, 255, 180)
	local hintColor = Color(150, 150, 150)

	SWEP.DetonatorModel = "models/minic23/csgo/breach_charge_detonator.mdl"
	SWEP.DetonatorVMPos = Vector(3, -2, 0)
	SWEP.DetonatorVMAng = Angle(180, 230, 0)

	local function ShowsDetonator(self)
		return self:GetPlantedCount() > 0 or self:Clip1() <= 0
	end

	function SWEP:RemoveClientModels()
		for _, m in ipairs({self.GhostModel, self.DetonatorVM, self.DetonatorWM}) do
			if IsValid(m) then m:Remove() end
		end
		self.GhostModel = nil
		self.DetonatorVM = nil
		self.DetonatorWM = nil

		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end
		local vm = owner:GetViewModel()
		if not IsValid(vm) or not vm:GetBoneCount() then return end
		for i = 0, vm:GetBoneCount() - 1 do
			vm:ManipulateBonePosition(i, vector_origin)
		end
	end

	function SWEP:Holster()
		self:RemoveClientModels()
		return true
	end

	function SWEP:PreDrawViewModel(vm, wep, ply)
		if not ShowsDetonator(self) then return end
		if not IsValid(vm) then return true end

		if vm:GetModel() ~= "models/weapons/c_slam.mdl" then return true end

		for _, name in ipairs({"Slam_base", "Detonator", "ValveBiped.Bip01_L_Clavicle"}) do
			local bone = vm:LookupBone(name)
			if bone then
				vm:ManipulateBonePosition(bone, Vector(0, -100, 0))
			end
		end

		if not IsValid(self.DetonatorVM) then
			self.DetonatorVM = ClientsideModel(self.DetonatorModel, RENDERGROUP_VIEWMODEL)
			if not IsValid(self.DetonatorVM) then return end
			self.DetonatorVM:SetNoDraw(true)
			self.DetonatorVM:SetBodygroup(0, 1)
			self.DetonatorVM:SetModelScale(1.6, 0)
		end

		local rhand = vm:LookupBone("ValveBiped.Bip01_R_Hand")
		local matrix = rhand and vm:GetBoneMatrix(rhand)
		if not matrix then return end

		local pos, ang = LocalToWorld(self.DetonatorVMPos, self.DetonatorVMAng, matrix:GetTranslation(), matrix:GetAngles())
		self.DetonatorVM:SetPos(pos)
		self.DetonatorVM:SetAngles(ang)
		self.DetonatorVM:SetupBones()
		self.DetonatorVM:DrawModel()
	end

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()
		if not IsValid(owner) or not ShowsDetonator(self) then
			self:DrawModel()
			return
		end

		if not IsValid(self.DetonatorWM) then
			self.DetonatorWM = ClientsideModel(self.DetonatorModel)
			if not IsValid(self.DetonatorWM) then
				self:DrawModel()
				return
			end
			self.DetonatorWM:SetNoDraw(true)
			self.DetonatorWM:SetBodygroup(0, 1)
			self.DetonatorWM:SetModelScale(1.6, 0)
		end

		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local matrix = bone and owner:GetBoneMatrix(bone)
		if not matrix then
			self:DrawModel()
			return
		end

		local pos, ang = LocalToWorld(Vector(2, -2, 0), Angle(200, 200, -4), matrix:GetTranslation(), matrix:GetAngles())
		self.DetonatorWM:SetPos(pos)
		self.DetonatorWM:SetAngles(ang)
		self.DetonatorWM:SetupBones()
		self.DetonatorWM:DrawModel()
	end

	function SWEP:Think()
		if self:GetOwner() ~= LocalPlayer() then return end

		local tr, door = self:GetPlantTrace()

		if not door or self:Clip1() <= 0 then
			if IsValid(self.GhostModel) then
				self.GhostModel:SetNoDraw(true)
			end
			return
		end

		if not IsValid(self.GhostModel) then
			self.GhostModel = ClientsideModel("models/weapons/2_c4_planted.mdl")
			if not IsValid(self.GhostModel) then return end
			self.GhostModel:SetModelScale(0.5, 0)
			self.GhostModel:SetMaterial("models/wireframe")
			self.GhostModel:SetRenderMode(RENDERMODE_TRANSALPHA)
			self.GhostModel:SetColor(ghostColor)
		end

		local pos, ang = PlantTransform(tr)
		self.GhostModel:SetNoDraw(false)
		self.GhostModel:SetPos(pos)
		self.GhostModel:SetAngles(ang)
	end

	function SWEP:DrawHUD()
		local text = "RMB: Plant on door | LMB: Detonate"
		local count = self:GetPlantedCount()
		if count > 0 then
			text = text .. " (" .. count .. " armed)"
		end
		draw.SimpleText(text, "DermaDefault", ScrW() / 2, ScrH() - 20, hintColor, TEXT_ALIGN_CENTER)
	end
end

