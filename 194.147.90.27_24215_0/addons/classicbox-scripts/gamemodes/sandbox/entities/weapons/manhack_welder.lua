-- oink.industries
-- lua source: addons/classicbox-scripts/gamemodes/sandbox/entities/weapons/manhack_welder.lua
SWEP.Instructions="Shoot a prop to attach a Manhack.\nRight click to attach a rollermine."
SWEP.Author="Facepunch"

SWEP.Spawnable=true
SWEP.AdminOnly=true

SWEP.ViewModel="models/weapons/c_pistol.mdl"
SWEP.WorldModel="models/weapons/w_pistol.mdl"

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="none"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"

SWEP.Weight=5
SWEP.AutoSwitchTo=false
SWEP.AutoSwitchFrom=false

SWEP.PrintName="#manhack_welder"
SWEP.Slot=3
SWEP.SlotPos=1
SWEP.DrawAmmo=false
SWEP.UseHands=true

function SWEP:FireEnemy(manhack)
local owner=self:GetOwner()
local trace=owner:GetEyeTrace()

self:EmitSound("Metal.SawbladeStick")
self:ShootEffects()

if IsFirstTimePredicted()then
 local effectdata=EffectData()
effectdata:SetOrigin(trace.HitPos)
effectdata:SetNormal(trace.HitNormal)
effectdata:SetMagnitude(8)
effectdata:SetScale(1)
effectdata:SetRadius(16)
util.Effect("Sparks",effectdata)
end

 if!owner:IsPlayer()||!owner:CheckLimit("npcs")then return end
 do return end






























end

function SWEP:PrimaryAttack()
self:FireEnemy(true)
end

function SWEP:SecondaryAttack()
self:FireEnemy(false)
end

function SWEP:ShouldDropOnDie()
return false
end

function SWEP:Reload()

end
