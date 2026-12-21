-- oink.industries
-- lua source: addons/gmod_keypads_fork/lua/weapons/keypad_cracker.lua


AddCSLuaFile()

local keypad_crack_time=CreateConVar("keypad_crack_time","30",{FCVAR_ARCHIVE},"Seconds for keypad cracker to crack keypad")

SWEP.PrintName="Keypad Cracker"
SWEP.Slot=4
SWEP.SlotPos=1
SWEP.DrawAmmo=false
SWEP.DrawCrosshair=true

SWEP.Author="Willox"
SWEP.Instructions="Left click to crack keypad"
SWEP.Contact=""
SWEP.Purpose=""

SWEP.ViewModelFOV=62
SWEP.ViewModelFlip=false
SWEP.ViewModel=Model("models/weapons/cstrike/c_c4.mdl")
SWEP.WorldModel=Model("models/weapons/w_c4.mdl")
SWEP.UseHands=true

SWEP.Spawnable=true
SWEP.AnimPrefix="python"

SWEP.Sound=Sound("weapons/deagle/deagle-1.wav")

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=0
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo=""

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo=""

SWEP.KeyCrackSound=Sound("buttons/blip2.wav")

SWEP.IdleStance="slam"

function SWEP:Initialize()
self:SetHoldType(self.IdleStance)









end

function SWEP:SetupDataTables()
self:NetworkVar("Int",0,"CrackTime")
end

function SWEP:PrimaryAttack()
self:SetNextPrimaryFire(CurTime()+0.4)



if self.IsCracking||!IsValid(self.Owner)then return end

 local tr=self.Owner:GetEyeTrace()
local ent=tr.Entity

 if IsValid(ent)&&tr.HitPos:Distance(self.Owner:GetShootPos())<=50&&(ent.IsKeypad||ent:GetClass()=="gmod_wire_keypad")then
 self.IsCracking=true
 self.StartCrack=CurTime()
self.EndCrack=CurTime()+self:GetCrackTime()

self:SetWeaponHoldType("pistol")














do
 self.Dots=self.Dots||""

local entindex=self:EntIndex()
timer.Create("KeyCrackDots: "..entindex,0.5,0,function()
if!IsValid(self)then
 timer.Destroy("KeyCrackDots: "..entindex)
else
 local len=string.len(self.Dots)
local dots={[0]=".",[1]="..",[2]="...",[3]=""}

self.Dots=dots[len]
end
 end)
end
 end
end

function SWEP:SecondaryAttack()

end

function SWEP:Holster()
self.IsCracking=false



 do
 timer.Destroy("KeyCrackDots: "..self:EntIndex())
end

 return true
end

function SWEP:Reload()
return true
end

function SWEP:Succeed()
self.IsCracking=false

 local tr=self.Owner:GetEyeTrace()
local ent=tr.Entity
 self:SetWeaponHoldType(self.IdleStance)




























do
 timer.Destroy("KeyCrackDots: "..self:EntIndex())
end
end

function SWEP:Fail()
self.IsCracking=false

 self:SetWeaponHoldType(self.IdleStance)








do
 timer.Destroy("KeyCrackDots: "..self:EntIndex())
end
end

function SWEP:Think()
if!self.StartCrack then
 self.StartCrack=0
 self.EndCrack=0
 end

 if self.IsCracking&&IsValid(self.Owner)then
 local tr=self.Owner:GetEyeTrace()

if!IsValid(tr.Entity)||tr.HitPos:Distance(self.Owner:GetShootPos())>50||!(tr.Entity.IsKeypad||tr.Entity:GetClass()=="gmod_wire_keypad")then
 self:Fail()
elseif self.EndCrack<=CurTime()then
 self:Succeed()
end
 else
 self.StartCrack=0
 self.EndCrack=0
 end

 self:NextThink(CurTime())
return true
end

 do
 SWEP.BoxColor=Color(10,10,10,100)

surface.CreateFont("KeypadCrack",{
font="Trebuchet",
size=18,
weight=600,
})

function SWEP:DrawHUD()
if self.IsCracking then
 if!self.StartCrack then
 self.StartCrack=CurTime()
self.EndCrack=CurTime()+self:GetCrackTime()
end

 local frac=math.Clamp((CurTime()- self.StartCrack)/(self.EndCrack - self.StartCrack),0,1)

local dots=self.Dots||""

local w,h=ScrW(),ScrH()

local x,y=(w/ 2)- 150,(h/ 2)- 25
 local w,h=300,50

 draw.RoundedBox(4,x,y,w,h,self.BoxColor)

surface.SetDrawColor(Color(255+(frac*-255),frac*255,40))
surface.DrawRect(x+5,y+5,frac*(w - 10),h - 10)

surface.SetFont("KeypadCrack")
local fontw,fonth=surface.GetTextSize("Cracking")
local fontx,fonty=(x+(w/ 2))-(fontw/ 2),(y+(h/ 2))-(fonth/ 2)

surface.SetTextPos(fontx+1,fonty+1)
surface.SetTextColor(color_black)
surface.DrawText("Cracking"..dots)

surface.SetTextPos(fontx,fonty)
surface.SetTextColor(color_white)
surface.DrawText("Cracking"..dots)
end
 end

 SWEP.DownAngle=Angle(-10,0,0)

SWEP.LowerPercent=1
 SWEP.SwayScale=0

 function SWEP:GetViewModelPosition(pos,ang)


if self.IsCracking then
 local delta=FrameTime()*3.5
 self.LowerPercent=math.Clamp(self.LowerPercent - delta,0,1)
else
 local delta=FrameTime()*5
 self.LowerPercent=math.Clamp(self.LowerPercent+delta,0,1)
end

 ang:RotateAroundAxis(ang:Forward(),self.DownAngle.p*self.LowerPercent)
ang:RotateAroundAxis(ang:Right(),self.DownAngle.p*self.LowerPercent)

return self.BaseClass.GetViewModelPosition(self,pos,ang)
end

 net.Receive("KeypadCracker_Hold",function()
local ent=net.ReadEntity()
local state=(net.ReadBit()==1)

if IsValid(ent)&&ent:IsWeapon()&&ent:GetClass():lower()=="keypad_cracker"&&!game.SinglePlayer()&&ent.SetWeaponHoldType then
 if!state then
 ent:SetWeaponHoldType(ent.IdleStance)
ent.IsCracking=false
 else
 ent:SetWeaponHoldType("pistol")
ent.IsCracking=true
 end
 end
 end)

net.Receive("KeypadCracker_Sparks",function()
local ent=net.ReadEntity()

if IsValid(ent)then
 local vPoint=ent:GetPos()
local effect=EffectData()
effect:SetStart(vPoint)
effect:SetOrigin(vPoint)
effect:SetEntity(ent)
effect:SetScale(2)
util.Effect("cball_bounce",effect)

ent:EmitSound("buttons/combine_button7.wav",100,100)
end
 end)
end
