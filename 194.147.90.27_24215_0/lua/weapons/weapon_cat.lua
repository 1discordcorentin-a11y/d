-- oink.industries
-- lua source: lua/weapons/weapon_cat.lua
AddCSLuaFile()

SWEP.PrintName="Максвелл"
SWEP.Instructions="Это же кот, глупышка :)"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModel="models/weapons/cstrike/c_pist_elite.mdl"
SWEP.WorldModel="models/weapons/w_c4.mdl"
SWEP.ViewModelFOV=70
SWEP.UseHands=true

SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:Initialize()
self:SetHoldType("duel")
end

function SWEP:SetupDataTables()
self:NetworkVar("Float",0,"NextPurring")
end

function SWEP:PrimaryAttack()
self:EmitSound("maxwell/meow/meow".. math.random(1,3).. ".ogg")
self:SetNextPrimaryFire(CurTime()+1)
self:SetNextSecondaryFire(CurTime()+1)
end

function SWEP:SecondaryAttack()
self:EmitSound("maxwell/meow/meow".. math.random(1,3).. ".ogg")
self:SetNextPrimaryFire(CurTime()+1)
self:SetNextSecondaryFire(CurTime()+1)
end

function SWEP:Think()
if self:GetNextPurring()<=CurTime()then
 local owner=self:GetOwner()
owner:SetHealth(math.min(owner:Health()+3,owner:GetMaxHealth()))

self:SetNextPurring(CurTime()+8)
self:EmitSound("maxwell/purr.ogg")
end
end

 do
 function SWEP:PreDrawViewModel()
render.SetBlend(0)
end

 function SWEP:ViewModelDrawn(viewmodel,flags)
render.SetBlend(1)

local left_arm=viewmodel:LookupBone("ValveBiped.Bip01_L_UpperArm")

if left_arm then
 if viewmodel:GetManipulateBonePosition(left_arm)==vector_origin then
 viewmodel:ManipulateBonePosition(left_arm,Vector(-1.2,-0.7,0))
end
 end

 local right_arm=viewmodel:LookupBone("ValveBiped.Bip01_R_UpperArm")

if right_arm then
 if viewmodel:GetManipulateBonePosition(right_arm)==vector_origin then
 viewmodel:ManipulateBonePosition(right_arm,Vector(-3.4,-1.3,0.5))
end
 end

 local left_hand=viewmodel:LookupBone("ValveBiped.Bip01_L_Hand")

if left_hand then
 if viewmodel:GetManipulateBoneAngles(left_hand)==angle_zero then
 viewmodel:ManipulateBoneAngles(left_hand,Angle(0,0,-80))
end
 end

 local right_hand=viewmodel:LookupBone("ValveBiped.Bip01_R_Hand")

if right_hand then
 if viewmodel:GetManipulateBoneAngles(right_hand)==angle_zero then
 viewmodel:ManipulateBoneAngles(right_hand,Angle(0,0,71))
end

 if!IsValid(self.VCatModel)then
 local cat=ClientsideModel("models/dingus/dingus.mdl")
cat:SetNoDraw(true)
cat:SetParent(self)

local matrix=Matrix()
matrix:Scale(Vector(0.5,0.5,0.5))
cat:EnableMatrix("RenderMultiply",matrix)

self.VCatModel=cat
 end

 local matrix=viewmodel:GetBoneMatrix(right_hand)
if!matrix then return end

 local pos=matrix:GetTranslation()
local ang=matrix:GetAngles()
pos:Add(ang:Forward()*2)
pos:Add(ang:Up()*4.5)

ang:RotateAroundAxis(ang:Up(),-180)
ang:RotateAroundAxis(ang:Right(),16)
ang:RotateAroundAxis(ang:Forward(),-105)

local cat=self.VCatModel
 cat:SetPos(pos)
cat:SetAngles(ang)
cat:DrawModel(flags)
end
 end

 function SWEP:DrawWorldModel(flags)
if!IsValid(self.WCatModel)then
 local cat=ClientsideModel("models/dingus/dingus.mdl")
cat:SetNoDraw(true)
cat:SetParent(self)

local matrix=Matrix()
matrix:Scale(Vector(0.824,0.824,0.824))
cat:EnableMatrix("RenderMultiply",matrix)

self.WCatModel=cat
 end

 local owner=self:GetOwner()
local bone_ent=owner:IsValid()&&owner||self

 local bone=bone_ent:LookupBone("ValveBiped.Bip01_R_Hand")
if!bone then return end

 local matrix=bone_ent:GetBoneMatrix(bone)
if!matrix then return end

 local pos=matrix:GetTranslation()
local ang=matrix:GetAngles()
pos:Add(ang:Forward()*-0.6)
pos:Add(ang:Right()*8.8)
pos:Add(ang:Up()*1.7)

ang:RotateAroundAxis(ang:Right(),-180)
local cat=self.WCatModel

 cat:SetPos(pos)
cat:SetAngles(ang)
cat:DrawModel(flags)
end

 function SWEP:OnRemove()
if IsValid(self.VCatModel)then
 self.VCatModel:Remove()
end

 if IsValid(self.WCatModel)then
 self.WCatModel:Remove()
end

 local owner=self:GetOwner()

if owner:IsValid()then
 local viewmodel=owner:GetViewModel()

if viewmodel:IsValid()then
 for i=0,viewmodel:GetBoneCount()do
 viewmodel:ManipulateBoneAngles(i,angle_zero)
viewmodel:ManipulateBonePosition(i,vector_origin)
end
 end
 end
 end

 function SWEP:Holster()
self:OnRemove()
end
end
