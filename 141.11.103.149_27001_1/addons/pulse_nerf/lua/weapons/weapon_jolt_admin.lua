-- oink.industries
-- lua source: addons/pulse_nerf/lua/weapons/weapon_jolt_admin.lua
SWEP.PrintName = "Admin Nerf Jolt"
SWEP.Author = "GoldBrick"
SWEP.Instructions = "Primary Attack to shoot. Reload to spin."
SWEP.Category = "GoldBrick's SWEPs"

SWEP.Slot = 2
SWEP.SlotPos = 2
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo = false

SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_nerf_jolt.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/w_nerf_jolt.mdl"
SWEP.HoldType = "pistol"

SWEP.Primary.Ammo = "Pistol"
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = true

SWEP.Secondary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false

SWEP.FireUnderwater = false

cleanup.Register("Dart")

local ShootSound = Sound("goldbrick/jolt.wav")

function SWEP:Deploy()
    self:PlayIdleAnimation(0.5)
    return true
end

function SWEP:PlayIdleAnimation(delay)
    delay = delay or 1

    timer.Create("SWEPIdleAnim_" .. self:EntIndex(), delay, 1, function()
        if not IsValid(self) or not IsValid(self.Owner) then return end
        local vm = self.Owner:GetViewModel()
        if not IsValid(vm) then return end

        local idle = vm:LookupSequence("idle")
        if idle and idle ~= -1 then
            vm:SendViewModelMatchingSequence(idle)
        end
    end)
end

function SWEP:PrimaryAttack()
	if self.Owner:WaterLevel() == 3 then
		self:SetNextPrimaryFire(CurTime() + 0.15)
		return
	end

    self.Weapon:SetNextPrimaryFire(CurTime()+0.1)
    self:ShootProp()
    self.Owner:ViewPunch(Angle(math.random(-0.1, 0.1), math.random(-0.1, 0.1), 0))

end

function SWEP:ShootProp()

	if ( !self:CanPrimaryAttack() ) then return end
	
	local bullet = {}

	self:EmitSound(ShootSound)

	self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)

	if (CLIENT) then return end

	local Projectile = ents.Create("ent_dart")

	if (!IsValid(Projectile)) then return end

	Projectile:SetPos(self.Owner:EyePos()+(self.Owner:GetAimVector()*10)+(VectorRand()*4))
	Projectile:SetAngles(self.Owner:EyeAngles())
	Projectile:Spawn()

	local ProjectilePhysics = Projectile:GetPhysicsObject()

	if (!IsValid(ProjectilePhysics)) then Projectile:Remove() return end

	local Velocity = self.Owner:GetAimVector()

	Velocity = (Velocity * 15000000) + (VectorRand() * 8)
	
	timer.Simple(10, function()
		if IsValid(Projectile) then
			Projectile:Remove()
		end
	end)

local vm = self.Owner:GetViewModel()

if IsValid(vm) then
    local shootSeq = vm:LookupSequence("shoot") or vm:SelectWeightedSequence(ACT_VM_PRIMARYATTACK)
    local dur = vm:SequenceDuration(shootSeq) or 1
    self:PlayIdleAnimation(dur)
end


	ProjectilePhysics:ApplyForceCenter(Velocity)

end

function SWEP:Reload()
    if CLIENT then return end

    local vm = self.Owner:GetViewModel()
    if not IsValid(vm) then return end

    local seq = vm:LookupSequence("inspect")
    if seq and seq ~= -1 then
        vm:SendViewModelMatchingSequence(seq)
        vm:SetCycle(0)
        vm:SetPlaybackRate(1)


        local dur = vm:SequenceDuration(seq)
        self:PlayIdleAnimation(dur)
    end
end

