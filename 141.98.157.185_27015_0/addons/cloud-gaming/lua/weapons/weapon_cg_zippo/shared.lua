-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_cg_zippo/shared.lua
SWEP.PrintName = "Zippo"
SWEP.Author = "Cloud"
SWEP.Category = "Cloud"
SWEP.Instructions = "Hold left click on a ritual candle to light it."
SWEP.Spawnable = false
SWEP.AdminSpawnable = true
SWEP.Slot = 1
SWEP.SlotPos = 10
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.RenderGroup = RENDERGROUP_BOTH

SWEP.ViewModel = "models/cg/zippo/v_zippo.mdl"
SWEP.WorldModel = "models/cg/zippo/w_zippo.mdl"
SWEP.ViewModelFOV = 70
SWEP.UseHands = false
SWEP.HoldType = "pistol"
SWEP.BlockDrop = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.FlameDelay = 0.35
SWEP.Reach = 80
SWEP.OpenSound = "cg/zippo/open.wav"
SWEP.CloseSound = "cg/zippo/close.wav"
SWEP.GripPos = Vector(4.56, -1.56, -0.61)
SWEP.GripAng = Angle(4.7, -0.1, 171.3)
SWEP.FlameOffset = Vector(-0.15, 0, 2)

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Reaching")
	self:NetworkVar("Float", 0, "Ready")
	self:NetworkVar("Float", 1, "NextIdle")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PlaySequence(name)
	local owner = self:GetOwner()
	local vm = IsValid(owner) && owner:GetViewModel()
	if !IsValid(vm) then return end

	local sequence = vm:LookupSequence(name)
	if sequence < 0 then return end

	vm:SendViewModelMatchingSequence(sequence)
	vm:SetPlaybackRate(1)
	self:SetNextIdle(CurTime() + vm:SequenceDuration(sequence))
end

function SWEP:Deploy()
	self:SetReaching(false)
	self:SetReady(CurTime() + self.FlameDelay)
	self:PlaySequence("Draw")

	if SERVER then
		self:EmitSound(self.OpenSound, 60)
	end

	return true
end

function SWEP:Holster()
	self:SetReaching(false)

	if SERVER then
		self:EmitSound(self.CloseSound, 60)
	else
		self:StopFlame()
	end

	return true
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
	local owner = self:GetOwner()
	if !IsValid(owner) then return end

	local reaching = owner:KeyDown(IN_ATTACK) && CurTime() >= self:GetReady()

	if reaching ~= self:GetReaching() then
		self:SetReaching(reaching)
		self:PlaySequence(reaching && "Reach_out_Start" || "Reach_out_End")
	elseif self:GetNextIdle() > 0 && CurTime() >= self:GetNextIdle() then
		self:PlaySequence(reaching && "Reach_out_Idle" || "Idle")
	end

	if SERVER then
		self:KindleThink(owner, reaching)
	end
end

