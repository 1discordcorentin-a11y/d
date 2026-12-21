-- oink.industries
-- lua source: lua/weapons/weapon_slovar.lua
AddCSLuaFile()

SWEP.PrintName="Словарь"
SWEP.Instructions="ЛКМ: Ударить\nПКМ: БЛЯТЬ!\nR: Ну теперь он точно мертв"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModel="models/weapons/cstrike/c_knife_t.mdl"
SWEP.WorldModel="models/weapons/w_crowbar.mdl"
SWEP.ViewModelFOV=60
SWEP.UseHands=false

SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:Initialize()
self:SetHoldType("melee")
end

function SWEP:PrimaryAttack()
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
self:SetNextPrimaryFire(CurTime()+1)

local owner=self:GetOwner()
local shootpos=owner:GetShootPos()

owner:LagCompensation(true)

local trace=util.TraceLine({
start=shootpos,
endpos=shootpos+owner:GetAimVector()*96,
filter=owner
})

owner:LagCompensation(false)

if trace.Hit then
















 self:EmitSound("weapons/flesusr/udar6.wav")
else
 self:EmitSound("weapons/cbar_miss1.wav")
end

 owner:SetAnimation(PLAYER_ATTACK1)
end

function SWEP:SecondaryAttack()
self:EmitSound("weapons/flesusr/blyat6.wav")
self:SetNextSecondaryFire(CurTime()+2)
end

function SWEP:Reload()
if self:GetNextSecondaryFire()<=CurTime()then
 self:EmitSound("weapons/flesusr/mertv6.wav")
self:SetNextSecondaryFire(CurTime()+2)
end
end

 do
 function SWEP:PreDrawViewModel()
render.SetBlend(0)
end

 function SWEP:ViewModelDrawn(viewmodel,flags)
render.SetBlend(1)

if!IsValid(self.VBookModel)then
 local book=ClientsideModel("models/slovar/slovar.mdl")
book:SetNoDraw(true)
book:SetParent(self)
self.VBookModel=book
 end

 local bone=viewmodel:LookupBone("ValveBiped.Bip01_R_Hand")
if!bone then return end

 local matrix=viewmodel:GetBoneMatrix(bone)
if!matrix then return end

 local pos=matrix:GetTranslation()
local ang=matrix:GetAngles()
ang:RotateAroundAxis(ang:Up(),180)
ang:RotateAroundAxis(ang:Right(),180)
ang:RotateAroundAxis(ang:Forward(),-50)

local book=self.VBookModel
 book:SetPos(pos)
book:SetAngles(ang)
book:DrawModel(flags)
end

 function SWEP:DrawWorldModel(flags)
if!IsValid(self.WBookModel)then
 local book=ClientsideModel("models/slovar/slovar.mdl")
book:SetNoDraw(true)
book:SetParent(self)
self.WBookModel=book
 end

 local owner=self:GetOwner()
local bone_ent=owner:IsValid()&&owner||self

 local bone=bone_ent:LookupBone("ValveBiped.Bip01_R_Hand")
if!bone then return end

 local matrix=bone_ent:GetBoneMatrix(bone)
if!matrix then return end

 local pos=matrix:GetTranslation()
local ang=matrix:GetAngles()
pos:Add(ang:Forward()*5)
pos:Add(ang:Right()*2)

local book=self.WBookModel
 book:SetPos(pos)
book:SetAngles(ang)
book:DrawModel(flags)
end

 function SWEP:OnRemove()
if IsValid(self.VBookModel)then
 self.VBookModel:Remove()
end

 if IsValid(self.WBookModel)then
 self.WBookModel:Remove()
end
 end

 function SWEP:Holster()
self:OnRemove()
end
end
