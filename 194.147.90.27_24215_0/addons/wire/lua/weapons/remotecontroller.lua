-- oink.industries
-- lua source: addons/wire/lua/weapons/remotecontroller.lua
AddCSLuaFile()

SWEP.Author="Divran"
SWEP.Contact=""
SWEP.Purpose="Remote control for Pod Controllers in Wiremod."
SWEP.Instructions="Left click on a Pod Controller to link up, and use to start controlling."
SWEP.Category="Wiremod"
SWEP.IconOverride="entities/weapon_pistol.png"

SWEP.PrintName="Remote Control"
SWEP.Slot=0
SWEP.SlotPos=4
SWEP.DrawAmmo=false

SWEP.Weight=1
SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="none"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"

SWEP.UseHands=true
SWEP.ViewModel="models/weapons/c_pistol.mdl"
SWEP.WorldModel="models/weapons/w_pistol.mdl"

function SWEP:PrimaryAttack()
local ply=self:GetOwner()
local trace=ply:GetEyeTrace()
local ent=trace.Entity

 if IsValid(ent)&&ent:GetClass()=="gmod_wire_pod"then





 do
 self:EmitSound("buttons/bell1.wav")
end
 else
 self:EmitSound("buttons/button16.wav",100,50)
end
end

function SWEP:SecondaryAttack()end

 do return end
