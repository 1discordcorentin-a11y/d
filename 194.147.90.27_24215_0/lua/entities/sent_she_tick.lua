-- oink.industries
-- lua source: lua/entities/sent_she_tick.lua
AddCSLuaFile()

ENT.PrintName="#sent_she_tick"
ENT.Category="#spawnmenu.category.fun_games"
ENT.Author="LemonCola3424"
ENT.Spawnable=true
ENT.Base="base_gmodentity"
ENT.RenderGroup=RENDERGROUP_OPAQUE
ENT.XDE_NextUse=0
ENT.XDE_First=false
ENT.XDE_Parts={}
ENT.XDE_Nums={0,0,0,0,0,0,0,0,0}
ENT.XDE_Result=0









function ENT:SpawnFunction(ply,tr,ClassName)
if!ply:CheckLimit("minigames")then
 return
 end

 if!tr.Hit then return end
 local ent=ents.Create(ClassName)
ply:AddCount("minigames",ent)
ent:SetPos(tr.HitPos)
ent:SetAngles(Angle(0,ply:EyeAngles().yaw,0))
ent:Spawn()
ent:Activate()
return ent
end
function ENT:Initialize()
do return end



























end
function ENT:RefreshData()
self.XDE_NextUse=0
 self.XDE_First=false
 self.XDE_Parts={}
self.XDE_Nums={0,0,0,0,0,0,0,0,0}
self.XDE_Result=0
 self:SetColor(Color(255,255,255))
end
function ENT:OnDuplicated()self:RefreshData()end
function ENT:OnRestore()end
function ENT:Use(act)
if self.XDE_NextUse>CurTime()||!IsValid(act)||!act:IsPlayer()||self.XDE_Result>0 then return end
 self.XDE_NextUse=CurTime()+0.05
 for k,v in pairs(self.XDE_Parts)do if IsValid(v)&&v.XDE_Delta>CurTime()then return end end
 local tot=0 for k,v in pairs(self.XDE_Nums)do tot=tot+v end if tot==0 then return end
 for k,v in pairs(self.XDE_Parts)do
 if!IsValid(v)then continue end
 v.XDE_Delta=CurTime()+0.4
 v.XDE_Last=v:GetXDE_NM()
v:SetXDE_NM(0)
v:SetColor(Color(255,255,255))
self.XDE_Nums[ v.XDE_ID]=0
 end
 self.XDE_NextUse=CurTime()+0.5
 self.XDE_First=false
 self:EmitSound("DoorSound.DefaultLocked")
end
function ENT:Think()

















return true
end
function ENT:CheckResult()
if self.XDE_Result>CurTime()then return 0 end
 local i1,i2,i3,i4,i5,i6,i7,i8,i9=self.XDE_Nums[ 1],self.XDE_Nums[ 2],self.XDE_Nums[ 3],
self.XDE_Nums[ 4],self.XDE_Nums[ 5],self.XDE_Nums[ 6],self.XDE_Nums[ 7],self.XDE_Nums[ 8],self.XDE_Nums[ 9]
if i1==i2&&i2==i3&&i3!=0 then
 local col=i1==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 1])then self.XDE_Parts[ 1]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 2])then self.XDE_Parts[ 2]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 3])then self.XDE_Parts[ 3]:SetColor(col)end
 return i1
 elseif i4==i5&&i5==i6&&i4!=0 then
 local col=i4==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 4])then self.XDE_Parts[ 4]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 5])then self.XDE_Parts[ 5]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 6])then self.XDE_Parts[ 6]:SetColor(col)end
 return i4
 elseif i7==i8&&i8==i9&&i7!=0 then
 local col=i7==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 7])then self.XDE_Parts[ 7]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 8])then self.XDE_Parts[ 8]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 9])then self.XDE_Parts[ 9]:SetColor(col)end
 return i7
 elseif i1==i4&&i4==i7&&i1!=0 then
 local col=i1==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 1])then self.XDE_Parts[ 1]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 4])then self.XDE_Parts[ 4]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 7])then self.XDE_Parts[ 7]:SetColor(col)end
 return i1
 elseif i2==i5&&i5==i8&&i2!=0 then
 local col=i2==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 2])then self.XDE_Parts[ 2]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 5])then self.XDE_Parts[ 5]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 8])then self.XDE_Parts[ 8]:SetColor(col)end
 return i2
 elseif i3==i6&&i6==i9&&i3!=0 then
 local col=i3==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 3])then self.XDE_Parts[ 3]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 6])then self.XDE_Parts[ 6]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 9])then self.XDE_Parts[ 9]:SetColor(col)end
 return i3
 elseif i1==i5&&i5==i9&&i1!=0 then
 local col=i1==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 1])then self.XDE_Parts[ 1]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 5])then self.XDE_Parts[ 5]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 9])then self.XDE_Parts[ 9]:SetColor(col)end
 return i1
 elseif i3==i5&&i5==i7&&i3!=0 then
 local col=i3==1&&Color(128,128,255)||Color(255,128,128)
if IsValid(self.XDE_Parts[ 3])then self.XDE_Parts[ 3]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 5])then self.XDE_Parts[ 5]:SetColor(col)end
 if IsValid(self.XDE_Parts[ 7])then self.XDE_Parts[ 7]:SetColor(col)end
 return i3
 elseif i1>0&&i2>0&&i3>0&&i4>0&&i5>0&&i6>0&&i7>0&&i8>0&&i9>0 then
 for k,v in pairs(self.XDE_Parts)do if IsValid(v)then v:SetColor(Color(255,255,0))end end
 return -1
 end
 return 0
end
function ENT:OnTakeDamage(dmg)self:TakePhysicsDamage(dmg)end
function ENT:PhysicsCollide(dat,phy)
if dat.Speed>=60&&dat.DeltaTime>0.2 then
 self:EmitSound(dat.Speed>=300&&"Wood.ImpactHard"||"Wood.ImpactSoft")
end
end
 do
 function ENT:Draw()self:DrawModel()end
end

if true then
 local angs={150,30,270}
local cols={Color(255,255,255),Color(0,0,255),Color(255,0,0)}
local SENT={}
SENT.PrintName="Tick-tack-toe"
SENT.Base="base_gmodentity"
SENT.Spawnable=false
 SENT.RenderGroup=RENDERGROUP_OPAQUE
 SENT.XDE_ID=0
 SENT.XDE_Delta=0
 SENT.XDE_Last=0
 SENT.XDE_Own=nil
 function SENT:SetupDataTables()
self:NetworkVar("Int",0,"XDE_NM")
end
 function SENT:Initialize()
do return end








 end
 function SENT:Use(act)
if!IsValid(act)||!act:IsPlayer()||!IsValid(self.XDE_Own)||self.XDE_Own.XDE_NextUse>CurTime()
||self:GetXDE_NM()>0||self.XDE_Own.XDE_Result>0 then return end
 self.XDE_Delta=CurTime()+0.4
 self.XDE_Last=self:GetXDE_NM()
self:SetXDE_NM(self.XDE_Own.XDE_First&&2||1)
self.XDE_Own.XDE_First=!self.XDE_Own.XDE_First

 if self.XDE_Own.XDE_First then
 self.XDE_Own.XDE_FirstPlayer=act
 else
 self.XDE_Own.XDE_SecondPlayer=act
 end

 self.XDE_Own.XDE_NextUse=CurTime()+0.5
 self.XDE_Own.XDE_Nums[ self.XDE_ID]=self:GetXDE_NM()
self:EmitSound("DoorSound.DefaultMove")
local res=self.XDE_Own:CheckResult()
if res!=0 then
 if res!=-1 then
 local first_player=self.XDE_Own.XDE_FirstPlayer
 local second_player=self.XDE_Own.XDE_SecondPlayer

 if IsValid(first_player)&&IsValid(second_player)&&first_player!=second_player then
 if res==1 then
 first_player:AddBadgeProgress("thunderstorm_of_crosses",1)
else
 second_player:AddBadgeProgress("thunderstorm_of_crosses",1)
end
 end
 end

 self.XDE_Own.XDE_Result=CurTime()+1.5
 self:EmitSound("Buttons.snd3")
end
 end
 function SENT:Think()





do
 if self:BeingLookedAtByLocalPlayer()then
 local col=cols[ self:GetXDE_NM()+1]
halo.Add({self},col&&col||Color(0,0,0),2,2,2)
end
 self:NextThink(CurTime()+0.1)
end
 return true
 end
 scripted_ents.Register(SENT,"sent_she_tack")
end
