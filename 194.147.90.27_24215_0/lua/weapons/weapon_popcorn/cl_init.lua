-- oink.industries
-- lua source: lua/weapons/weapon_popcorn/cl_init.lua
include("shared.lua")

SWEP.PrintName="Попкорн"
SWEP.Instructions="ЛКМ: Съесть попкорн\nПКМ: Бросить ведро"
SWEP.Slot=1
SWEP.DrawAmmo=false
SWEP.DrawCrosshair=false
SWEP.Category="Предметы из магазина"

local local_vector=Vector(20,-10,-15)
local kernel_vector=Vector(0,0,-200)

function SWEP:GetViewModelPosition(pos,ang)
return LocalToWorld(local_vector,angle_zero,pos,ang)
end

net.Receive("popcorn_eat",function()
local ply=net.ReadPlayer()
if!ply:IsValid()then return end

 local pos

 if ply==GetViewEntity()then
 pos=gui.ScreenToVector(ScrW()*0.5,ScrH()*0.75)
pos:Mul(10)
pos:Add(ply:GetShootPos())
else
 local eyespos=ply:GetAttachment(ply:LookupAttachment("eyes"))

if eyespos then
 pos=eyespos.Pos
 else
 pos=ply:EyePos()
end
 end

 local forward=ply:GetAimVector()
local emitter=ParticleEmitter(vector_origin)
emitter:SetPos(pos)

for i=1,net.ReadUInt(5)do
 local particle=emitter:Add("particle/popcorn-kernel",pos)

if particle then
 local velocity=forward+VectorRand()
velocity:Normalize()
velocity:Mul(math.Rand(0,40))

particle:SetVelocity(velocity)
particle:SetGravity(kernel_vector)
particle:SetDieTime(math.Rand(5,10))
particle:SetStartSize(1)
particle:SetEndSize(0)
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetCollide(true)
particle:SetBounce(0.25)
particle:SetRoll(math.Rand(-3,3))
particle:SetRollDelta(math.Rand(-12,12))
end
 end

 emitter:Finish()
end)
