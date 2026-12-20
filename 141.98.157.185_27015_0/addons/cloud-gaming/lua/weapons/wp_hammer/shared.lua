-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/wp_hammer/shared.lua

AddCSLuaFile( "shared.lua" )

SWEP.Contact 		= ""
SWEP.Author			= "roast"
SWEP.Instructions	= "Left click to hit the defense"

SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true
SWEP.ViewModelFOV 	= 70
SWEP.ViewModel			= "models/weapons/v_hammer.mdl"
SWEP.WorldModel			= "models/weapons/w_hammer.mdl"
SWEP.HoldType = "melee"


SWEP.FiresUnderwater = true
SWEP.Primary.Damage         = 50
SWEP.base					= "crowbar"
SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "none"
SWEP.Primary.Delay = 0.5


SWEP.Weight				= 5
SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false

SWEP.Category			= "Roast's SWEPs"
SWEP.PrintName			= "Hammer"
SWEP.Slot				= 1
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= true

function SWEP:SecondaryAttack()
	
end

function SWEP:ShouldDropOnDie()
	return false
end
 
function SWEP:Initialize()
    self:SetWeaponHoldType( "melee" )
end

local function ResetDoor(door, fakedoor)
	door:SetNotSolid(false)
	door:SetNoDraw(false)
	fakedoor:Remove()
end

function SWEP:SmashDoor(door)
    door:Fire("open", "", 0.1)
    door:Fire("unlock", "", 0.1)

    local pos = door:GetPos()
    local ang = door:GetAngles()
    local model = door:GetModel()
    local skin = door:GetSkin()

    door:SetNotSolid(true)
    door:SetNoDraw(true)

    local push =(self.Owner:GetPos()):Normalize()
    local ent = ents.Create("prop_physics")

    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent:SetModel(model)
    ent:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER) 
    
    if(skin) then
        ent:SetSkin(skin)
    end
    ent:Spawn()
    timer.Simple( 25 , function() ResetDoor(door, ent) end)
end

function SWEP:Hit(damage)
	local pos = self.Owner:GetShootPos()
	local ang = self.Owner:GetAimVector()
    local slash = {}
    slash.start = pos
    slash.endpos = pos + (ang * 52)
    slash.filter = self.Owner
    slash.mins = Vector(-15, -5, 0)
    slash.maxs = Vector(15, 5, 5)
    local slashtrace = util.TraceHull(slash)
    if slashtrace.Hit then
        local targ = slashtrace.Entity
        self.Weapon:EmitSound("weapons/hammer/impact1.wav")
        self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)
        if targ:GetClass() == "prop_door_rotating" and damage > 220 and (SERVER) then
            self:SmashDoor(targ)
        end
        if targ:GetClass() == "gold_bars" then
            paininfo = DamageInfo()
            paininfo:SetDamage(damage)
            paininfo:SetDamageType(DMG_SLASH)
            paininfo:SetAttacker(self.Owner)
            paininfo:SetInflictor(self.Weapon)
            if SERVER then targ:TakeDamageInfo(paininfo) end
        end
    else
        self.Weapon:EmitSound("weapons/hammer/swing1.wav")
        self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
    end
end

function SWEP:PrimaryAttack()
    self.Weapon:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
    self.Weapon:SetNextPrimaryFire(CurTime() + .75)

    if SERVER then
        self.Owner:SetAnimation(PLAYER_ATTACK1)
    end

    local trace = self.Owner:GetEyeTrace()

    self.Owner:DoAttackEvent()

    if !trace.Entity:IsPlayer() then
        local damage = math.random(150, 250)
        self:Hit(damage)
    end
end
 
function SWEP:Deploy()
    return true
end

function SWEP:Holster()
    return true
end
