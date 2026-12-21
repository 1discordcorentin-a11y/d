-- oink.industries
-- lua source: lua/weapons/weapon_flycrowbar.lua
AddCSLuaFile()

SWEP.PrintName="Вороновка"
SWEP.Instructions="ЛКМ: Ударить\nПКМ: Лететь"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModel="models/weapons/c_crowbar.mdl"
SWEP.WorldModel="models/weapons/w_crowbar.mdl"
SWEP.ViewModelFOV=60
SWEP.UseHands=true

SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=true
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:Initialize()
self:SetHoldType("melee")
end

function SWEP:SetupDataTables()
self:NetworkVar("Int",0,"CrowEnergy")
self:NetworkVar("Float",0,"CrowRegenerationTime")




end

function SWEP:PrimaryAttack()
local owner=self:GetOwner()
local shootpos=owner:GetShootPos()

owner:LagCompensation(true)

local trace=util.TraceLine({
start=shootpos,
endpos=shootpos+owner:GetAimVector()*96,
filter=owner
})

owner:LagCompensation(false)
owner:SetAnimation(PLAYER_ATTACK1)

if trace.Hit then
 local ent=trace.Entity

 if IsFirstTimePredicted()then
 local effect=EffectData()
effect:SetEntity(ent)
effect:SetOrigin(trace.HitPos)
effect:SetStart(trace.StartPos)
effect:SetSurfaceProp(trace.SurfaceProps)
effect:SetHitBox(trace.HitBox)
effect:SetDamageType(DMG_CLUB)
util.Effect("Impact",effect,false)
end













 self:EmitSound("npc/crow/pain".. math.random(1,2).. ".wav")
self:SendWeaponAnim(ACT_VM_HITCENTER)
else
 self:EmitSound("Weapon_Crowbar.Single")
self:SendWeaponAnim(ACT_VM_MISSCENTER)
end

 self:SetNextPrimaryFire(CurTime()+0.4)
end

function SWEP:Think()
local owner=self:GetOwner()

if self.CrowSound then
 if self:GetCrowEnergy()<=0 then
 self.CrowSound:Stop()
self.CrowSound=nil
 self:EmitSound("npc/crow/hop2.wav")
elseif!owner:KeyDown(IN_ATTACK2)then
 self.CrowSound:Stop()
self.CrowSound=nil
 end
 end







end

function SWEP:SecondaryAttack()
if self:GetCrowEnergy()<=0 then return end
 local owner=self:GetOwner()

if!owner:IsOnGround()&&owner:WaterLevel()<=1 then
 if owner:KeyDown(IN_FORWARD)then
 owner:SetVelocity(owner:GetAimVector()*10+Vector(0,0,owner:KeyDown(IN_JUMP)&&60||50))
elseif owner:KeyDown(IN_JUMP)then
 owner:SetVelocity(Vector(0,0,60))
else
 owner:SetVelocity(Vector(0,0,50))
end
 end

 if!self.CrowSound then
 self.CrowSound=CreateSound(self,"npc/crow/flap2.wav")
self.CrowSound:Play()
end

 self:SetCrowEnergy(self:GetCrowEnergy()- 1)
self:SetNextSecondaryFire(CurTime()+0.1)
end

function SWEP:OnRemove()
do
 if IsValid(self.VCrowModel)then
 self.VCrowModel:Remove()
self.VCrowModel=nil
 end

 if IsValid(self.WCrowModel)then
 self.WCrowModel:Remove()
self.WCrowModel=nil
 end
 end

 if self.CrowSound then
 self.CrowSound:Stop()
self.CrowSound=nil
 end
end

 do
 function SWEP:ViewModelDrawn(viewmodel)
if!IsValid(self.VCrowModel)then
 local crow=ClientsideModel("models/crow.mdl")
crow:SetNoDraw(true)
crow:SetParent(self)

local matrix=Matrix()
matrix:Scale(Vector(1.4,1.4,1.65))
crow:EnableMatrix("RenderMultiply",matrix)

self.VCrowModel=crow
 end

 local bone=viewmodel:LookupBone("ValveBiped.Bip01_R_Hand")
if!bone then return end

 local matrix=viewmodel:GetBoneMatrix(bone)
if!matrix then return end

 local owner=self:GetOwner()
local pos=matrix:GetTranslation()
local ang=matrix:GetAngles()

if owner:KeyDown(IN_ATTACK2)&&self:GetCrowEnergy()>0 then
 pos:Add(ang:Forward()*7.8)
pos:Add(ang:Right()*2)
pos:Add(ang:Up()*-7.4)
else
 pos:Add(ang:Forward()*7.8)
pos:Add(ang:Right()*1.6)
pos:Add(ang:Up()*-7.9)
end

 ang:RotateAroundAxis(ang:Forward(),180)
local crow=self.VCrowModel

 if owner:KeyDown(IN_ATTACK2)then
 if self:GetCrowEnergy()>0 then
 crow:SetSequence(0)
crow:SetCycle(CurTime()*0.8)
else
 crow:SetSequence(7)
crow:SetCycle(CurTime()*1)
end
 else
 crow:SetSequence(1)
crow:SetCycle(CurTime()*0.2)
end

 crow:SetPos(pos)
crow:SetAngles(ang)
crow:DrawModel(flags)
end

 function SWEP:DrawWorldModel(flags)
if!IsValid(self.WCrowModel)then
 local crow=ClientsideModel("models/crow.mdl")
crow:SetNoDraw(true)
crow:SetParent(self)

local matrix=Matrix()
matrix:Scale(Vector(1.4,1.4,1.4))
crow:EnableMatrix("RenderMultiply",matrix)

self.WCrowModel=crow
 end

 self:DrawModel(flags)

local owner=self:GetOwner()
local bone_ent=owner:IsValid()&&owner||self

 local bone=bone_ent:LookupBone("ValveBiped.Bip01_R_Hand")
if!bone then return end

 local matrix=bone_ent:GetBoneMatrix(bone)
if!matrix then return end

 local pos=matrix:GetTranslation()
local ang=matrix:GetAngles()
pos:Add(ang:Forward()*6.4)
pos:Add(ang:Right()*2.5)
pos:Add(ang:Up()*-17.7)

ang:RotateAroundAxis(ang:Forward(),180)
local crow=self.WCrowModel

 if owner:IsValid()&&owner:KeyDown(IN_ATTACK2)then
 if self:GetCrowEnergy()>0 then
 crow:SetSequence(0)
crow:SetCycle(CurTime()*0.8)
else
 crow:SetSequence(7)
crow:SetCycle(CurTime()*1)
end
 else
 crow:SetSequence(1)
crow:SetCycle(CurTime()*0.2)
end

 crow:SetPos(pos)
crow:SetAngles(ang)
crow:DrawModel(flags)
end

 function SWEP:Holster()
self:OnRemove()
end
end
