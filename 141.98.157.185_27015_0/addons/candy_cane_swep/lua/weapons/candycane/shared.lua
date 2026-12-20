-- oink.industries
-- lua source: addons/candy_cane_swep/lua/weapons/candycane/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Category = "Christmas"
SWEP.PrintName = "Candy Cane"
SWEP.Author = "Roast"
SWEP.Purpose = "Left click to attack"
SWEP.IconLetter = ""
SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip = false
SWEP.AdminOnly = true
SWEP.ViewModel = Model("models/weapons/v_crowbar.mdl")
SWEP.CSMuzzleFlashes		= false	

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
	self:SetHoldType("melee")
end

function SWEP:Deploy()
	self.Weapon:SendWeaponAnim( ACT_VM_DRAW ) -- Play draw anim
    return true
end

if CLIENT then
    local wm = ClientsideModel( "models/griim/foodpack/candycane.mdl" )
    wm:SetNoDraw( true )
    function SWEP:DrawWorldModel()
		if !wm then return end
        local a = self.Owner:LookupBone( "ValveBiped.Bip01_R_Hand" )
        if not a then return end
        local m = self.Owner:GetBoneMatrix(a)
        if not m then return end
        local pos, ang = LocalToWorld( Vector(0, -2, 4), Angle(0,-90,-60), m:GetTranslation(), m:GetAngles() )
        wm:SetPos( pos )
        wm:SetAngles( ang )
        wm:SetupBones()
        wm:SetModelScale(2.5)
        wm:DrawModel()
    end

	function SWEP:PreDrawViewModel(vm)
        local a = vm:LookupBone("ValveBiped.HandControlRotParentR")
        local b = Matrix()
        b:SetScale(Vector(0,0,0))
        local m = vm:GetBoneMatrix(a)
		if !m then return end
        local pos, ang = LocalToWorld( Vector(0,-3.5,4), Angle(0,0,-55), m:GetTranslation(), m:GetAngles() )
        vm:SetBoneMatrix( a, b )
		vm:SetModel("models/griim/foodpack/candycane.mdl")
		vm:SetPos(pos)
		vm:SetModelScale(2)
		vm:SetAngles(ang)
	end
end

function SWEP:ShootEffects( muzzle, ejectionPort )
	return false
end

function SWEP:Holster()
    return true
end

function SWEP:OnRemove()
end

function SWEP:PrimaryAttack()
	if self.Owner:IsPlayer() then
		self.Owner:SetAnimation( PLAYER_ATTACK1 )
		self:SendWeaponAnim( ACT_VM_MISSCENTER )
		self.Weapon:SetNextPrimaryFire(CurTime()+ 0.5)
		if SERVER then self.Weapon:EmitSound("npc/vort/claw_swing"..math.random(1,2)..".wav") end
		self:PrimaryHit()
	end
end

function SWEP:SecondaryAttack()
	self.Owner:SetAnimation( PLAYER_START_AIMING  )
	self.Weapon:SetNextSecondaryFire(CurTime()+10)
	if SERVER then self.Weapon:EmitSound("vo/coast/odessa/female01/nlo_cheer02.wav") end
end

function SWEP:PrimaryHit()
	local trace = util.TraceLine( {
		start = self.Owner:GetShootPos(),
		endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 75,
		filter = self.Owner
	} )

	if ( !IsValid( trace.Entity ) ) then 
		trace = util.TraceHull( {
			start = self.Owner:GetShootPos(),
			endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 75,
			filter = self.Owner,
			mins = Vector( -10, -10, -8 ),
			maxs = Vector( 10, 10, 8 )
		} )
	end
	if ( trace.HitWorld ) then
		self.Weapon:EmitSound("physics/flesh/flesh_impact_bullet"..math.random(1,5)..".wav")
		self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)
	elseif (IsValid( trace.Entity )) then
		self.Weapon:EmitSound("physics/flesh/flesh_impact_bullet"..math.random(1,5)..".wav")
		if trace.Entity:IsPlayer() or trace.Entity:IsNPC() then
			local effectdata = EffectData()
			effectdata:SetOrigin(trace.HitPos)
			effectdata:SetEntity(ent)
			util.Effect( "BloodImpact", effectdata )
		end
		if SERVER and IsValid(trace.Entity) then
			if trace.Entity:GetClass() == "func_breakable_surf" then
				trace.Entity:Fire("Shatter")
			end
			trace.Entity:TakeDamage(25,self.Owner)
		end
		self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)
	else
		self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
		self.Weapon:EmitSound("weapons/iceaxe/iceaxe_swing1.wav")
	end
end

function SWEP:SecondaryAttack()
	self.Weapon:EmitSound("vo/coast/odessa/male01/nlo_cheer0"..math.random(1, 4)..".wav", 30)
	self.Weapon:SetNextSecondaryFire(CurTime()+ 3)
	
end

function SWEP:Reload()
end
