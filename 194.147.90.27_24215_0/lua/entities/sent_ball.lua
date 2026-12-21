-- oink.industries
-- lua source: lua/entities/sent_ball.lua

AddCSLuaFile()

DEFINE_BASECLASS("base_anim")

ENT.PrintName="#sent_ball"
ENT.Author="Garry Newman"
ENT.Information="An edible bouncy ball. Press USE on the bouncy ball to eat it."
ENT.Category="#spawnmenu.category.fun_games"

ENT.Editable=true
ENT.Spawnable=true
ENT.AdminOnly=false
ENT.RenderGroup=RENDERGROUP_TRANSLUCENT

ENT.MinSize=4
ENT.MaxSize=128

function ENT:SetupDataTables()

self:NetworkVar("Float",0,"BallSize",{KeyName="ballsize",Edit={type="Float",min=self.MinSize,max=self.MaxSize,order=1}})
self:NetworkVar("Vector",0,"BallColor",{KeyName="ballcolor",Edit={type="VectorColor",order=2}})





end







function ENT:SpawnFunction(ply,tr,ClassName)

local size=math.random(16,48)
local SpawnPos=tr.HitPos+tr.HitNormal*size


 local oobTr=util.TraceLine({
start=tr.HitPos,
endpos=SpawnPos,
mask=MASK_SOLID_BRUSHONLY
})

if oobTr.Hit then
 SpawnPos=oobTr.HitPos+oobTr.HitNormal*(tr.HitPos:Distance(oobTr.HitPos)/ 2)
end

 local ent=ents.Create(ClassName)
if!IsValid(ent)then return end

 ent:SetPos(SpawnPos)
ent:SetBallSize(size)
ent:Spawn()
ent:Activate()

return ent

end

function ENT:Initialize()


do return end




















end

function ENT:RebuildPhysics(value)



self.ConstraintSystem=nil

 local size=math.Clamp(value||self:GetBallSize(),self.MinSize,self.MaxSize)/ 2.1
 self:PhysicsInitSphere(size,"metal_bouncy")
self:SetCollisionBounds(Vector(-size,-size,-size),Vector(size,size,size))

self:PhysWake()

end



















local BounceSound=Sound("garrysmod/balloon_pop_cute.wav")

function ENT:PhysicsCollide(data,physobj)


if data.Speed>60&&data.DeltaTime>0.2 then

 local pitch=32+128 - math.Clamp(self:GetBallSize(),self.MinSize,self.MaxSize)
sound.Play(BounceSound,self:GetPos(),75,math.random(pitch - 10,pitch+10),math.Clamp(data.Speed/ 150,0,1))

end


 local LastSpeed=math.max(data.OurOldVelocity:Length(),data.Speed)
local NewVelocity=physobj:GetVelocity()
NewVelocity:Normalize()

LastSpeed=math.max(NewVelocity:Length(),LastSpeed)

local TargetVelocity=NewVelocity*LastSpeed*0.9

 physobj:SetVelocity(TargetVelocity)

end

function ENT:OnTakeDamage(dmginfo)


self:TakePhysicsDamage(dmginfo)

end

function ENT:Use(activator,caller)

self:Remove()

if activator:IsPlayer()then


 local health=activator:Health()
activator:SetHealth(health+5)
activator:SendLua("achievements.EatBall()")

end

end



local matBall=Material("sprites/sent_ball")

function ENT:Draw()

render.SetMaterial(matBall)

local pos=self:GetPos()
local lcolor=render.ComputeLighting(pos,Vector(0,0,1))
local c=self:GetBallColor()

lcolor.x=c.r*(math.Clamp(lcolor.x,0,1)+0.5)*255
 lcolor.y=c.g*(math.Clamp(lcolor.y,0,1)+0.5)*255
 lcolor.z=c.b*(math.Clamp(lcolor.z,0,1)+0.5)*255

 local size=math.Clamp(self:GetBallSize(),self.MinSize,self.MaxSize)
render.DrawSprite(pos,size,size,Color(lcolor.x,lcolor.y,lcolor.z,255))

end
