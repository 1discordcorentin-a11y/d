-- oink.industries
-- lua source: lua/entities/sent_she_roulette.lua
do
 killicon.AddFont("sent_she_roulette","xdeshe_Font11","s",Color(255,80,0,255))
end

local xdebr_reslot={4,2,3,1}
local xdebr_ipos={
[ "-1_4"]="P1I1",[ "0_4"]="P1I2",[ "1_4"]="P1I3",[ "2_4"]="P1I4",
[ "-1_3"]="P1I5",[ "0_3"]="P1I6",[ "1_3"]="P1I7",[ "2_3"]="P1I8",
[ "2_5"]="P1S",[ "1_5"]="P1S",[ "0_5"]="P1S",[ "-1_5"]="P1S",

[ "-3_-1"]="P2I1",[ "-3_0"]="P2I2",[ "-3_1"]="P2I3",[ "-3_2"]="P2I4",
[ "-2_-1"]="P2I5",[ "-2_0"]="P2I6",[ "-2_1"]="P2I7",[ "-2_2"]="P2I8",
[ "-4_2"]="P2S",[ "-4_1"]="P2S",[ "-4_0"]="P2S",[ "-4_-1"]="P2S",

[ "2_-3"]="P3I1",[ "1_-3"]="P3I2",[ "0_-3"]="P3I3",[ "-1_-3"]="P3I4",
[ "2_-2"]="P3I5",[ "1_-2"]="P3I6",[ "0_-2"]="P3I7",[ "-1_-2"]="P3I8",
[ "-1_-4"]="P3S",[ "0_-4"]="P3S",[ "1_-4"]="P3S",[ "2_-4"]="P3S",

[ "4_2"]="P4I1",[ "4_1"]="P4I2",[ "4_0"]="P4I3",[ "4_-1"]="P4I4",
[ "3_2"]="P4I5",[ "3_1"]="P4I6",[ "3_0"]="P4I7",[ "3_-1"]="P4I8",
[ "5_-1"]="P4S",[ "5_0"]="P4S",[ "5_1"]="P4S",[ "5_2"]="P4S",
}
local xdebr_spoi={
[ "P1I1"]={-1,4},[ "P1I2"]={0,4},[ "P1I3"]={1,4},[ "P1I4"]={2,4},
[ "P1I5"]={-1,3},[ "P1I6"]={0,3},[ "P1I7"]={1,3},[ "P1I8"]={2,3},

[ "P2I1"]={-3,-1},[ "P2I2"]={-3,0},[ "P2I3"]={-3,1},[ "P2I4"]={-3,2},
[ "P2I5"]={-2,-1},[ "P2I6"]={-2,0},[ "P2I7"]={-2,1},[ "P2I8"]={-2,2},

[ "P3I1"]={2,-3},[ "P3I2"]={1,-3},[ "P3I3"]={0,-3},[ "P3I4"]={-1,-3},
[ "P3I5"]={2,-2},[ "P3I6"]={1,-2},[ "P3I7"]={0,-2},[ "P3I8"]={-1,-2},

[ "P4I1"]={4,2},[ "P4I2"]={4,1},[ "P4I3"]={4,0},[ "P4I4"]={4,-1},
[ "P4I5"]={3,2},[ "P4I6"]={3,1},[ "P4I7"]={3,0},[ "P4I8"]={3,-1},
}
local xdebr_items={
[ "adrenaline"]={
[ "Name"]="xdeshe.BR1",
[ "Info"]="xdeshe.BR2",
[ "Model"]="models/Items/battery.mdl",
[ "Scale"]=0.7,
[ "FixPos"]=Vector(2.5,2.5,0.5),
[ "FixAng"]=Angle(90,135,0),
[ "Sound"]="weapons/ar2/ar2_reload_rotate.wav",
},
[ "beer"]={
[ "Name"]="xdeshe.BR3",
[ "Info"]="xdeshe.BR4",
[ "Model"]="models/props_junk/garbage_glassbottle001a.mdl",
[ "Scale"]=0.5,
[ "FixPos"]=Vector(0,0,3),
[ "Sound"]="npc/barnacle/barnacle_gulp2.wav",
},
[ "phone"]={
[ "Name"]="xdeshe.BR5",
[ "Info"]="xdeshe.BR6",
[ "Model"]="models/props/electronics/oldphone01.mdl",
[ "Scale"]=0.7,
[ "FixPos"]=Vector(-1,-1,-1),
[ "FixAng"]=Angle(0,180,0),
[ "Sound"]="npc/metropolice/vo/off3.wav",
},
[ "health"]={
[ "Name"]="xdeshe.BR7",
[ "Info"]="xdeshe.BR8",
[ "Model"]="models/healthvial.mdl",
[ "Scale"]=0.8,
[ "FixPos"]=Vector(3,-3,0.5),
[ "FixAng"]=Angle(-90,45,0),
[ "Sound"]="items/medshot4.wav",
},
[ "knife"]={
[ "Name"]="xdeshe.BR9",
[ "Info"]="xdeshe.BR10",
[ "Model"]="models/weapons/w_knife_t.mdl",
[ "Scale"]=0.9,
[ "FixAng"]=Angle(0,45,90),
[ "FixPos"]=Vector(-6,-4,-0.5),
[ "Sound"]="physics/metal/metal_sheet_impact_bullet1.wav",
},
[ "padlock"]={
[ "Name"]="xdeshe.BR11",
[ "Info"]="xdeshe.BR12",
[ "Model"]="models/props_wasteland/prison_padlock001a.mdl",
[ "Scale"]=0.7,
[ "FixAng"]=Angle(90,180,0),
[ "FixPos"]=Vector(0,0,0),
[ "Sound"]="npc/turret_floor/deploy.wav",
},
[ "wrench"]={
[ "Name"]="xdeshe.BR13",
[ "Info"]="xdeshe.BR14",
[ "Model"]="models/props_c17/tools_wrench01a.mdl",
[ "Scale"]=0.7,
[ "FixAng"]=Angle(0,-45,0),
[ "FixPos"]=Vector(-1,1,-0.5),
[ "Sound"]="weapons/357/357_spin1.wav",
},
[ "scanner"]={
[ "Name"]="xdeshe.BR15",
[ "Info"]="xdeshe.BR16",
[ "Model"]="models/maxofs2d/camera.mdl",
[ "Scale"]=0.7,
[ "FixAng"]=Angle(0,135,0),
[ "FixPos"]=Vector(0,0,-1),
[ "Sound"]="npc/scanner/scanner_photo1.wav",
},
[ "remote"]={
[ "Name"]="xdeshe.BR17",
[ "Info"]="xdeshe.BR18",
[ "Model"]="models/props_lab/reciever01c.mdl",
[ "Scale"]=0.5,
[ "FixAng"]=Angle(0,0,0),
[ "FixPos"]=Vector(0,0,0.25),
[ "Sound"]="npc/roller/remote_yes.wav",
},
}
local xdebr_pool={"adrenaline","adrenaline","beer","beer","phone","health","knife","padlock","wrench","wrench","scanner","scanner","remote"}

AddCSLuaFile()

ENT.PrintName="#sent_she_roulette"
ENT.Category="#spawnmenu.category.fun_games"
ENT.Author="LemonCola3424"
ENT.Spawnable=true
ENT.Editable=true
ENT.Base="base_gmodentity"
ENT.RenderGroup=RENDERGROUP_BOTH


















do
 ENT.CL_Message=""
ENT.CL_Items=nil
 ENT.CL_Locks={0,0,0,0}
end

function ENT:SetupDataTables()
self:NetworkVar("String",0,"Event")
self:NetworkVar("String",1,"Using")
self:NetworkVar("Float",0,"ELerp")
self:NetworkVar("Float",1,"ETimer")

self:NetworkVar("Entity",0,"Player1")
self:NetworkVar("Entity",1,"Player2")
self:NetworkVar("Entity",2,"Player3")
self:NetworkVar("Entity",3,"Player4")
self:NetworkVar("Entity",4,"XDE_OW")

self:NetworkVar("Int",0,"MaxPlayers",{KeyName="xdemaxplayers",Edit={title="#xdeshe.BR19",category="#xdeshe.Configs",type="Int",min=2,max=4,order=0}})
self:NetworkVar("Int",1,"MaxItems",{KeyName="xdemaxitems",Edit={title="#xdeshe.BR20",category="#xdeshe.Configs",type="Int",min=0,max=8,order=1}})
self:NetworkVar("Int",2,"MaxShells",{KeyName="xdemaxshells",Edit={title="#xdeshe.BR21",category="#xdeshe.Configs",type="Int",min=3,max=13,order=2}})
self:NetworkVar("Int",3,"RoundItems",{KeyName="xderounditems",Edit={title="#xdeshe.BR22",category="#xdeshe.Configs",type="Int",min=0,max=8,order=3}})
self:NetworkVar("Int",4,"StartItems",{KeyName="xdestartitems",Edit={title="#xdeshe.BR23",category="#xdeshe.Configs",type="Int",min=0,max=8,order=4}})
self:NetworkVar("Int",5,"TotalHealth",{KeyName="xdetotalhealth",Edit={title="#xdeshe.BR24",category="#xdeshe.Configs",type="Int",min=1,max=10,order=5}})
self:NetworkVar("Bool",2,"AltModel",{KeyName="xdealtmodel",Edit={title="#xdeshe.BR25",category="#xdeshe.Configs",type="Boolean",order=6}})

self:NetworkVar("Int",6,"ShellLive")
self:NetworkVar("Int",7,"ShellDead")
self:NetworkVar("Int",8,"TurnP")
self:NetworkVar("Int",9,"Round")

self:NetworkVar("Bool",0,"TurnD")
self:NetworkVar("Bool",1,"Shot")

do
 self:NetworkVarNotify("Event",function(self,name,old,new)
if old==new then return end
 if new=="starting"then
 self.CL_Items={{},{},{},{}}
for i=1,4 do for x=1,8 do self.CL_Items[ i][ x]=nil end end
 end
 self.CL_Message=""
end)
return
 end














































































































































































end

function ENT:SpawnFunction(ply,tr,ClassName)
if!ply:CheckLimit("minigames")then
 return
 end

 if!tr.Hit then return end
 local ent=ents.Create(ClassName)
ply:AddCount("minigames",ent)
ent:SetPos(tr.HitPos -Vector(0,0,1))
ent:SetAngles(Angle(0,ply:EyeAngles().yaw+180,0))
ent:Spawn()
ent:Activate()
ent:SetXDE_OW(ply)
xdeshe.HelperNote(ply,"sent_roulette",{"#xdeshe.Editable"})

return ent
end

function ENT:Initialize()
do return end



















end

function ENT:CheckEnd()
if self:GetEvent()!="action"&&self:GetEvent()!="loading"&&self:GetEvent()!="shoot"then return 0 end
 local sur,ply=0,0
 for i=1,4 do
 if IsValid(self:GetPlayer(i))&&self:GetPlayer(i):GetNW2Int("XDEBR_Health")>0 then
 sur,ply=sur+1,i
 end
 end
 if sur>0&&sur<=1 then
 local winner=self:GetPlayer(ply)

if badges&&winner:IsPlayer()then
 winner:AddBadgeProgress("risk_taker",1)
end

 self:SetUsing(winner:Nick())
self:SetEvent("finish")
return ply
 elseif sur<=0 then return 5 else return 0 end
end

function ENT:SetupData(reset)
do return end





























end

function ENT:OnDuplicated()self:SetupData()end
function ENT:OnRestore()self:SetupData()end

function ENT:PhysicsCollide(dat,phy)
if dat.Speed>=60&&dat.DeltaTime>0.2 then
 self:EmitSound(dat.Speed>=300&&"Wood_Box.ImpactHard"||"Wood_Box.ImpactSoft")
end
end

function ENT:SeatOnSit(ent,bol)
ent:EmitSound(bol&&"items/ammocrate_open.wav"||"doors/default_move.wav",70,math.random(100,105),0.6,CHAN_ITEM)
ent:SetNotSolid(true)
if!bol&&self:GetEvent()!="finish"then
 timer.Create("["..ent:EntIndex().."]xdebr_seatcool",0.5,1,function()
if IsValid(ent)then ent:SetNotSolid(false)end
 end)
end
end

function ENT:MoveGun(pos,ang,time)
if!IsValid(self.Gun)then
 local gun=ents.Create("sent_xdebr")
gun:SetPos(self:LocalToWorld(Vector(0,0,38)))
gun:SetAngles(self:LocalToWorldAngles(Angle(0,135,-90)))
gun:SetModel(self:GetAltModel()&&"models/w_models/weapons/w_shotgun.mdl"||"models/w_models/weapons/w_pumpshotgun_a.mdl")
gun:SetParent(self)gun:SetOwner(self)
gun:Spawn()gun:Activate()gun:SetIClass("gun")
self.Gun=gun
 end
 if time<=0 then
 if isvector(pos)then gun:SetPos(self:LocalToWorld(pos))end
 if isangle(ang)then gun:SetAngles(self:LocalToWorldAngles(ang))end
 else
 self.Gun:MoveTo(isvector(pos)&&self:LocalToWorld(pos)||nil,isangle(ang)&&self:LocalToWorldAngles(ang)||nil,time)
end
end

function ENT:GetNext(inv)
if self:GetEvent()!="action"&&self:GetEvent()!="shoot"then return 0 end
 local cur,tot,way=self:GetTurnP(),{2,3,1,4},self:GetTurnD()if inv then way=!way end
 for k,v in ipairs(tot)do if v>self:GetMaxPlayers()then table.remove(tot,k)end end
 for k,v in ipairs(tot)do
 if v==cur then
 for i=1,4 do
 local amo=(!way&&k+i||k-i)if amo>4 then amo=amo -4 elseif amo<1 then amo=4+amo end
 if!tot[ amo]||!IsValid(self:GetPlayer(tot[ amo]))||self:GetPlayer(tot[ amo]):GetNW2Int("XDEBR_Health")<=0 then
 continue
 end
 return tot[ amo]
end
 end
 end
 return 0
end

function ENT:Think()
self:NextThink(CurTime()+0.1)











































































































































































































do
 local eve=self:GetEvent()
if(eve=="action"||eve=="shoot"||eve=="loading")&&self.CL_Items!=nil then
 for k,v in ipairs(ents.FindByClass("sent_xdebr"))do
 if v:GetParent()!=self||v:GetSlotP()<=0||v:GetSlotI()<=0 then
 if v:GetParent()==self&&v:GetIClass()=="gun"then
 self.CL_Sawed=v:GetSawed()
end
 continue
 end
 local i,x=v:GetSlotP(),v:GetSlotI()
if i>=1&&i<=4&&x>=1&&x<=8 then
 if self.CL_Items[ i][ x]!=v then
 self.CL_Items[ i][ x]=v
 end
 end
 end
 end
 end

 return true
end

function ENT:GetTimer()
return 1 -math.Clamp((self:GetELerp()-CurTime())/self:GetETimer(),0,1)
end

function ENT:GetButton(ply)
do ply=LocalPlayer()end
 if!IsValid(ply)||!ply:Alive()||
((SERVER&&(ply:GetEyeTrace().Entity!=self||ply:GetEyeTrace().HitPos:Distance(ply:GetShootPos())>128))||(CLIENT&&!self:BeingLookedAtByLocalPlayer()))
then return nil end
 if!self:IsInGame(ply)then return nil end

 local pos=self:WorldToLocal(ply:GetEyeTrace().HitPos)
if pos.z>37&&pos.z<37.5 then
 local blx,bly=math.ceil(pos.x/10),math.ceil(pos.y/10)
if blx==-0 then blx=math.abs(blx)end if bly==-0 then bly=math.abs(bly)end
 local but=xdebr_ipos[ blx.."_"..bly]
return but,pos.x,pos.y
 end
 return nil
end

function ENT:GetItemPos(i,n)
local pos=xdebr_spoi[ "P"..i.."I"..n]if!pos then return nil end
 return Vector((pos[ 1]-0.5)*10,(pos[ 2]-0.5)*10,38)
end

function ENT:SetPlayer(i,ply)
if!IsValid(ply)||(!ply:IsPlayer()&&ply:GetClass()!="sent_xdebr")then ply=nil
 elseif self.SV_Deads[ i]&&self.SV_Deads[ i]==1 then ply=nil end

 if i==1 then self:SetPlayer1(ply)elseif i==2 then ply=self:SetPlayer2(ply)
elseif i==3 then self:SetPlayer3(ply)elseif i==4 then self:SetPlayer4(ply)end
end

function ENT:GetPlayer(i)
local ent=nil
 if i==1 then ent=self:GetPlayer1()elseif i==2 then ent=self:GetPlayer2()
elseif i==3 then ent=self:GetPlayer3()elseif i==4 then ent=self:GetPlayer4()end
 if IsValid(ent)&&(ent:IsPlayer()||ent:GetClass()=="sent_xdebr")then
 return ent
 end
 return nil
end

function ENT:BotHate(bo1,bo2,var)
local bot1,bot2=self.SV_Bots[ bo1],self.SV_Bots[ bo2]
if!IsValid(bot1)||!IsValid(bot2)then return end

 if!bot1.SV_Hates then bot1.SV_Hates={0,0,0,0}end
 if!bot2.SV_Hates then bot2.SV_Hates={0,0,0,0}end

 bot1.SV_Hates[ bo2]=math.Clamp(bot1.SV_Hates[ bo2]+var,0,999)
end

function ENT:BotAction()
local bot=self:GetPlayer(self:GetTurnP())
if!IsValid(bot)||bot:GetClass()!="sent_xdebr"||self.SV_Cool>CurTime()||self:GetUsing()=="beer"
||#self.SV_Shells<=0||!self.SV_Items[ self:GetTurnP()]||self.SV_Delay>CurTime()||self:GetShot()then return end
 self.SV_Cool=CurTime()+math.Rand(0,0.5)

if bot.SV_BRTarget&&bot.SV_BRTarget>0 then
 local ply=self:GetPlayer(bot.SV_BRTarget)
if!IsValid(ply)||ply:GetNW2Int("XDEBR_Health")<=0||ply==bot then
 if self:GetEvent()=="shoot"then bot.SV_BRAction=false
 else bot.SV_BRTarget=nil end
 end
 end
 if self:GetUsing()!="adrenaline"&&bot.SV_BRMust then bot.SV_BRMust=nil end

 local w_blanks,w_lives=self:GetShellDead(),self:GetShellLive()
if w_lives<=0||bot.SV_Knowns[ 1]==0 then
 bot.SV_BRWeight=0
 elseif w_blanks<=0||bot.SV_Knowns[ 1]==1 then
 bot.SV_BRWeight=1
 else
 local chn=0
 local kli,kde=self:GetShellLive(),self:GetShellDead()
for i=1,w_blanks+w_lives do
 local kno=bot.SV_Knowns[ i]
if isnumber(kno)&&kno!=-1 then
 if kno==1&&kli>0 then kli=kli -1
 elseif kno==0&&kde>0 then kde=kde -1 end
 chn=chn+kno
 else chn=chn+math.Rand(0,1)end
 end
 if kli<=0 then bot.SV_BRWeight=0 elseif kde<=0 then bot.SV_BRWeight=1
 else bot.SV_BRWeight=math.Clamp(chn/(w_blanks+w_lives),0,1)end
 end

 local alive=0
 if bot.SV_BRTarget==nil||bot.SV_BRTarget==0 then
 local w_targs={1,1,1,1}
for i=1,4 do
 if!IsValid(self:GetPlayer(i))then continue end
 if i==self:GetTurnP()then w_targs[ i]=0 continue end
 if self:GetPlayer(i):GetNW2Int("XDEBR_Health")>0 then alive=alive+1 end
 if bot.SV_Hates&&bot.SV_Hates[ i]then
 w_targs[ i]=w_targs[ i]+bot.SV_Hates[ i]
end

 if self:GetNext()==i then
 w_targs[ i]=w_targs[ i]-math.Rand(0,0.5)
elseif self:GetNext(true)==i then
 w_targs[ i]=w_targs[ i]+math.Rand(0,0.5)
end
 w_targs[ i]=math.ceil(math.max(0.1,w_targs[ i])*10)
end
 local w_chance=math.Rand(0,w_targs[ 1]+w_targs[ 2]+w_targs[ 3]+w_targs[ 4])
local w_target=0
 for i=1,4 do
 if w_chance>=w_targs[ i]&&w_targs[ i]!=0 then
 w_target=i
 w_chance=w_chance -w_targs[ i]
elseif w_targs[ i]!=0 then w_target=i break end
 end
 if w_target>0 then
 bot.SV_BRTarget=w_target
 end
 end

 if bot.SV_BRMust==nil&&bot.SV_BRAction!=nil then
 if self:GetEvent()=="action"then self:SetEvent("shoot")return end
 if bot.SV_BRAction==true&&bot.SV_BRTarget&&bot.SV_BRTarget!=0 then
 self:StartShoot(bot,self:GetPlayer(bot.SV_BRTarget))
else
 self:StartShoot(bot,bot)
end
 bot.SV_BRWrenched=nil
 bot.SV_BRTarget=nil
 bot.SV_BRAction=nil
 bot.SV_BRWeight=nil
 return
 end

 if self:GetEvent()=="shoot"then
 if bot.SV_BRAction==nil then
 bot.SV_BRAction=bot.SV_BRWeight>=0.4
 end
 return
 end

 local i_mine,i_other,i_allm=nil,nil,0
 for i=1,4 do
 if!istable(self.SV_Items[ i])then continue end
 for k,v in RandomPairs(self.SV_Items[ i])do
 if!v||v==""||!xdebr_items[ v]then continue end

 if xdebr_reslot[ i]==self:GetTurnP()then
 if!istable(i_mine)then i_mine={}end
 if!istable(i_mine[ v])then i_mine[ v]={}end
 table.insert(i_mine[ v],{i,k})
i_allm=i_allm+1
 else
 if!istable(i_other)then i_other={}end
 if!istable(i_other[ v])then i_other[ v]={}end
 table.insert(i_other[ v],{i,k})
end
 end
 end
 local full=i_allm>=self:GetMaxItems()

local function lookfor(cls,adr)
if self:GetUsing()=="adrenaline"then
 if bot.SV_BRMust then cls=bot.SV_BRMust end
 if istable(i_other)&&istable(i_other[ cls])then
 for k,v in RandomPairs(i_other[ cls])do
 self:UseItem(v[ 1],v[ 2])
bot.SV_BRMust=nil
 return true
 end
 end
 elseif istable(i_mine)then
 if adr&&istable(i_mine[ "adrenaline"])&&istable(i_other)&&istable(i_other[ cls])then
 for k,v in RandomPairs(i_mine[ "adrenaline"])do
 self:UseItem(v[ 1],v[ 2])
bot.SV_BRMust=cls
 return true
 end
 end
 if istable(i_mine[ cls])then
 for k,v in RandomPairs(i_mine[ cls])do
 self:UseItem(v[ 1],v[ 2])
return true
 end
 end
 end
 return false
 end

 if self:GetUsing()=="padlock"then
 if IsValid(self:GetPlayer(bot.SV_BRTarget))then
 if self.SV_Locks[ bot.SV_BRTarget]==1 then
 for i=1,4 do
 if i!=self:GetTurnP()&&self.SV_Locks[ i]!=1 then
 self:LockPlayer(i)
end
 end
 else
 self:LockPlayer(bot.SV_BRTarget)
end
 bot.SV_BRTarget=nil
 end
 return
 end


 if true then
 if bot.SV_BRMust then lookfor(bot.SV_BRMust,true)return end
 end
 if true then
 if bot:GetNW2Int("XDEBR_Health")<self:GetTotalHealth()then
 if lookfor("health",math.random(1,5)!=1)then return end
 end
 end
 if true then
 local pre,nex=self:GetNext(true),self:GetNext(false)
if alive==1&&lookfor("remote",fce)then return end
 if pre&&nex&&pre!=nex&&bot.SV_Hates then
 local hap,han=bot.SV_Hates[ pre],bot.SV_Hates[ nex]
local del=math.abs(hap -han)
if full||(hap<=han&&((del<=1&&math.random(1,5)==1)||del>1))then
 local fce=math.random(1,math.Clamp(math.Round(5 -del),1,5))==1
 if lookfor("remote",fce)then return end
 end
 end
 end
 if true then
 local alo=false
 for k,v in ipairs(self.SV_Locks)do
 if k!=self:GetTurnP()&&v==0&&IsValid(self:GetPlayer(k))then alo=true break end
 end
 if alo&&lookfor("padlock",math.random(1,4)!=1)then return end
 end
 if#self.SV_Shells>1&&w_lives>0&&bot.SV_BRWeight!=1&&bot.SV_BRWeight!=0 then local alo=false
 if bot.SV_Knowns then
 for k,v in pairs(bot.SV_Knowns)do if k!=1&&v==-1 then alo=true break end end
 if alo&&bot.SV_Knowns[ 1]!=-1&&(self:GetShellLive()>=#self.SV_Shells -1||self:GetShellDead()>=#self.SV_Shells -1)then
 alo=false
 end
 end
 if alo&&lookfor("phone",math.random(1,4)==1)then return end
 end
 if true then
 if bot.SV_BRWeight>0.6||w_blanks<=0 then
 lookfor("knife",math.random(1,4)!=1)
if bot.SV_BRTarget&&bot.SV_BRTarget!=0 then
 bot.SV_BRAction=true
 end return
 elseif!bot.SV_BRWrenched&&(bot.SV_BRWeight<=0||w_lives<=0)then
 if lookfor("wrench",math.random(1,4)!=1)then bot.SV_BRAction=true bot.SV_BRWrenched=true return end
 end

 if w_lives>0&&bot.SV_BRWeight!=0&&bot.SV_BRWeight!=1&&(full||bot.SV_BRWeight<=0.5)&&lookfor("beer",math.random(1,4)==1)&&bot.SV_Knowns[ 1]==-1 then return end

 if w_lives>0&&bot.SV_BRWeight!=0&&bot.SV_BRWeight!=1&&(full||bot.SV_BRWeight<=0.7)&&!self.SV_BRWrenched&&bot.SV_Knowns[ 1]==-1 then
 if lookfor("scanner",math.random(1,4)==1)||lookfor("scanner",math.random(1,4)!=1)then return end
 end

 if!bot.SV_BRWrenched&&w_blanks>0&&(full||bot.SV_BRWeight<0.4)&&lookfor("wrench",math.random(1,8)==1)then
 bot.SV_BRWrenched=true bot.SV_BRAction=true return
 end
 if bot.SV_BRWeight>0.4 then
 if bot.SV_BRTarget&&bot.SV_BRTarget!=0 then
 if bot.SV_BRWeight>=0.5&&(full||math.random(1,3)==1)then lookfor("knife")end
 bot.SV_BRAction=true return
 end
 else
 bot.SV_BRAction=false return
 end
 end
end

function ENT:GetTarget(ply)
if!IsValid(ply)||!ply:IsPlayer()then return nil,0 end
 local dis,tar,aip=-1,0,ply:GetEyeTrace().HitPos
 for i=1,4 do
 local pp,_=LocalToWorld(Vector(0,0,23)+self:LocalToWorldAngles(Angle(0,i*90,0)):Forward()*64,Angle(),self:GetPos(),Angle())
local di2=pp:Distance(aip)
if dis==-1||dis>di2 then
 tar,dis=i,di2
 end
 end
 return self:GetPlayer(xdebr_reslot[ tar]),xdebr_reslot[ tar]
end

function ENT:IsInGame(ply)
for i=1,4 do
 if self:GetPlayer(i)!=ply||(ply:GetClass()!="sent_xdebr"&&(!ply:InVehicle()||!ply:Alive()))then continue end
 return i
 end
 return nil
end

function ENT:DealDamage(bo1,bo2,dou)
local ply,tar=self:GetPlayer(bo1),self:GetPlayer(bo2)
if!IsValid(ply)||(!ply:IsPlayer()&&ply:GetClass()!="sent_xdebr")then return end
 if!IsValid(tar)||(!tar:IsPlayer()&&tar:GetClass()!="sent_xdebr")then return end

 local thp=tar:GetNW2Int("XDEBR_Health")
tar:SetNW2Int("XDEBR_Health",math.max(0,thp -1*(dou&&2||1)))
if IsValid(self.SV_Bots[ bo2])&&self.SV_Bots[ bo2]!=tar then
 self.SV_Bots[ bo2]:SetNW2Int("XDEBR_Health",tar:GetNW2Int("XDEBR_Health"))
end
 if tar:GetNW2Int("XDEBR_Health")<=0 then self:KillPlayer(bo2,dou&&2||1,ply:IsPlayer()&&ply||nil)
else tar:EmitSound("player/damage"..math.random(1,3)..".wav",75,math.random(95,105),0.8,CHAN_VOICE)end
end

function ENT:KillPlayer(i,dmg,atk)
local ply,bot=self:GetPlayer(i),self.SV_Bots[ i]
local hum=IsValid(ply)&&ply!=bot&&ply:IsPlayer()

if!self.SV_Deads[ i]then self.SV_Deads[ i]={0,0,0,0}end
 self.SV_Deads[ i]=1 local a=xdebr_reslot[ i]
if IsValid(self.SV_Seats[ a])then
 self.SV_Seats[ a]:SetColor(Color(255,64,64))
if IsValid(self.SV_Seats[ a])then
 local seat=self.SV_Seats[ a].XDE_Seat
 if IsValid(seat)then seat:SetNotSolid(true)end
 end
 end

 local rag=xdeshe.BecomeRagdoll(hum&&ply||bot)
if IsValid(rag)then
 rag:EmitSound("ambient/voices/citizen_beaten"..math.random(1,5)..".wav",75,math.random(95,105),0.8,CHAN_VOICE)
if hum then
 ply:ExitVehicle()
hook.Run("PlayerDeath",ply,self,(IsValid(atk)&&atk!=ply)&&atk||self)
if IsValid(self.Gun)then ply:SpectateEntity(self.Gun)end
 end
 if IsValid(self.Gun)then
 local tak=DamageInfo()
tak:SetDamage(1000*dmg)
tak:SetDamagePosition(self:LocalToWorld(Vector(0,0,52)+Angle(0,i*90+90,0):Right()*64))
tak:SetDamageForce(self.Gun:GetForward()*8192)
tak:SetDamageType(DMG_BUCKSHOT)
tak:SetAttacker((IsValid(atk)&&atk!=ply)&&atk||self)
tak:SetInflictor(self)
rag:TakeDamageInfo(tak)
rag:GetPhysicsObject():AddVelocity((rag:WorldSpaceCenter()-self.Gun:WorldSpaceCenter()):GetNormalized()*512*dmg)
end
 self:DeleteOnRemove(rag)timer.Simple(10,function()if IsValid(rag)then rag:Fire("FadeAndRemove")end end)
end
 if IsValid(bot)then bot:Remove()end self:SetPlayer(i,nil)
end

function ENT:StartShoot(ply,tar)
if self:GetEvent()!="shoot"||self:GetShot()||!IsValid(tar)||!IsValid(ply)then return end
 local slp,slt=xdebr_reslot[ self:IsInGame(ply)],xdebr_reslot[ self:IsInGame(tar)]
local bo1,bo2=self:IsInGame(ply),self:IsInGame(tar)
if!slp||!slt then return end
 ply.SV_BRTarget=nil ply.SV_BRAction=nil ply.SV_BRWeight=nil
 self:SetShot(true)
local pp=(Vector(0,0,40)-Angle(0,-90+slp*90,0):Right()*36)
local p1=self:LocalToWorld(pp)
local p2=self:LocalToWorld(Vector(0,0,48)+Angle(0,slt*90+90,0):Right()*64)
local aa=(p2 -p1):Angle()

self:EmitSound("weapons/auto_shotgun/gunother/autoshotgun_boltback.wav",75,math.random(95,105),0.6,CHAN_WEAPON)
self:MoveGun(pp,self:WorldToLocalAngles(aa),0.3)
self:SetETimer(3)
local shot=self.SV_Shells[ 1]

for i=1,4 do
 if IsValid(self.SV_Bots[ i])&&istable(self.SV_Bots[ i].SV_Knowns)then
 table.remove(self.SV_Bots[ i].SV_Knowns,1)
end
 end

 timer.Create("["..self:EntIndex().."]xdebr_shoot",1,1,function()
if IsValid(self)&&IsValid(self.Gun)&&isnumber(shot)then
 local ply,tar,dou=self:GetPlayer(bo1),self:GetPlayer(bo2),self.Gun:GetSawed()

if shot==1 then
 local att=self.Gun:GetAttachment(1)local Mag=dou&&2||1
 xdeshe.BroadEffect("xdeshe_shotgun",{
Origin=att.Pos,
Normal=self.Gun:GetForward(),
Start=p2,
Magnitude=Mag,
})
sound.Play(self:GetAltModel()&&"weapons/shotgun/gunfire/shotgun_fire_1.wav"||"weapons/shotgun_chrome/gunfire/shotgun_fire_1.wav",att.Pos,75,100 -Mag*(self:GetAltModel()&&10||20),0.9)
util.ScreenShake(att.Pos,4*Mag,4*Mag,0.5*Mag,128)self:DealDamage(bo1,bo2,dou)
if IsValid(tar)&&tar:IsPlayer()&&tar:GetNW2Int("XDEBR_Health")>0 then
 tar:ScreenFade(SCREENFADE.IN,Color(192*(dou&&1||0.5),0,0,192),0.5,0.5*(dou&&2||1))
end
 self:MoveGun(pp+VectorRand():GetNormalized()*2,self:WorldToLocalAngles(aa -Angle(0,math.Rand(-3,3),math.Rand(-3,3))),0.1)
self:SetShellLive(math.max(0,self:GetShellLive()-1))

if bo1!=bo2 then
 self:BotHate(bo1,bo2,math.Rand(-1,0)*(dou&&1.5||1))
self:BotHate(bo2,bo1,math.Rand(0.5,1)*(dou&&2||1))
end
 else
 self:EmitSound("weapons/shotgun/shotgun_empty.wav",75,math.random(95,105),0.6,CHAN_WEAPON)
if IsValid(tar)&&ply==tar then
 self.SV_ImFine=true
 end
 self:MoveGun(pp -VectorRand():GetNormalized()/2,self:WorldToLocalAngles(aa),0.1)
self:SetShellDead(math.max(0,self:GetShellDead()-1))

if bo1!=bo2 then
 self:BotHate(bo1,bo2,math.Rand(0,1)*(dou&&1.5||1))
self:BotHate(bo2,bo1,math.Rand(0,0.5)*(dou&&1.5||1))
end
 end

 timer.Simple(0.1,function()
if IsValid(self)&&IsValid(self.Gun)then
 self:MoveGun(pp,self:WorldToLocalAngles(aa),0.2)
end
 end)

local sht=shot==1
 timer.Simple(0.9,function()
if IsValid(self)&&IsValid(self.Gun)then
 self:EmitSound("weapons/auto_shotgun/gunother/autoshotgun_boltback.wav",75,math.random(95,105),0.6,CHAN_WEAPON)
local att=self.Gun:GetAttachment(2)
xdeshe.BroadEffect("xdeshe_shell",{
Origin=att.Pos+att.Ang:Right()-att.Ang:Up()*4,
Normal=att.Ang:Right(),
Angles=self.Gun:GetAngles(),
Magnitude=sht&&1||2,
})
self:MoveGun(pp+Vector(8,0,0),self:WorldToLocalAngles(aa+Angle(16,math.Rand(-4,4),0)),0.2)
end
 end)
timer.Simple(1.2,function()
if IsValid(self)&&IsValid(self.Gun)then
 self:EmitSound("weapons/auto_shotgun/gunother/autoshotgun_boltforward.wav",75,math.random(95,105),0.6,CHAN_WEAPON)
self:MoveGun(pp,self:WorldToLocalAngles(aa),0.3)
self.Gun:SetSawed(false)
end
 end)

table.remove(self.SV_Shells,1)
end
 end)
end

function ENT:UseItem(tur,ite,activator)
local item=self.SV_Items[ tur][ ite]
if!tur||!item||item==""||self.SV_Delay>CurTime()then return end
 if IsValid(activator)&&activator:IsPlayer()then
 if self:IsInGame(activator)!=self:GetTurnP()then
 return
 end
 end
 if(self:GetUsing()==""&&xdebr_reslot[ self:GetTurnP()]!=tur)||(self:GetUsing()=="adrenaline"&&(item=="adrenaline"||xdebr_reslot[ self:GetTurnP()]==tur))then
 if IsValid(self:GetPlayer(self:GetTurnP()))then
 self:GetPlayer(self:GetTurnP()):EmitSound("common/wpn_denyselect.wav",60,100,0.6,CHAN_AUTO)
end
 return
 end
 if item=="knife"&&(!IsValid(self.Gun)||self.Gun:GetSawed())then return end
 local slot=xdebr_reslot[ self:GetTurnP()]
if self:GetUsing()=="adrenaline"then
 self:BotHate(tur,xdebr_reslot[ self:GetTurnP()],math.Rand(0,1))
end
 self:SetUsing("")
self.XDE_AdrLoss=0

 for k,v in ipairs(ents.FindByClass("sent_xdebr"))do
 if v:GetParent()!=self||v:GetSlotP()!=tur||v:GetSlotI()!=ite then
 continue
 end
 v:EmitSound("weapons/adrenaline/adrenaline_deploy_1.wav",70,math.random(95,105),0.6,CHAN_ITEM)

local pp=(Vector(0,0,44)-Angle(0,-90+slot*90,0):Right()*49)
v:MoveTo(self:LocalToWorld(pp),v:GetAngles(),0.3)
timer.Simple(0.5,function()
if IsValid(self)&&IsValid(v)&&IsValid(self.Gun)then
 local dat,uni,cur,bot=xdebr_items[ item],nil,self:GetPlayer(self:GetTurnP()),self.SV_Bots[ self:GetTurnP()]
if istable(dat)then
 if dat.Sound then
 v:EmitSound(dat.Sound,70,math.random(95,105),0.6,CHAN_ITEM)
end

 if item=="knife"then
 self.Gun:SetSawed(true)
elseif item=="remote"then
 local pre,nex=self:GetNext(true),self:GetNext(false)
if pre&&nex&&pre!=nex then
 self:BotHate(pre,self:GetTurnP(),math.Rand(-1,-0.5))
self:BotHate(nex,self:GetTurnP(),math.Rand(0.5,2))
end
 self:SetTurnD(!self:GetTurnD())
elseif item=="wrench"then
 local shot=self.SV_Shells[ 1]
if isnumber(shot)then
 for k,v in pairs(self.SV_Bots)do
 if IsValid(v)&&v.SV_Knowns&&isnumber(v.SV_Knowns[ 1])&&v.SV_Knowns[ 1]!=-1 then
 if self:GetShellDead()<=0 then v.SV_Knowns[ 1]=1
 elseif self:GetShellLive()<=0 then v.SV_Knowns[ 1]=0
 elseif v.SV_Knowns[ 1]==1 then v.SV_Knowns[ 1]=0
 elseif v.SV_Knowns[ 1]==0 then v.SV_Knowns[ 1]=1 end
 end
 end
 if shot==1 then
 self:SetShellDead(math.max(0,self:GetShellDead()+1))
self:SetShellLive(math.max(0,self:GetShellLive()-1))
self.SV_Shells[ 1]=0
 else
 self:SetShellDead(math.max(0,self:GetShellDead()-1))
self:SetShellLive(math.max(0,self:GetShellLive()+1))
self.SV_Shells[ 1]=1
 end
 end
 elseif item=="scanner"then
 local shot=self.SV_Shells[ 1]
if isnumber(shot)then
 uni={"#xdeshe.BR37",(self.SV_Shells[ 1]==1&&"#xdeshe.BR30"||"#xdeshe.BR31")}
end
 if IsValid(bot)&&bot.SV_Knowns then
 bot.SV_Knowns[ 1]=shot
 end
 elseif item=="health"then
 if IsValid(cur)then
 cur:SetNW2Int("XDEBR_Health",math.min(self:GetTotalHealth(),cur:GetNW2Int("XDEBR_Health")+1))
if IsValid(bot)&&bot!=cur then
 bot:SetNW2Int("XDEBR_Health",cur:GetNW2Int("XDEBR_Health"))
end
 end
 elseif item=="phone"then
 if#self.SV_Shells<=1 then
 uni={"#xdeshe.BR38"}
else
 local num,typ,ist=0,false,""
for k,v in RandomPairs(self.SV_Shells)do
 if IsValid(bot)&&bot.SV_Knowns&&bot.SV_Knowns[ k]&&bot.SV_Knowns[ k]!=-1 then continue end
 if k!=1 then num,typ=k,v==1 break end
 end

 if num==0 then uni={"#xdeshe.BR38"}else
 if num==2 then ist="#xdeshe.BR40"elseif num==3 then ist="#xdeshe.BR41"else ist="#xdeshe.BR42"end
 uni={"#xdeshe.BR39",num,ist,"#xdeshe.BR43",(typ&&"#xdeshe.BR30"||"#xdeshe.BR31")}
if IsValid(bot)&&bot.SV_Knowns then bot.SV_Knowns[ num]=typ&&1||0 end
 end
 end
 elseif item=="adrenaline"then
 self.XDE_AdrLoss=CurTime()+10
 local alo=false
 if self.SV_Items then
 for k,v in pairs(self.SV_Items)do
 if k==self:GetTurnP()||alo then continue end
 for i=1,8 do
 if self.SV_Items[ k][ i]!=""&&self.SV_Items[ k][ i]!="adrenaline"then
 if self.SV_Items[ k][ i]=="knife"&&IsValid(self.Gun)&&self.Gun:GetSawed()then
 continue
 end
 self:SetUsing("adrenaline")
alo=true
 break
 end
 end
 end
 end
 uni={(alo&&"#xdeshe.BR44"||"#xdeshe.BR45")}
elseif item=="beer"then
 self:SetUsing("beer")self.SV_Delay=CurTime()+1
 local i=xdebr_reslot[ self:GetTurnP()]
local pp=Vector(0,0,38)-Angle(0,-90+i*90,0):Right()*52
 local aa=Angle(0,-90+i*90,90)
self:MoveGun(Vector(0,0,36)-Angle(0,-90+i*90,0):Right()*52,Angle(-30,-90+i*90,0),0.25)

local sht=self.SV_Shells[ 1]
timer.Simple(0.3,function()
if IsValid(self)&&IsValid(self.Gun)then
 self:EmitSound("weapons/auto_shotgun/gunother/autoshotgun_boltback.wav",75,math.random(95,105),0.6,CHAN_WEAPON)
if isnumber(sht)then
 local att=self.Gun:GetAttachment(2)
xdeshe.BroadEffect("xdeshe_shell",{
Origin=att.Pos+att.Ang:Right()-att.Ang:Up()*4,
Normal=att.Ang:Right(),
Angles=self.Gun:GetAngles(),
Magnitude=sht==1&&1||2,
})
if sht==1 then
 self:SetShellLive(math.max(0,self:GetShellLive()-1))
else
 self:SetShellDead(math.max(0,self:GetShellDead()-1))
end
 table.remove(self.SV_Shells,1)
end
 self:MoveGun(pp+Vector(4,0,0),Angle(-30,-90+i*90,0)+Angle(8,math.Rand(-2,2),0),0.2)
end
 end)
timer.Simple(0.6,function()
if IsValid(self)&&IsValid(self.Gun)then
 self:EmitSound("weapons/auto_shotgun/gunother/autoshotgun_boltforward.wav",75,math.random(95,105),0.6,CHAN_WEAPON)
self:MoveGun(pp,aa,0.3)
end
 end)
timer.Simple(0.9,function()
if IsValid(self)then
 self:SetUsing("")
if#self.SV_Shells<=0 then
 self:SetEvent("loading")
end
 end
 end)
elseif item=="padlock"then
 self.XDE_AdrLoss=CurTime()+15
 local alo=false
 for k,v in ipairs(self.SV_Locks)do
 if k!=self:GetTurnP()&&v==0&&IsValid(self:GetPlayer(k))then alo=true break end
 end
 if alo then
 self:SetUsing("padlock")self.SV_Delay=CurTime()+0.5
 uni={"#xdeshe.BR26"}
if cur!=bot then
 net.Start("xdeshe_S2C_BRLock")
net.WriteEntity(self)
net.WriteString(table.concat(self.SV_Locks,""))
net.Send(cur)
end
 else uni={"#xdeshe.BR47"}end
 end

 local nick=IsValid(cur)&&cur:Nick()||"#xdeshe.BR48"
for m,n in ipairs(player.GetAll())do
 if!IsValid(n)||n:IsBot()||n:GetPos():Distance(self:GetPos())>128 then
 continue
 end
 net.Start("xdeshe_S2C_BRMessage")
net.WriteEntity(self)
if n==cur then
 net.WriteString(util.TableToJSON(istable(uni)&&uni||{"#xdeshe.BR49","#"..(xdebr_items[ item].Name)}))
else
 net.WriteString(util.TableToJSON({nick,"#xdeshe.BR49","#"..(xdebr_items[ item].Name)}))
end
 net.Send(n)
end
 end
 v:Remove()
end
 end)
break
 end
 self.SV_Delay=CurTime()+0.51
 self.SV_Items[ tur][ ite]=""
end

function ENT:LockPlayer(i)
if self:GetUsing()!="padlock"||self.SV_Delay>CurTime()then return end
 local ply,tar=self:GetPlayer(self:GetTurnP()),self:GetPlayer(i)
if!IsValid(ply)||!IsValid(tar)then return end
 self:BotHate(i,self:GetTurnP(),math.Rand(0.5,2))

if!isnumber(self.SV_Locks[ i])||self.SV_Locks[ i]==1||ply==tar then
 ply:EmitSound("common/wpn_denyselect.wav",60,100,0.6,CHAN_AUTO)
else
 ply:EmitSound("npc/turret_floor/click1.wav",75,math.random(95,105),0.6,CHAN_WEAPON)
self:SetUsing("")
self.SV_Locks[ i]=1

 if ply:IsPlayer()&&!ply:IsBot()then
 net.Start("xdeshe_S2C_BRMessage")
net.WriteEntity(self)
net.WriteString(util.TableToJSON({"#xdeshe.BR50",tar:Nick()}))
net.Send(ply)
end
 end
end

if true then
 local SENT={}
SENT.PrintName=""
SENT.Base="base_gmodentity"
SENT.Spawnable=false
 SENT.RenderGroup=RENDERGROUP_OPAQUE
 SENT.AutomaticFrameAdvance=true

 SENT.PosFrom=nil
 SENT.PosTo=nil
 SENT.AngFrom=nil
 SENT.AngTo=nil
 SENT.MoveSpeed=0
 SENT.MoveTimer=0

 function SENT:Initialize()
self:SetMoveType(MOVETYPE_NONE)
self:SetNotSolid(true)
end

 function SENT:SetupDataTables()
self:NetworkVar("Vector",0,"PlayerColor")
self:NetworkVar("String",0,"Nick")
self:NetworkVar("String",1,"IClass")
self:NetworkVar("Int",0,"SlotP")
self:NetworkVar("Int",1,"SlotI")
self:NetworkVar("Bool",0,"Sawed")
end

 function SENT:GetPlayerColor()return self:GetPlayerColor()end
 function SENT:Nick()return self:GetNick()end

 function SENT:MoveTo(pos,ang,spd)
self:NextThink(CurTime())
self.PosFrom,self.AngFrom=self:GetPos(),self:GetAngles()
self.PosTo,self.AngTo=pos,ang
 self.MoveTimer,self.MoveSpeed=CurTime()+spd,spd
 end

 function SENT:StopMove()
self:NextThink(CurTime())
self.PosTo,self.AngTo,self.MoveSpeed,self.MoveTimer=nil,nil,0,0
 end

 function SENT:Think()
do return end

















 end

 function SENT:OnDuplicated()SafeRemoveEntity(self)end
 function SENT:OnRestore()end

 function SENT:Draw()
if self:GetSawed()then
 local clb=-self:GetForward()
local alt=self:GetModel()=="models/w_models/weapons/w_shotgun.mdl"&&12.5||13
 local cl1=clb:Dot(self:LocalToWorld(Vector(alt,0,0)))

local clipping=render.EnableClipping(true)
render.PushCustomClipPlane(clb,cl1)
self:DrawModel()

render.CullMode(MATERIAL_CULLMODE_CW)
self:DrawModel()
render.CullMode(MATERIAL_CULLMODE_CCW)

render.PopCustomClipPlane()
render.EnableClipping(clipping)
else
 self:DrawModel()
end
 end

 scripted_ents.Register(SENT,"sent_xdebr")
end


















































hook.Add("EntityEmitSound","xdebr_ems",function(t)
if IsValid(t.Entity)&&t.Entity.XDEBR_Shell then
 if t.OriginalSoundName&&(t.OriginalSoundName=="physics/plastic/plastic_box_scrape_smooth_loop1.wav"
||t.OriginalSoundName=="physics/plastic/plastic_box_scrape_rough_loop1.wav")then
 return false
 end
 end
end)

net.Receive("xdeshe_S2C_BRMessage",function()
local ent,mes=net.ReadEntity(),util.JSONToTable(net.ReadString())
if IsValid(ent)then local txt=""
for k,v in ipairs(mes)do
 txt=txt..((string.Left(v,1)=="#")&&language.GetPhrase(v)||v)
end
 ent.CL_Message=txt
 ent.CL_Locks={}
end
end)
net.Receive("xdeshe_S2C_BRLock",function()
local ent,mes=net.ReadEntity(),net.ReadString()
if IsValid(ent)then
 ent.CL_Locks={}
local str=string.Explode("",mes)
for i=1,4 do
 ent.CL_Locks[ i]=(str[ i]&&str[ i]=="0")&&0||1
 end
 end
end)

local Mat_Ring,Mat_Arrow,Mat_Shiny=xdeshe.OnceMat("xdeedited/wheel_ring"),xdeshe.OnceMat("widgets/arrow.png"),xdeshe.OnceMat("models/shiny")
local Places={{0,0},{10,0},{20,0},{30,0},{0,10},{10,10},{20,10},{30,10}}

function ENT:Draw()
self:DrawModel()
local pos,ang=LocalToWorld(Vector(0,0,37.5),Angle(0,0,0),self:GetPos(),self:GetAngles())
local scale,eve=0.025,self:GetEvent()
local cps=EyePos()
local alp=math.Clamp(1 -(EyePos():Distance(pos)-96)/144,0,1)
if alp<=0 then return end
 local bol=LocalPlayer():GetNW2Bool("XDEBR_Ready")

local function MyTurn(i)
return self:IsInGame(LocalPlayer())==self:GetTurnP()&&(!i||self:IsInGame(LocalPlayer())==i)
end

 if eve!="finish"then
 local aa,bb,cc=self:GetButton()

cam.Start3D2D(pos,ang,scale)
for i=4,7 do
 if i -3>self:GetMaxPlayers()then continue end
 local a,alo=xdebr_reslot[ i-3]+3,false
 local px,py=math.sin(math.rad(90*a)),math.cos(math.rad(90*a))
if eve!="lobby"then

 for x=1,8 do
 if x>self:GetMaxItems()then break end
 local pps,bus=Places[ x],"P"..(a-3).."I"..tostring(x)
local al4=istable(self.CL_Items)&&IsValid(self.CL_Items[ a-3][ x])
local als=al4&&self.CL_Items[ a-3][ x]:GetIClass()=="knife"&&self.CL_Sawed

 if eve=="starting"then
 surface.SetDrawColor(255,64,0)
elseif eve=="action"&&self:GetUsing()=="adrenaline"then
 if self:IsInGame(LocalPlayer())==self:GetTurnP()then
 if self:IsInGame(LocalPlayer())==i-3||(al4&&self.CL_Items[ a-3][ x]:GetIClass()=="adrenaline")||als then
 surface.SetDrawColor(al4&&Color(255,255,0)||Color(255,64,0))
else
 surface.SetDrawColor(al4&&(aa==bus&&Color(0,192,255)||Color(255,255,255))||Color(255,64,0))
end
 else
 surface.SetDrawColor(al4&&Color(255,255,0)||Color(255,64,0))
end
 elseif eve=="loading"||eve=="shoot"||!MyTurn(i-3)||als then
 surface.SetDrawColor(al4&&Color(255,255,0)||Color(255,64,0))
elseif eve=="action"then
 surface.SetDrawColor(al4&&(aa==bus&&Color(0,192,255)||Color(255,255,255))||Color(255,64,0))
end

 if a%2==0 then
 local col=surface.GetDrawColor()
surface.SetDrawColor(col.r,col.g,col.b,255*alp)
surface.DrawOutlinedRect((-20 -px*30+(a==6&&30-pps[ 1]||pps[ 1]))/scale,(-10 -py*30+(a==6&&10-pps[ 2]||pps[ 2]))/scale,10/scale,10/scale,4)

surface.SetDrawColor(col.r,col.g,col.b,32*alp)
surface.DrawRect((-19.5 -px*30+(a==6&&30-pps[ 1]||pps[ 1]))/scale,(-9.5 -py*30+(a==6&&10-pps[ 2]||pps[ 2]))/scale,9/scale,9/scale)
else
 local col=surface.GetDrawColor()
surface.SetDrawColor(col.r,col.g,col.b,255*alp)
surface.DrawOutlinedRect((-10 -px*30+(a==7&&10-pps[ 2]||pps[ 2]))/scale,(10 -py*30 -(a==7&&30-pps[ 1]||pps[ 1]))/scale,10/scale,10/scale,4)

surface.SetDrawColor(col.r,col.g,col.b,32*alp)
surface.DrawRect((-9.5 -px*30+(a==7&&10-pps[ 2]||pps[ 2]))/scale,(10.5 -py*30 -(a==7&&30-pps[ 1]||pps[ 1]))/scale,9/scale,9/scale)
end
 end
 end

 if self:GetPlayer(i -3)==LocalPlayer()&&eve!="starting"&&eve!="loading"&&eve!="shoot"then
 surface.SetDrawColor(Color(255,255,255,255*alp))local alo=true
 if eve=="action"&&!MyTurn(i-3)then alo=false end
 if alo&&self:GetUsing()==""then
 if aa=="P"..(a-3).."S"then
 if eve=="lobby"then
 surface.SetDrawColor(!bol&&Color(0,255,0,255*alp)||Color(255,0,0,255*alp))
elseif eve=="action"&&MyTurn(i -3)then
 surface.SetDrawColor(Color(0,128,255,255*alp))
end
 end
 if a%2==0 then
 surface.DrawOutlinedRect((-12.5 -px*30)/scale,(-py*45 -2.5)/scale,25/scale,5/scale,8)
else
 surface.DrawOutlinedRect((-2.5 -px*45)/scale,(-py*45 -12.5)/scale,5/scale,25/scale,8)
end
 end
 end
 end
 if eve!="starting"&&eve!="loading"then
 for i=1,4 do
 local a=xdebr_reslot[ i]
if self:GetMaxPlayers()<a||LocalPlayer()!=self:GetPlayer(a)then continue end
 local pos,ang=LocalToWorld(Vector(0,0,37.5)+Angle(0,i*90,0):Forward()*45,Angle(0,90+i*90,0),self:GetPos(),self:GetAngles())
local tx,cl="",Color(255,255,255)

if eve=="lobby"then
 tx,cl=language.GetPhrase("xdeshe."..(bol&&"Ready"||"NotReady")),bol&&Color(0,255,0)||Color(255,0,0)
elseif eve=="action"&&MyTurn(a)&&self:GetUsing()==""then
 tx,cl=language.GetPhrase("xdeshe.Shoot"),Color(255,255,255)
end

 cam.Start3D2D(pos,ang,scale)
draw.SimpleTextOutlined(tx,"xdeshe_Font7",0,0,Color(cl.r,cl.g,cl.b,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0,alp*255))
cam.End3D2D()
end
 end

 if self:IsInGame(LocalPlayer())then
 local pos=self:WorldToLocal(LocalPlayer():GetEyeTrace().HitPos)
if pos.z>37&&pos.z<37.5 then
 surface.DrawCircle(pos.x/scale,-pos.y/scale,48,255,255,255,alp*255)
surface.DrawCircle(pos.x/scale,-pos.y/scale,24,255,255,255,alp*255)
end
 end

 local col=(self:GetPlayer(self:GetTurnP())==LocalPlayer()&&Color(0,192,255)||Color(255,192,0))
surface.SetMaterial(Mat_Ring)
surface.SetDrawColor(col.r,col.g,col.b,192*alp*(eve=="shoot"&&0.5||1))
if eve=="loading"||eve=="action"||eve=="shoot"then
 surface.DrawTexturedRectRotated(0,0,42/scale,42/scale,(self:GetTurnD()&&-1||1)*SysTime()*10)
end

 if(self:GetUsing()=="padlock"||(eve=="shoot"&&self:GetETimer()<=0))&&IsValid(self:GetPlayer(self:GetTurnP()))then
 local ply=self:GetPlayer(self:GetTurnP())
local tar,slo=self:GetTarget(ply)
if ply:IsPlayer()&&IsValid(tar)&&slo then
 local tar,slo=self:GetTarget(ply)
if self:GetUsing()=="padlock"then
 if self.CL_Locks[ slo]&&self.CL_Locks[ slo]==1 then col=Color(255,192,0)end
 self.CL_Message=language.GetPhrase("xdeshe.BR26")..": "..tar:Nick()
end
 local tab={3,1,2,4}slo=tab[ slo]

surface.SetMaterial(Mat_Arrow)
surface.SetDrawColor(col.r,col.g,col.b,192*alp)
surface.DrawTexturedRectRotated(0,0,8/scale,32/scale,slo*90)
end
 end
 cam.End3D2D()

if eve=="action"&&self.CL_Items!=nil then local info=true
 for i=1,4 do
 if!info then continue end
 for x=1,8 do
 if IsValid(self.CL_Items[ i][ x])then
 local item=self.CL_Items[ i][ x]
if aa!="P"..item:GetSlotP().."I"..item:GetSlotI()then continue end
 local icls=item:GetIClass()
local col=(!MyTurn(xdebr_reslot[ i])&&Color(255,128,0)||Color(0,192,255))
if self:GetUsing()=="adrenaline"then
 if self:IsInGame(LocalPlayer())==self:GetTurnP()then
 if self:IsInGame(LocalPlayer())!=xdebr_reslot[ i]&&item:GetIClass()!="adrenaline"then
 col=Color(0,192,255)
else
 col=Color(255,128,0)
end
 else
 col=Color(255,128,0)
end
 end
 if self.CL_Sawed&&item:GetIClass()=="knife"then col=Color(255,128,0)end

 render.SuppressEngineLighting(true)
render.SetBlend(0.2+0.2*math.sin(SysTime()*4))render.SetColorModulation(col.r/255,col.g/255,col.b/255)
render.MaterialOverride(Mat_Shiny)
item:DrawModel()
render.SetBlend(1)render.MaterialOverride()render.SetColorModulation(1,1,1)
render.SuppressEngineLighting(false)

cam.Start2D()
local dat=xdebr_items[ icls]
local pos=(self:LocalToWorld(self:GetItemPos(i,x))):ToScreen()

surface.SetFont("xdeshe_Font3")
local txt,inf=language.GetPhrase(dat.Name),language.GetPhrase(dat.Info)
local w1,h1=surface.GetTextSize(txt)
w1,h1=w1+16,h1+6
 draw.RoundedBox(0,pos.x -w1/2,pos.y -32 -h1/2,w1+4,h1,Color(0,0,0,128))
draw.SimpleTextOutlined(txt,"xdeshe_Font3",pos.x,pos.y -32,Color(col.r,col.g,col.b,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(64,64,64,alp*255))

surface.SetFont("xdeshe_Font2")
w1,h1=surface.GetTextSize(inf)
w1,h1=w1+16,h1+6
 draw.RoundedBox(0,pos.x -w1/2,pos.y+4 -h1/2,w1+4,h1,Color(0,0,0,128))
draw.SimpleTextOutlined(inf,"xdeshe_Font2",pos.x,pos.y+4,Color(192,192,192,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(64,64,64,alp*255))
cam.End2D()

info=false break
 end
 end
 end
 end
 end

 if true then
 local pos,_=LocalToWorld(Vector(0,0,60),Angle(),self:GetPos(),Angle())
local ang=Angle(0,(pos -cps):Angle().yaw+270,90)
local scale,total=0.03,0
 if eve=="lobby"then
 for i=1,4 do if self:GetPlayer(i)!=nil then total=total+1 end end

 cam.Start3D2D(pos,ang,scale)
draw.SimpleTextOutlined(language.GetPhrase(self.PrintName),"xdeshe_Font8",0,-100,Color(255,255,255,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,alp*255))
draw.SimpleTextOutlined(language.GetPhrase("xdeshe.BR27").." [ "..total.." / "..self:GetMaxPlayers().." ]","xdeshe_Font7",0,125,Color(255,255,255,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,alp*255))
cam.End3D2D()
elseif eve=="starting"then
 pos,_=LocalToWorld(Vector(0,0,60+4*self:GetTimer()),Angle(),self:GetPos(),Angle())
local al2=alp*(1-self:GetTimer())
cam.Start3D2D(pos,ang,scale)
draw.SimpleTextOutlined(language.GetPhrase(self.PrintName),"xdeshe_Font8",0,-100,Color(255,255,255,al2*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,al2*255))
draw.SimpleTextOutlined(language.GetPhrase("xdeshe.BR28"),"xdeshe_Font7",0,125,Color(255,255,255,al2*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,al2*255))
cam.End3D2D()
elseif eve=="loading"then
 local an1,an2=math.min(1,self:GetTimer()/0.2),math.Clamp((self:GetTimer()-0.8)/0.2,0,1)
local al2=alp*an1*(an2!=1&&1-an2||an2)

cam.Start3D2D(pos,ang,scale)
draw.SimpleTextOutlined("- "..language.GetPhrase("xdeshe.BR29").." "..self:GetRound().." -","xdeshe_Font7",0,-100,Color(255,255,255,al2*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,al2*255))
if self:GetShellDead()>0&&self:GetShellLive()>0 then
 local ded,liv=self:GetShellDead(),self:GetShellLive()
draw.SimpleTextOutlined(liv.." "..language.GetPhrase("xdeshe.BR30")..", "..ded.." "..language.GetPhrase("xdeshe.BR31"),"xdeshe_Font7",0,50,Color(255,255,255,al2*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,al2*255))

surface.SetFont("xdeshe_Font8")
local x1,_=surface.GetTextSize("●")local tot,txt=ded+liv,""
for i=1,tot do txt=txt.."●"end local x2,_=surface.GetTextSize(txt)
for i=1,liv do
 draw.SimpleTextOutlined("●","xdeshe_Font8",-x2/2+x1*(i-1)-x2/2*(1-an1),175+200*an2,Color(255,0,0,al2*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,8,Color(128,0,0,al2*255))
end
 for i=1,ded do
 draw.SimpleTextOutlined("●","xdeshe_Font8",-x2/2+x1*(liv+(i -1))+x2/2*(1-an1),175+200*an2,Color(0,128,255,al2*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,8,Color(0,64,128,al2*255))
end
 end
 cam.End3D2D()
elseif eve=="action"then
 pos,_=LocalToWorld(Vector(0,0,60),Angle(),self:GetPos(),Angle())
local ply=self:GetPlayer(self:GetTurnP())
local tx,cl,t2="",Color(255,255,255),self.CL_Message
 if IsValid(ply)then
 if ply!=LocalPlayer()then
 tx,cl=(ply:Nick()..language.GetPhrase("xdeshe.BR32")),Color(255,128,0)
else
 tx,cl=language.GetPhrase("xdeshe.BR33"),Color(0,128,255)
end
 end
 cam.Start3D2D(pos,ang,scale)
draw.SimpleTextOutlined(tx,"xdeshe_Font7",0,-100,Color(cl.r,cl.g,cl.b,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,alp*255))
draw.SimpleTextOutlined(t2,"xdeshe_Font7",0,40,Color(255,255,255,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,alp*255))
cam.End3D2D()
elseif eve=="shoot"&&!self:GetShot()then
 pos,_=LocalToWorld(Vector(0,0,60),Angle(),self:GetPos(),Angle())
local ply=self:GetPlayer(self:GetTurnP())
local tx,cl=language.GetPhrase("xdeshe.BR34"),Color(0,128,255)
local t2,c2="",Color(255,255,255)
if ply!=LocalPlayer()then
 tx,cl=(ply:Nick().." "..language.GetPhrase("xdeshe.BR35")),Color(255,128,0)
else
 local tar=self:GetTarget(ply)
if IsValid(tar)then
 t2,c2=tar:Nick(),tar==ply&&Color(255,128,0)||Color(255,255,255)
end
 end

 cam.Start3D2D(pos,ang,scale)
draw.SimpleTextOutlined(tx,"xdeshe_Font7",0,-100,Color(cl.r,cl.g,cl.b,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,alp*255))
draw.SimpleTextOutlined(t2,"xdeshe_Font7",0,40,Color(c2.r,c2.g,c2.b,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,alp*255))
cam.End3D2D()
elseif eve=="finish"then
 local an1,an2=math.min(1,self:GetTimer()/0.2),math.Clamp((self:GetTimer()-0.8)/0.2,0,1)
local al1,al2=alp*an1,alp*an1*(an2!=1&&1-an2||an2)

cam.Start3D2D(pos,ang,scale)
draw.SimpleTextOutlined(language.GetPhrase(self.PrintName),"xdeshe_Font8",0,-100,Color(255,255,255,al1*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,al1*255))
if self:GetUsing()!=""then
 local shi=0.5*math.sin(SysTime()*6)+0.5
 draw.SimpleTextOutlined(language.GetPhrase("xdeshe.BR36")..": "..self:GetUsing(),"xdeshe_Font8",0,175+200*an2,Color(255,255,0,al2*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(255*shi,128*shi,0,al2*255))
end
 cam.End3D2D()
end
 end

 if eve!="finish"then
 cam.IgnoreZ(true)
for i=1,4 do
 local a=xdebr_reslot[ i]
if self:GetMaxPlayers()<a then continue end
 local pos,_=LocalToWorld(Vector(0,0,44)+self:LocalToWorldAngles(Angle(0,i*90,0)):Forward()*64,Angle(),self:GetPos(),Angle())
local ang=Angle(0,(pos -cps):Angle().yaw+270,90)
if LocalPlayer()==self:GetPlayer(a)then
 pos,ang=pos+LocalPlayer():GetForward()*10,Angle(0,LocalPlayer():GetAngles().yaw -90,60)
scale=scale/2
 end

 local t1,t2,c1,c2,fo="","",Color(255,128,0),Color(0,0,0),"xdeshe_Font9"
cam.Start3D2D(pos,ang,scale)
local ply=self:GetPlayer(a)
if eve=="lobby"then
 if IsValid(ply)then
 t1,c1,fo=ply:Nick(),Color(255,255,255),"xdeshe_Font8"
if ply!=LocalPlayer()then t2=language.GetPhrase("xdeshe."..(ply:GetNW2Bool("XDEBR_Ready")&&"Ready"||"NotReady"))end
 c2=(ply:GetNW2Bool("XDEBR_Ready")&&Color(0,255,0)||Color(255,0,0))
end
 else
 local def=false
 if eve=="action"then def=true
 elseif eve=="shoot"then
 local pl2=self:GetPlayer(self:GetTurnP())
if!self:GetShot()&&IsValid(pl2)&&pl2:IsPlayer()&&self:GetTarget(pl2)==ply then
 if IsValid(ply)&&ply:GetNW2Int("XDEBR_Health")>0 then
 t2,c2,fo="❤ "..ply:GetNW2Int("XDEBR_Health").." / "..self:GetTotalHealth(),Color(0,255,255),"xdeshe_Font8"
else t1,t2="",""end
 else def=true end
 end
 if def then
 if IsValid(ply)then
 t1,c1=ply:Nick(),self:GetTurnP()==a&&Color(255,255,0)||Color(255,255,255)
if ply:GetNW2Int("XDEBR_Health")>0 then
 t2,c2,fo="❤ "..ply:GetNW2Int("XDEBR_Health").." / "..self:GetTotalHealth(),Color(0,255,255),"xdeshe_Font7"
else t1,t2,c1="","",Color(255,0,0)end
 end
 end
 end
 draw.SimpleTextOutlined(t1,"xdeshe_Font7",0,0,Color(c1.r,c1.g,c1.b,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0,alp*255))
draw.SimpleTextOutlined(t2,fo,0,120,Color(c2.r,c2.g,c2.b,alp*255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0,alp*255))
cam.End3D2D()
end
 cam.IgnoreZ(false)
end
end

if true then local eff="xdeshe_shotgun"
local EFFECT={}
function EFFECT:Init(data)
local Ori,Nor,Sta,Mag=data:GetOrigin(),data:GetNormal(),data:GetStart(),math.min(3,math.Round(data:GetMagnitude()))
local emitter=ParticleEmitter(Ori)
if emitter:IsValid()then
 for i=1,16 do
 local particle=emitter:Add("particle/particle_noisesphere",Ori+VectorRand():GetNormalized()*8+Nor*math.random(0,8))
local Size=math.Rand(6,12)
particle:SetVelocity(VectorRand():GetNormalized()*16+Vector(0,0,16))
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(1,2))
particle:SetStartAlpha(192)
particle:SetEndAlpha(0)
particle:SetStartSize(Size)
particle:SetEndSize(Size*2)
particle:SetAirResistance(16)
particle:SetGravity(Vector(0,0,-16))
particle:SetRollDelta(math.Rand(-1,1))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(36,36,36)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 for i=1,24 do
 local particle=emitter:Add("sprites/flamelet"..math.random(1,5),Ori)
local Size=math.Rand(16,24)
particle:SetVelocity(Nor*math.random(0,128))
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.15,0.3))
particle:SetStartAlpha(32)
particle:SetEndAlpha(0)
particle:SetStartSize(Size)
particle:SetEndSize(0)
particle:SetAirResistance(16)
particle:SetGravity(Vector(0,0,-16))
particle:SetRollDelta(math.Rand(-1,1))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(255,255,255)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 for i=1,math.random(2,4)do
 local particle=emitter:Add("particles/fire_glow",Ori)
local Size=math.Rand(12,16)*Mag
 particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.2,0.4))
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(Size)
particle:SetEndSize(Size*2)
particle:SetAirResistance(16)
particle:SetGravity(Vector(0,0,0))
particle:SetRollDelta(math.Rand(-2,2))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(255,255,192)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 for i=1,1 do
 local particle=emitter:Add("particle/warp5_warp",Ori)
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.2,0.4))
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(0)
particle:SetEndSize(math.Rand(12,16)*Mag)
particle:SetAirResistance(16)
particle:SetGravity(Vector(0,0,0))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(255,255,255)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 for i=1,8*Mag do
 local particle=emitter:Add("effects/spark",Ori)
local Size=math.Rand(16,24)
particle:SetVelocity(VectorRand():GetNormalized()*16*Mag+Nor*128)
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.15,0.3))
particle:SetStartAlpha(32)
particle:SetEndAlpha(0)
particle:SetStartSize(Size/2)
particle:SetEndSize(0)
particle:SetStartLength(Size*4)
particle:SetEndLength(Size*4)
particle:SetAirResistance(16)
particle:SetRollDelta(math.Rand(-1,1))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(255,255,255)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 for i=1,16*Mag do
 local particle=emitter:Add("particle/fire",Ori)
local Size=math.Rand(8,12)
particle:SetVelocity(VectorRand():GetNormalized()*128)
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.15,0.3))
particle:SetStartAlpha(32)
particle:SetEndAlpha(0)
particle:SetStartSize(Size)
particle:SetEndSize(0)
particle:SetAirResistance(16)
particle:SetGravity(Vector(0,0,-128))
particle:SetRollDelta(math.Rand(-3,3))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(255,192,64)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end

 for x=1,Mag do
 local rps=VectorRand():GetNormalized()*math.Rand(-8,8)
for i=1,8 do
 local particle=emitter:Add("effects/splash2",Sta+rps+VectorRand():GetNormalized()*4)
particle:SetVelocity(VectorRand():GetNormalized()*8)
local Size=math.Rand(4,8)
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.5,1))
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(Size)
particle:SetEndSize(Size*2)
particle:SetAirResistance(16)
particle:SetRollDelta(math.Rand(-1,1))
particle:SetGravity(Vector(0,0,-8)+VectorRand():GetNormalized()*4)
particle:SetColor(64,0,0)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 for i=1,16 do
 local particle=emitter:Add("effects/splash1",Sta+rps)
particle:SetVelocity(VectorRand():GetNormalized()*32+Vector(0,0,16))
local Size=math.Rand(3,6)
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(1,2))
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(Size/2)
particle:SetEndSize(0)
particle:SetStartLength(Size*2)
particle:SetEndLength(Size)
particle:SetAirResistance(16)
particle:SetRollDelta(math.Rand(-1,1))
particle:SetGravity(Vector(0,0,-32))
particle:SetColor(64,0,0)
particle:SetCollide(true)
particle:SetBounce(0.5)
particle:SetLighting(false)
end
 end

 local lit=DynamicLight(self:EntIndex())
if lit then
 lit.pos=Ori
 lit.r=255
 lit.g=192
 lit.b=64
 lit.brightness=2
 lit.Decay=2048
 lit.Size=512*Mag
 lit.DieTime=CurTime()+1
 end

 emitter:Finish()
end
 end
 function EFFECT:Think()return false end
 function EFFECT:Render()end
 effects.Register(EFFECT,eff)
end

if true then local nam="xdeshe_shell"
local EFFECT={}
function EFFECT:Init(data)
local Ori,Blk,Ang,Nor=data:GetOrigin(),data:GetMagnitude()==2,data:GetAngles(),data:GetNormal()
self.Entity:SetPos(Ori)self.Entity:SetAngles(Ang)
self.Entity:SetModel("models/xdeedited/br_shell.mdl")
self.Entity:PhysicsInitBox(self.Entity:OBBMins()*0.5,self.Entity:OBBMaxs()*0.5)
self.Entity:SetRenderMode(RENDERMODE_TRANSALPHA)
self.Entity:SetCollisionBounds(self.Entity:OBBMins()*0.5,self.Entity:OBBMaxs()*0.5)
self.Entity:SetCollisionGroup(COLLISION_GROUP_WEAPON)
self.Entity:SetModelScale(0.5)self.Entity.XDEBR_Shell=true
 if Blk then self.Entity:SetSkin(1)end self.Entity.XDEBR_Blank=Blk

 local phys=self.Entity:GetPhysicsObject()
if IsValid(phys)then
 phys:SetMaterial("gmod_silent")
phys:SetMass(10)
phys:Wake()
phys:EnableMotion(true)
phys:SetAngles(Ang)
phys:SetVelocity(Nor*64+VectorRand():GetNormalized()*16+Vector(0,0,128))
end
 self.LifeTime=CurTime()+math.Rand(4,6)
self.LifeAlp=255
 self.XDE_Allow=true

 local col=Blk&&Color(0,128,255)||Color(255,64,0)
local emitter=ParticleEmitter(Ori)
if emitter:IsValid()then
 for i=1,1 do
 local particle=emitter:Add("particles/fire_glow",Ori)
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.25,0.5))
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(6)
particle:SetEndSize(24)
particle:SetRollDelta(math.Rand(-2,2))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(col.r,col.g,col.b)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 emitter:Finish()
end
 end
 function EFFECT:PhysicsCollide(data)
if data.Speed>60&&data.DeltaTime>0.2 then
 sound.Play("Bounce.ShotgunShell",data.HitPos,75,math.random(95,105),0.6)
end

 local phys=self.Entity:GetPhysicsObject()
local LastSpeed=math.max(data.OurOldVelocity:Length(),data.Speed)
local NewVelocity=phys:GetVelocity():GetNormalized()
LastSpeed=math.max(NewVelocity:Length(),LastSpeed)
local TargetVelocity=NewVelocity*LastSpeed*0.9
 timer.Simple(0,function()
if IsValid(self)&&IsValid(phys)then
 phys:SetVelocity(TargetVelocity)
end
 end)
end
 function EFFECT:Think()
if!self.XDE_Allow then return false end local own=self.Entity
 if self.LifeTime<CurTime()then
 self.LifeAlp=Lerp(0.05,self.LifeAlp,0)
self.Entity:SetColor(Color(own:GetColor().r,own:GetColor().g,own:GetColor().b,self.LifeAlp))
if self.LifeAlp<=1 then
 if self.Emitter then self.Emitter:Finish()end
 return false
 end
 end
 return true
 end
 function EFFECT:Render()
if self.XDE_Allow then self.Entity:DrawModel()end
 end
 effects.Register(EFFECT,nam)
end

if true then local eff="xdeshe_congrats"
local EFFECT={}
function EFFECT:Init(data)
local Ori=data:GetOrigin()
sound.Play("garrysmod/balloon_pop_cute.wav",Ori,70,math.random(180,220),0.2)
local col=HSVToColor((CurTime()*100)%360,1,1)

local emitter=ParticleEmitter(Ori)
if emitter:IsValid()then
 for i=1,math.random(2,4)do
 local particle=emitter:Add("particles/fire_glow",Ori)
local Size=math.Rand(8,16)
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.25,0.5))
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(Size)
particle:SetEndSize(Size*3)
particle:SetAirResistance(16)
particle:SetGravity(Vector(0,0,0))
particle:SetRollDelta(math.Rand(-2,2))
particle:SetRoll(math.Rand(0,360))
particle:SetColor(col.r,col.g,col.b)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end
 for i=1,32 do
 local col=HSVToColor((CurTime()*100+i*5)%360,1,1)
local particle=emitter:Add("effects/spark",Ori)
local Size=math.Rand(8,16)
particle:SetVelocity(VectorRand():GetNormalized()*math.random(16,48)+Vector(0,0,16))
particle:SetLifeTime(0)
particle:SetDieTime(math.Rand(0.5,2))
particle:SetStartAlpha(32)
particle:SetEndAlpha(0)
particle:SetStartSize(Size/2)
particle:SetEndSize(0)
particle:SetAirResistance(16)
particle:SetRollDelta(math.Rand(-2,2))
particle:SetRoll(math.Rand(0,360))
particle:SetGravity(Vector(0,0,-32))
particle:SetColor(col.r,col.g,col.b)
particle:SetCollide(true)
particle:SetBounce(0.1)
particle:SetLighting(false)
end

 local lit=DynamicLight(self:EntIndex())
if lit then
 lit.pos=Ori
 lit.r=col.r
 lit.g=col.g
 lit.b=col.b
 lit.brightness=2
 lit.Decay=2048
 lit.Size=512
 lit.DieTime=CurTime()+1
 end

 emitter:Finish()
end
 end
 function EFFECT:Think()return false end
 function EFFECT:Render()end
 effects.Register(EFFECT,eff)
end
