-- oink.industries
-- lua source: lua/entities/sent_she_rubic.lua









net.Receive("xdeshe_RotateRubic",function(len,ply)
local act,pos,shun=net.ReadString(),math.Round(net.ReadFloat()),net.ReadBool()
local ent=net.ReadEntity()
if!isstring(act)||(act!="UD"&&act!="FB"&&act!="LR")then return end
 if!isnumber(pos)||(pos!=-1&&pos!=0&&pos!=1)then return end
 if!IsValid(ent)||ent:GetClass()!="sent_she_rubic"then return end












 do
 if ent:IsDormant()then ent:RemoveParts()return end
 if act=="UD"then ent:MoveUD(ent:GetCubePos(),pos,shun)
elseif act=="FB"then ent:MoveFB(ent:GetCubePos(),pos,shun)
elseif act=="LR"then ent:MoveLR(ent:GetCubePos(),pos,shun)end
 end
end)

AddCSLuaFile()

ENT.PrintName="#sent_she_rubic"
ENT.Category="#spawnmenu.category.fun_games"
ENT.Author="LemonCola3424"
ENT.Spawnable=true
ENT.Base="base_gmodentity"
ENT.RenderGroup=RENDERGROUP_OPAQUE

ENT.XDE_Cooldown=0
ENT.XDE_CubeAng={}

function ENT:SetupDataTables()
self:NetworkVar("String",0,"XDE_Pos")
self:NetworkVar("String",1,"XDE_Ang")
self:NetworkVar("Bool",0,"XDE_Solved")
end

function ENT:SpawnFunction(ply,tr,ClassName)
if!ply:CheckLimit("minigames")then
 return
 end

 if!tr.Hit then return end
 local ent=ents.Create(ClassName)
ply:AddCount("minigames",ent)
ent:SetPos(tr.HitPos)
ent:SetAngles(Angle(0,ply:EyeAngles().yaw+180,0))
ent:Spawn()
ent:Activate()

return ent
end

function ENT:Initialize()
self.XDE_CubeAng={}

do
 self.XDE_CubeEnt={}
self.XDE_PartEnt={}
return
 end

















end

function ENT:RefreshData()
self.XDE_Cooldown=CurTime()+0.1
 self.XDE_CubeAng={}

local exp=string.Explode(" ",self:GetXDE_Ang())
for i=1,27 do
 if!isstring(exp[ i])then exp[ i]="0,0,0"end
 local angt=string.Explode(",",exp[ i])
if!istable(angt)||#angt!=3 then angt={0,0,0}end
 local ang=Angle(tonumber(angt[ 1])*90,tonumber(angt[ 2])*90,tonumber(angt[ 3])*90)
self.XDE_CubeAng[ i]=ang
 end
 self:SetXDE_Solved(false)
end






function ENT:OnRestore()end

function ENT:Use(act)
if act:KeyDown(IN_SPEED)then
 if!self:IsPlayerHolding()&&!constraint.FindConstraint(self,"Weld")&&self:GetPhysicsObject():IsMotionEnabled()then
 act:PickupObject(self)
self:SetPhysicsAttacker(act,600)
end
 end
end

function ENT:OnTakeDamage(dmg)
self:TakePhysicsDamage(dmg)
end

function ENT:PhysicsCollide(dat,phy)
if dat.Speed>=60&&dat.DeltaTime>0.25 then
 self:EmitSound(dat.Speed>300&&"weapon.ImpactHard"||"weapon.ImpactSoft")
end
end

local XDE_RenderDistSqr=512*512

function ENT:Think()
do
 if self:IsDormant()then self:RemoveParts()return end
 if EyePos():DistToSqr(self:GetPos())>XDE_RenderDistSqr then self:RemoveParts()return end

 self:NextThink(CurTime())
local ply=LocalPlayer()

local doAim=(self.XDE_NextAim||0)<=CurTime()
if doAim then self.XDE_NextAim=CurTime()+0.1 end

 if!doAim then
 elseif IsValid(ply)&&(ply:GetEyeTrace().Entity==self||self.XDE_AimHold!=nil)
&&ply:Alive()&&ply:GetUseEntity()==self
&&!ply:KeyDown(IN_ATTACK)&&!ply:KeyDown(IN_ATTACK2)&&self.XDE_ActAnim==nil
&&!ply:KeyDown(IN_SPEED)then
 local pos=self:WorldToLocal(ply:GetEyeTrace().HitPos)
local side=self:GetAimSide()

if side!=nil&&!self.XDE_AimHold then
 local px=math.Clamp(math.Round(pos.y/ 4),-1,1)
px=px==-0&&math.abs(px)||px
 local py=-math.Clamp(math.Round(pos.x/ 4),-1,1)
py=py==-0&&math.abs(py)||py
 local pz=math.Clamp(math.Round(pos.z/ 4),-1,1)
self.XDE_AimPos=Vector(px,py,pz)

if ply:KeyDown(IN_USE)then
 self.XDE_AimHold=pos
 self.XDE_AimSide=side
 end
 else
 if!ply:KeyDown(IN_USE)then
 if self.XDE_ActSelect!=nil then
 net.Start("xdeshe_RotateRubic")
net.WriteString(self.XDE_ActSelect[ 1])
net.WriteFloat(self.XDE_ActSelect[ 2])
net.WriteBool(self.XDE_ActSelect[ 3])
net.WriteEntity(self)
net.SendToServer()
end

 self.XDE_AimHold=nil
 self.XDE_AimSide=nil
 self.XDE_ActSelect=nil
 else
 local aim,side=self.XDE_AimPos,self.XDE_AimSide
 local dir=WorldToLocal(pos,Angle(),self.XDE_AimHold,Angle())
dir.x=math.Round(dir.x/3)
dir.y=math.Round(dir.y/3)
dir.z=math.Round(dir.z/3)

local dirs={
{Name="X",Dir=dir.x,Order=math.abs(dir.x)},
{Name="Y",Dir=dir.y,Order=math.abs(dir.y)},
{Name="Z",Dir=dir.z,Order=math.abs(dir.z)},
}

local action=nil
 for k,v in SortedPairsByMemberValue(dirs,"Order",true)do
 if v.Dir==0 then continue end

 if side==1 then
 if v.Name=="X"then continue end
 if v.Name=="Y"then action={"UD",aim.z,dir.y<0}break end
 if v.Name=="Z"then action={"LR",aim.x,dir.z<0}break end
 elseif side==2 then
 if v.Name=="X"then continue end
 if v.Name=="Y"then action={"UD",aim.z,dir.y>0}break end
 if v.Name=="Z"then action={"LR",aim.x,dir.z>0}break end
 elseif side==3 then
 if v.Name=="Y"then continue end
 if v.Name=="X"then action={"UD",aim.z,dir.x<0}break end
 if v.Name=="Z"then action={"FB",aim.y,dir.z>0}break end
 elseif side==4 then
 if v.Name=="Y"then continue end
 if v.Name=="X"then action={"UD",aim.z,dir.x>0}break end
 if v.Name=="Z"then action={"FB",aim.y,dir.z<0}break end
 elseif side==5 then
 if v.Name=="Z"then continue end
 if v.Name=="X"then action={"LR",aim.x,dir.x>0}break end
 if v.Name=="Y"then action={"FB",aim.y,dir.y>0}break end
 elseif side==6 then
 if v.Name=="Z"then continue end
 if v.Name=="X"then action={"LR",aim.x,dir.x<0}break end
 if v.Name=="Y"then action={"FB",aim.y,dir.y<0}break end
 end
 end

 self.XDE_ActSelect=action
 end
 end
 elseif self.XDE_AimPos then
 self.XDE_AimPos=nil
 self.XDE_AimHold=nil
 self.XDE_AimSide=nil
 self.XDE_ActSelect=nil
 end

 if self.XDE_ActAnim!=nil&&self:SetupParts()then
 local anim=self.XDE_ActAnim
 local act,base=anim[ 1],anim[ 4]
if!IsValid(base)then self.XDE_ActAnim=nil return true end
 local tim=1 -math.Clamp((anim[ 5]-CurTime())/0.2,0,1)
local shun=anim[ 3]&&-1||1
 local ang=Angle(anim[ 6].pitch,anim[ 6].yaw,anim[ 6].roll)

if act=="UD"then

 ang:RotateAroundAxis(Vector(0,0,1),90*shun*tim)
base:SetAngles(self:LocalToWorldAngles(ang))
elseif act=="LR"then

 ang:RotateAroundAxis(Vector(0,1,0),-90*shun*tim)
base:SetAngles(self:LocalToWorldAngles(ang))
elseif act=="FB"then

 ang:RotateAroundAxis(Vector(1,0,0),90*shun*tim)
base:SetAngles(self:LocalToWorldAngles(ang))
end

 if tim>=1 then
 for k,v in pairs(self.XDE_CubeEnt)do
 if!IsValid(v)then continue end
 v:SetParent(self)
end
 self.XDE_ActAnim=nil
 return true
 end
 end

 end

 return true
end

function ENT:GetCubePos()
do
 if!istable(self.XDE_CubePos)then
 local exp=string.Explode(",",self:GetXDE_Pos()||"")

self.XDE_CubePos={}

if#exp==27 then
 for i=1,27 do
 self.XDE_CubePos[i]=tonumber(exp[i])||i
 end
 else
 for i=1,27 do
 self.XDE_CubePos[i]=i
 end
 end
 end

 return self.XDE_CubePos









 end
end

function ENT:SetCubePos(tbl)
local res=tostring(table.IsEmpty(tbl)&&""||table.concat(tbl,","))
local rea=""
for i=1,27 do
 local ang=self.XDE_CubeAng[ i]||Angle()
rea=rea..math.Round(ang.pitch/90)..","..math.Round(ang.yaw/90)..","..math.Round(ang.roll/90).." "
end

 do
 self.XDE_UpdPos=res
 self.XDE_UpdAng=rea
 self.XDE_CubePos=table.Copy(tbl)
















end
end

function ENT:GetAimSide()
local ply=LocalPlayer()
if!IsValid(ply)||!ply:Alive()||!ply:GetEyeTrace()||
ply:GetEyeTrace().Entity!=self then return nil end

 local pos=self:WorldToLocal(ply:GetEyeTrace().HitPos)
px,py,pz=math.Round(pos.x,1),math.Round(pos.y,1),math.Round(pos.z,1)

if px==5.9 then return 1
 elseif px==-5.9 then return 2
 elseif py==-5.9 then return 3
 elseif py==5.9 then return 4
 elseif pz==5.9 then return 5
 elseif pz==-5.9 then return 6 end

 return nil
end

function ENT:MoveUD(tbl,pos,shun)
local id_corn={10+pos*9,16+pos*9,18+pos*9,12+pos*9}
local id_side={13+pos*9,17+pos*9,15+pos*9,11+pos*9}

local vl_corn,vl_side={},{}
for i=1,4 do
 vl_corn[i]=tbl[ id_corn[i]]
vl_side[i]=tbl[ id_side[i]]
end

 local tb2=self:GetCubePos()
for i=1,4 do
 local k_frm=!shun&&i||5 -i
 local c2,s2=tb2[ id_corn[ k_frm]],tb2[ id_side[ k_frm]]
if!self.XDE_CubeAng[ c2]then self.XDE_CubeAng[ c2]=Angle()end
 if!self.XDE_CubeAng[ s2]then self.XDE_CubeAng[ s2]=Angle()end
 self.XDE_CubeAng[ c2]:RotateAroundAxis(Vector(0,0,1),-90*(shun&&1||-1))
self.XDE_CubeAng[ s2]:RotateAroundAxis(Vector(0,0,1),-90*(shun&&1||-1))
end

 for i=1,4 do
 local k_frm=!shun&&i||5 -i
 local k_tow=!shun&&(k_frm==4&&1||k_frm+1)||(k_frm==1&&4||k_frm -1)
tbl[ id_corn[ k_frm]]=vl_corn[ k_tow]
tbl[ id_side[ k_frm]]=vl_side[ k_tow]
end

 self.XDE_Cooldown=CurTime()+0.1
 self:SetCubePos(SERVER&&tbl||self:GetCubePos())
self:AnimUD(pos,shun)
end
function ENT:MoveFB(tbl,pos,shun)
local id_corn={13+pos*3,23+pos*3,15+pos*3,5+pos*3}
local id_side={4+pos*3,22+pos*3,24+pos*3,6+pos*3}

local vl_corn,vl_side={},{}
for i=1,4 do
 vl_corn[i]=tbl[ id_corn[i]]
vl_side[i]=tbl[ id_side[i]]
end

 local tb2=self:GetCubePos()
for i=1,4 do
 local k_frm=!shun&&i||5 -i
 local c2,s2=tb2[ id_corn[ k_frm]],tb2[ id_side[ k_frm]]
if!self.XDE_CubeAng[ c2]then self.XDE_CubeAng[ c2]=Angle()end
 if!self.XDE_CubeAng[ s2]then self.XDE_CubeAng[ s2]=Angle()end
 self.XDE_CubeAng[ c2]:RotateAroundAxis(Vector(1,0,0),-90*(shun&&1||-1))
self.XDE_CubeAng[ s2]:RotateAroundAxis(Vector(1,0,0),-90*(shun&&1||-1))
end

 for i=1,4 do
 local k_frm=!shun&&i||5 -i
 local k_tow=!shun&&(k_frm==4&&1||k_frm+1)||(k_frm==1&&4||k_frm -1)
tbl[ id_corn[ k_frm]]=vl_corn[ k_tow]
tbl[ id_side[ k_frm]]=vl_side[ k_tow]
end

 self.XDE_Cooldown=CurTime()+0.1
 self:SetCubePos(SERVER&&tbl||self:GetCubePos())
self:AnimFB(pos,shun)
end
function ENT:MoveLR(tbl,pos,shun)
local id_corn={8+pos*1,2+pos*1,20+pos*1,26+pos*1}
local id_side={5+pos*1,11+pos*1,23+pos*1,17+pos*1}

local vl_corn,vl_side={},{}
for i=1,4 do
 vl_corn[i]=tbl[ id_corn[i]]
vl_side[i]=tbl[ id_side[i]]
end

 local tb2=self:GetCubePos()
for i=1,4 do
 local k_frm=!shun&&i||5 -i
 local c2,s2=tb2[ id_corn[ k_frm]],tb2[ id_side[ k_frm]]
if!self.XDE_CubeAng[ c2]then self.XDE_CubeAng[ c2]=Angle()end
 if!self.XDE_CubeAng[ s2]then self.XDE_CubeAng[ s2]=Angle()end
 self.XDE_CubeAng[ c2]:RotateAroundAxis(Vector(0,1,0),90*(shun&&1||-1))
self.XDE_CubeAng[ s2]:RotateAroundAxis(Vector(0,1,0),90*(shun&&1||-1))
end

 for i=1,4 do
 local k_frm=shun&&i||5 -i
 local k_tow=shun&&(k_frm==4&&1||k_frm+1)||(k_frm==1&&4||k_frm -1)
tbl[ id_corn[ k_frm]]=vl_corn[ k_tow]
tbl[ id_side[ k_frm]]=vl_side[ k_tow]
end

 self.XDE_Cooldown=CurTime()+0.1
 self:SetCubePos(SERVER&&tbl||self:GetCubePos())
self:AnimLR(pos,shun)
end

function ENT:ResetCube()
do return end





end

function ENT:Scramble(moves)
do return end















end

function ENT:AnimUD(pos,shun)








if self.XDE_ActAnim!=nil then self:FixCubePos()end

 local id_c=14+pos*9
 local id_p={id_c-4,id_c-3,id_c-2,id_c-1,id_c+1,id_c+2,id_c+3,id_c+4}
local base=self.XDE_CubeEnt[ self.XDE_CubePos[ id_c]]
if!IsValid(base)then return end

 for k,v in pairs(self.XDE_CubeEnt)do
 if!IsValid(v)then continue end
 v:SetParent(self)
end
 for _,id in pairs(id_p)do
 local cube=self.XDE_CubeEnt[ self.XDE_CubePos[ id]]
if!IsValid(cube)then continue end
 cube:SetParent(base)
end

 self.XDE_ActAnim={"UD",pos,shun,base,CurTime()+0.2,self:WorldToLocalAngles(base:GetAngles())}
self:EmitSound("buttons/lever1.wav",60,math.random(190,200),0.6,CHAN_ITEM)
end
function ENT:AnimFB(pos,shun)








if self.XDE_ActAnim!=nil then self:FixCubePos()end

 local id_c=14+pos*3
 local id_p={id_c-10,id_c-9,id_c-8,id_c-1,id_c+1,id_c+8,id_c+9,id_c+10}
local base=self.XDE_CubeEnt[ self.XDE_CubePos[ id_c]]
if!IsValid(base)then return end

 for k,v in pairs(self.XDE_CubeEnt)do
 if!IsValid(v)then continue end
 v:SetParent(self)
end
 for _,id in pairs(id_p)do
 local cube=self.XDE_CubeEnt[ self.XDE_CubePos[ id]]
if!IsValid(cube)then continue end
 cube:SetParent(base)
end

 self.XDE_ActAnim={"FB",pos,shun,base,CurTime()+0.2,self:WorldToLocalAngles(base:GetAngles())}
self:EmitSound("buttons/lever1.wav",60,math.random(190,200),0.6,CHAN_ITEM)
end
function ENT:AnimLR(pos,shun)








if self.XDE_ActAnim!=nil then self:FixCubePos()end

 local id_c=14+pos*1
 local id_p={id_c-12,id_c-9,id_c-6,id_c-3,id_c+3,id_c+6,id_c+9,id_c+12}
local base=self.XDE_CubeEnt[ self.XDE_CubePos[ id_c]]
if!IsValid(base)then return end

 for k,v in pairs(self.XDE_CubeEnt)do
 if!IsValid(v)then continue end
 v:SetParent(self)
end
 for _,id in pairs(id_p)do
 local cube=self.XDE_CubeEnt[ self.XDE_CubePos[ id]]
if!IsValid(cube)then continue end
 cube:SetParent(base)
end

 self.XDE_ActAnim={"LR",pos,shun,base,CurTime()+0.2,self:WorldToLocalAngles(base:GetAngles())}
self:EmitSound("buttons/lever1.wav",60,math.random(190,200),0.6,CHAN_ITEM)
end

function ENT:CheckSolved()
local cubes=self:GetCubePos()
if cubes==nil||table.IsEmpty(cubes)then return true end

 local sides={
[ 5]={1,2,3,4,5,6,7,8,9},
[ 11]={1,2,3,10,11,12,19,20,21},
[ 13]={1,4,7,10,13,16,19,22,25},
[ 15]={3,6,9,12,15,18,21,24,27},
[ 17]={7,8,9,16,17,18,25,26,27},
[ 23]={19,20,21,22,23,24,25,26,27},
}

local matched=0
 for pos_center,pos_outer in pairs(sides)do
 local col_center=cubes[ pos_center]
local col_list={}
local col_match=0

 for k,v in ipairs(sides[ col_center])do
 col_list[ v]=true
 end
 for k,v in ipairs(pos_outer)do
 if col_list[ cubes[ v]]==true then col_match=col_match+1 end
 end

 matched=matched+(col_match==9&&1||0)
end

 return matched==6
end



ENT.XDE_PartDat={}
ENT.XDE_AimPos=nil
ENT.XDE_AimHold=nil
ENT.XDE_AimSide=nil
ENT.XDE_ActSelect=nil
ENT.XDE_ActAnim=nil

ENT.XDE_CubePos=nil
ENT.XDE_CubeEnt={}

ENT.XDE_UpdPos=nil
ENT.XDE_UpdAng=nil

if true then
 local id=0
 for a=1,3 do
 for b=1,3 do
 for c=1,3 do
 id=id+1
 table.insert(ENT.XDE_PartDat,
{"models/hunter/blocks/cube025x025x025.mdl",Vector(4 -(b-1)*4,-4+(c-1)*4,-4+(a-1)*4),
Angle(),Vector(0.325,0.325,0.325),"phoenix_storms/gear"})
end
 end
 end

 for i=1,9 do
 local parents={1,2,3,10,11,12,19,20,21}
local col=Color(0,0,255)
local zong=math.floor((i-1)/3)
local heng=i -zong*3 -1

 table.insert(ENT.XDE_PartDat,
{"models/hunter/plates/plate025x025.mdl",Vector(1.8,0,0)+Vector(4,-4,-4)+Vector(0,heng*4,zong*4),
Angle(90,0,0),Vector(0.3,0.3,0.1),"phoenix_storms/fender_white",parents[ i],col})
end

 for i=1,9 do
 local parents={9,8,7,18,17,16,27,26,25}
local col=Color(0,255,0)
local zong=math.floor((i-1)/3)
local heng=i -zong*3 -1
 table.insert(ENT.XDE_PartDat,
{"models/hunter/plates/plate025x025.mdl",Vector(-1.8,0,0)+Vector(-4,4,-4)+Vector(0,-heng*4,zong*4),
Angle(90,0,0),Vector(0.3,0.3,0.1),"phoenix_storms/fender_white",parents[ i],col})
end

 for i=1,9 do
 local parents={7,4,1,16,13,10,25,22,19}
local col=Color(255,128,0)
local zong=math.floor((i-1)/3)
local heng=i -zong*3 -1
 table.insert(ENT.XDE_PartDat,
{"models/hunter/plates/plate025x025.mdl",Vector(0,-1.8,0)+Vector(-4,-4,-4)+Vector(heng*4,0,zong*4),
Angle(90,90,0),Vector(0.3,0.3,0.1),"phoenix_storms/fender_white",parents[ i],col})
end

 for i=1,9 do
 local parents={3,6,9,12,15,18,21,24,27}
local col=Color(255,0,0)
local zong=math.floor((i-1)/3)
local heng=i -zong*3 -1
 table.insert(ENT.XDE_PartDat,
{"models/hunter/plates/plate025x025.mdl",Vector(0,1.8,0)+Vector(4,4,-4)+Vector(-heng*4,0,zong*4),
Angle(90,90,0),Vector(0.3,0.3,0.1),"phoenix_storms/fender_white",parents[ i],col})
end

 for i=1,9 do
 local parents={19,20,21,22,23,24,25,26,27}
local col=Color(255,255,0)
local zong=math.floor((i-1)/3)
local heng=i -zong*3 -1
 table.insert(ENT.XDE_PartDat,
{"models/hunter/plates/plate025x025.mdl",Vector(0,0,1.8)+Vector(4,-4,4)+Vector(-zong*4,heng*4,0),
Angle(0,0,0),Vector(0.3,0.3,0.1),"phoenix_storms/fender_white",parents[ i],col})
end

 for i=1,9 do
 local parents={7,8,9,4,5,6,1,2,3}
local col=Color(255,255,255)
local zong=math.floor((i-1)/3)
local heng=i -zong*3 -1
 table.insert(ENT.XDE_PartDat,
{"models/hunter/plates/plate025x025.mdl",Vector(0,0,-1.8)+Vector(-4,-4,-4)+Vector(zong*4,heng*4,0),
Angle(0,0,0),Vector(0.3,0.3,0.1),"phoenix_storms/fender_white",parents[ i],col})
end

 table.insert(ENT.XDE_PartDat,
{"models/hunter/misc/sphere075x075.mdl",Vector(0,0,0),Angle(),Vector(0.3,0.3,0.3),"phoenix_storms/gear"}
)
end

function ENT:SelectAnim(act,pos,shun,move)
if act=="UD"then if move then self:MoveUD(self.XDE_CubeEnt,pos,shun)else self:AnimUD(pos,shun)end
 elseif act=="FB"then if move then self:MoveFB(self.XDE_CubeEnt,pos,shun)else self:AnimFB(pos,shun)end
 elseif act=="LR"then if move then self:MoveLR(self.XDE_CubeEnt,pos,shun)else self:AnimLR(pos,shun)end end
end

function ENT:SetupParts()
local finished=true
 local main=self
 if!istable(self.XDE_PartEnt)then self.XDE_PartEnt={}end
 if!istable(self.XDE_CubePos)then
 self:GetCubePos()
end

 for k,v in ipairs(self.XDE_PartDat)do
 local ent=self.XDE_PartEnt[ k]
if!IsValid(ent)then
 if finished then
 finished=false
 self.XDE_UpdPos=nil
 self.XDE_UpdAng=nil
 self.XDE_ActAnim=nil
 end
 local mdl=ClientsideModel(v[ 1])
self.XDE_PartEnt[ k]=mdl

 local pos,ang=LocalToWorld(v[ 2],v[ 3],self:GetPos(),self:GetAngles())
mdl:ManipulateBoneScale(0,v[ 4])
mdl:SetPos(pos)
mdl:SetAngles(ang)
mdl:DrawShadow(false)
mdl:SetNoDraw(true)
mdl.N_ID=k
 if v[ 5]then mdl:SetMaterial(v[ 5])end

 local par=isnumber(v[ 6])&&self.XDE_PartEnt[ v[ 6]]||self
 par=IsValid(par)&&par||self
 mdl:SetParent(par)
if v[ 7]then mdl:SetColor(v[ 7])end

 if k>=1&&k<=27 then
 self.XDE_CubeEnt[ k]=mdl
 end

 function mdl:RenderOverride()
if!IsValid(self)then return end
 if!IsValid(main)then self:Remove()return end
 self:DrawModel()
end
 else
 local col=ent:GetColor()
render.SetColorModulation(col.r/255,col.g/255,col.b/255)
ent:DrawModel()
render.SetColorModulation(1,1,1)
end
 end
 return finished
end

function ENT:FixCubePos()
if self.XDE_CubePos==nil then return end
 self.XDE_ActAnim=nil

 for i=1,27 do
 if self.XDE_CubePos[ i]==nil then continue end
 local ent=self.XDE_CubeEnt[ self.XDE_CubePos[ i]]
if!IsValid(ent)then continue end
 local pos=self.XDE_PartDat[ i][ 2]
local ang=self.XDE_CubeAng[ self.XDE_CubePos[ i]]

ent:SetParent(self)
if pos!=nil then ent:SetPos(self:LocalToWorld(pos))end
 if ang!=nil then ent:SetAngles(self:LocalToWorldAngles(ang))end
 end
end

function ENT:Draw()
if EyePos():DistToSqr(self:GetPos())>XDE_RenderDistSqr then
 self:DrawModel()
return
 end
 if!self:SetupParts()then return end

 if self.XDE_Cooldown<=CurTime()then
 local upd=false
 if self.XDE_UpdPos!=self:GetXDE_Pos()then
 self.XDE_UpdPos=self:GetXDE_Pos()
if self.XDE_UpdPos!=nil&&self.XDE_UpdPos!=""then
 local exp=string.Explode(",",self.XDE_UpdPos)
if istable(exp)&&#exp==27 then
 self.XDE_CubePos={}
for k,v in ipairs(exp)do
 self.XDE_CubePos[ k]=tonumber(v)
end
 end
 upd=true
 end
 end
 if self.XDE_UpdAng!=self:GetXDE_Ang()then
 self.XDE_UpdAng=self:GetXDE_Ang()
if self.XDE_UpdAng!=nil&&self.XDE_UpdAng!=""then
 self.XDE_CubeAng={}
local exp=string.Explode(" ",self.XDE_UpdAng)
for i=1,27 do
 local angt=string.Explode(",",exp[ i]||"0,0,0")
if!istable(angt)||#angt!=3 then angt={0,0,0}end
 local ang=Angle((tonumber(angt[ 1])||0)*90,(tonumber(angt[ 2])||0)*90,(tonumber(angt[ 3])||0)*90)
self.XDE_CubeAng[ i]=ang
 end
 upd=true
 end
 end
 if upd then self:FixCubePos()end
 end








 if halo.RenderedEntity()==self then return end

 if self.XDE_AimPos then
 local aim=self.XDE_AimPos
 local pos=self:LocalToWorld(Vector(-aim.y*4,aim.x*4,aim.z*4))
local ang=self:GetAngles()

if self.XDE_AimHold!=nil&&self.XDE_ActSelect==nil then
 render.SetColorMaterial()
render.DrawBox(pos,ang,Vector(-2,-2,-2),Vector(2,2,2),Color(255,255,255,64))
end

 if self.XDE_ActSelect!=nil then
 local action=self.XDE_ActSelect
 local pos,ang=Vector(),Angle()
local shun=action[ 3]==true

 if action[ 1]=="UD"then
 pos,ang=Vector(0,0,action[ 2]*4),Angle(0,0,0)
elseif action[ 1]=="LR"then
 pos,ang=Vector(0,action[ 2]*4,0),Angle(0,0,90)
elseif action[ 1]=="FB"then
 pos,ang=Vector(-action[ 2]*4,0,0),Angle(0,90,90)
end

 pos,ang=self:LocalToWorld(pos),self:LocalToWorldAngles(ang)
render.SetColorMaterial()
render.DrawBox(pos,ang,Vector(-6,-6,-2),Vector(6,6,2),Color(0,255,0,64))

cam.Start3D2D(pos,ang,1)
surface.SetMaterial(xdeshe.OnceMat("effects/wheel_ring"))
surface.SetDrawColor(Color(255,255,255))
surface.DrawTexturedRectRotated(0,0,32*(shun&&1||-1),32,CurTime()*128*(shun&&-1||1))
cam.End3D2D()
end
 end

 if self:GetXDE_Solved()&&IsValid(LocalPlayer())&&LocalPlayer():GetUseEntity()==self then
 halo.Add({self},HSVToColor(CurTime()*100%360,1,1),4,4,4)
end
end

function ENT:RemoveParts()
self.XDE_AimPos,self.XDE_AimHold,self.XDE_AimSide,self.XDE_ActSelect=nil,nil,nil,nil

 if!istable(self.XDE_PartEnt)||next(self.XDE_PartEnt)==nil then return end

 for k,v in pairs(self.XDE_PartEnt)do
 if IsValid(v)then v:Remove()end
 end

 self.XDE_PartEnt={}
self.XDE_CubeEnt={}
self.XDE_ActAnim=nil
 self.XDE_UpdPos=nil
 self.XDE_UpdAng=nil
end

function ENT:OnRemove(fullUpdate)
self:RemoveParts()
end
