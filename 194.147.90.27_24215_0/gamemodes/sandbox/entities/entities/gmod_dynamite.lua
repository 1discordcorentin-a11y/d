-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/gmod_dynamite.lua

AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.PrintName="Dynamite"
ENT.Editable=true

function ENT:SetupDataTables()

self:NetworkVar("Bool",0,"ShouldRemove",{KeyName="sr",Edit={type="Boolean",order=1,title="#tool.dynamite.remove"}})
self:NetworkVar("Float",0,"Damage",{KeyName="force",Edit={type="Float",order=2,min=0,max=500,title="#tool.dynamite.damage"}})
self:NetworkVar("Float",1,"Delay",{KeyName="delay",Edit={type="Float",order=3,min=0,max=10,title="#tool.dynamite.delay"}})

end

function ENT:Initialize()







end

function ENT:Setup(damage)

self:SetDamage(damage)

end




























function ENT:GetOverlayText()

local txt=string.format("%s %g\n%s %g",
language.GetPhrase("#tool.dynamite.damage"),math.Clamp(self:GetDamage(),0,1500),
language.GetPhrase("#tool.dynamite.delay"),self:GetDelay())

if game.SinglePlayer()then return txt end

 return txt .. "\n(".. self:GetPlayerName().. ")"

end

function ENT:OnTakeDamage(dmginfo)

local inflictor=dmginfo:GetInflictor()
if IsValid(inflictor)&&inflictor:GetClass()=="gmod_dynamite"then return end

 self:TakePhysicsDamage(dmginfo)

end




function ENT:Explode(delayOverride,ply)

if!IsValid(self)then return end

 if!IsValid(ply)then ply=self end

 local delay=delayOverride||self:GetDelay()


if delay>3600 then delay=3600 end

 if delay==0 then

 local radius=300

 util.BlastDamage(self,ply,self:GetPos(),radius,math.Clamp(self:GetDamage(),0,1500))

local effectdata=EffectData()
effectdata:SetOrigin(self:GetPos())
util.Effect("Explosion",effectdata,true,true)

if self:GetShouldRemove()then self:Remove()return end
 if self:GetMaxHealth()>0&&self:Health()<=0 then self:SetHealth(self:GetMaxHealth())end

 else


 table.insert(self.QueuedExplosions,{when=CurTime()+delay,player=ply})
self:NextThink(CurTime())

end

end
