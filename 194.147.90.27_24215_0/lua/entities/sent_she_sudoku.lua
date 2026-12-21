-- oink.industries
-- lua source: lua/entities/sent_she_sudoku.lua
do
 net.Receive("xdeshe_S2C_Sudoku",function()
local ent,pos,num=net.ReadEntity(),net.ReadFloat(),net.ReadFloat()
pos=math.Round(pos)num=math.Round(num)
if IsValid(ent)&&ent:GetClass()=="sent_she_sudoku"then
 ent.XDE_DataCL[ pos]=num
 end
 end)
net.Receive("xdeshe_S2C_SudokuFull",function()
local ent,ful=net.ReadEntity(),util.JSONToTable(net.ReadString())
if IsValid(ent)&&ent:GetClass()=="sent_she_sudoku"then
 ent.XDE_DataCL=ful
 end
 end)


















end
local xdesd_diffs={"xdeshe.Sudoku6","xdeshe.Sudoku7","xdeshe.Sudoku8","xdeshe.Sudoku9"}local xdesd_blnks={43,48,53,57}
local xdesd_base={1,2,3,4,5,6,7,8,9,4,5,6,7,8,9,1,2,3,7,8,9,1,2,3,4,5,6,2,3,1,5,6,4,8,9,7,5,6,4,8,9,7,2,3,1,8,9,7,2,3,1,5,6,4,3,1,2,6,4,5,9,7,8,6,4,5,9,7,8,3,1,2,9,7,8,3,1,2,6,4,5}

AddCSLuaFile()

ENT.PrintName="#sent_she_sudoku"
ENT.Category="#spawnmenu.category.fun_games"
ENT.Author="LemonCola3424"
ENT.Spawnable=true
ENT.Base="base_gmodentity"
ENT.RenderGroup=RENDERGROUP_OPAQUE
 do
 ENT.XDE_Lerp=0
 ENT.XDE_DataCL={}




end
function ENT:SetupDataTables()
self:NetworkVar("Int",1,"XDE_DF")
self:NetworkVar("Int",2,"XDE_NM")
self:NetworkVar("Int",3,"XDE_TM")
self:NetworkVar("Bool",0,"XDE_PS")
self:NetworkVar("Bool",1,"XDE_FN")
self:NetworkVar("Bool",2,"XDE_NG")
self:NetworkVar("Entity",0,"XDE_OW")
do
 self:NetworkVarNotify("XDE_NG",function(self,name,old,new)
if old==new then return end
 self.XDE_Lerp=SysTime()+0.25
 end)












end
end
function ENT:SpawnFunction(ply,tr,ClassName)
if!ply:CheckLimit("minigames")then
 return
 end

 if!tr.Hit then return end
 local ent=ents.Create(ClassName)
ply:AddCount("minigames",ent)
ent:SetPos(tr.HitPos+tr.HitNormal)
ent:SetAngles(Angle(45,ply:EyeAngles().yaw+180,0))
ent:Spawn()
ent:Activate()
ent:SetXDE_OW(ply)
xdeshe.HelperNote(ply,"sent_sudoku",{"#xdeshe.Sudoku1"})

return ent
end
function ENT:Initialize()
do return end











end
function ENT:RefreshData()self.NextUse=0 end
function ENT:OnDuplicated()self:RefreshData()end
function ENT:OnRestore()end
function ENT:OnTakeDamage(dmg)
self:TakePhysicsDamage(dmg)self:RemoveAllDecals()
if!IsValid(dmg:GetAttacker())||!dmg:GetAttacker():IsPlayer()then return end
 self:TouchBoard(dmg:GetDamagePosition(),dmg:GetAttacker())
end
function ENT:Use(act)
if!IsValid(act)||!act:IsPlayer()||!act:Alive()||act:GetUseEntity()!=self then return end
 self:TouchBoard(act:GetEyeTrace().HitPos,act)
end
function ENT:Think()
do
 self:NextThink(CurTime()+0.5)
if table.IsEmpty(self.XDE_DataCL)then
 net.Start("xdeshe_C2S_SudokuNeed")
net.WriteEntity(self)
net.SendToServer()
end





 end
 return true
end
function ENT:XDESD_GetCube(xx,yy)
return xx+(yy -1)*9
end
function ENT:XDESD_GetPos(num)
local shu=(math.ceil(num/9)-1)
local heng=math.ceil(num -shu*9)
return heng,shu+1
end
function ENT:XDESD_Heng(num)
local shu=(math.ceil(num/9)-1)*9
 return{shu+1,shu+2,shu+3,shu+4,shu+5,shu+6,shu+7,shu+8,shu+9}
end
function ENT:XDESD_Shu(num)
local shu=(math.ceil(num/9)-1)*9 local heng=num -shu
 return{heng,heng+9,heng+18,heng+27,heng+36,heng+45,heng+54,heng+63,heng+72}
end
function ENT:XDESD_Cube(num)
local shu=(math.ceil(num/9)-1)*9
 local heng=math.ceil((num -shu)/3)
shu=math.ceil(math.ceil((shu+1)/9)/3)
local star=1+(heng-1)*3+(shu-1)*27
 return{star,star+1,star+2,star+9,star+10,star+11,star+18,star+19,star+20}
end
function ENT:XDESD_Rule(num)
local shu=(math.ceil(num/9)-1)*9 local heng=num -shu local tb={}
table.Add(tb,{shu+1,shu+2,shu+3,shu+4,shu+5,shu+6,shu+7,shu+8,shu+9})
table.Add(tb,{heng,heng+9,heng+18,heng+27,heng+36,heng+45,heng+54,heng+63,heng+72})
heng=math.ceil(heng/3)shu=math.ceil(math.ceil((shu+1)/9)/3)
local star=1+(heng-1)*3+(shu-1)*27
 table.Add(tb,{star,star+1,star+2,star+9,star+10,star+11,star+18,star+19,star+20})
return tb
end
function ENT:XDESD_Generate(dif)
do return end
















































end
function ENT:TouchBoard(pos,ply)
if self.NextUse>CurTime()then return end self.NextUse=CurTime()+0.2
 local pp=self:WorldToLocal(pos)
local function InBox(xa,ya,xb,yb)
return(pp.x>=xa&&pp.x<=xb&&pp.y>=ya&&pp.y<=yb)
end if!InBox(-23,-47,23,47)then return end
 if InBox(-22.4,0,-17.4,22.5)&&!self:GetXDE_FN()then
 self:SetXDE_PS(!self:GetXDE_PS())
self:EmitSound("buttons/button16.wav",70,100,0.75,CHAN_STATIC)
return
 end
 if!self:GetXDE_NG()then
 for i=1,9 do if self:GetXDE_FN()||self:GetXDE_PS()then break end
 local heng=math.ceil(i/3)-1
 local shu=i -heng*3 -1
 if InBox(-16.4+heng*10.5,15.5*shu,-16.4+heng*10.5+10,15.5*shu+15)then
 self:EmitSound("buttons/button15.wav",70,100,0.75,CHAN_STATIC)
self:SetXDE_NM(self:GetXDE_NM()==i&&0||i)
return
 end
 end
 else
 for i=1,#xdesd_diffs do
 if InBox(-16.4+(i-1)*6.3,0,5.8 -16.4+(i-1)*6.3,46)then
 self:SetXDE_DF(0)self:SetXDE_DF(i)
self:EmitSound("buttons/button1.wav",70,100,0.75,CHAN_STATIC)
break
 end
 end
 end
 if InBox(-22.4,-46.4,22.4,-1.5)&&!self:GetXDE_FN()then
 if self:GetXDE_PS()then
 self:SetXDE_PS(false)
self:EmitSound("buttons/button16.wav",70,100,0.75,CHAN_STATIC)
return
 else
 local heng=10 -(1 -math.ceil((pp.y+1.4)/46*9))
local shu=(math.ceil((pp.x+22.4)/44.8*9))
local num=self:XDESD_GetCube(heng,shu)
if self.XDE_DataTM[ num]<0 then
 self.XDE_DataTM[ num]=0
 self:EmitSound("weapons/ar2/ar2_empty.wav",70,100,0.75,CHAN_STATIC)
net.Start("xdeshe_S2C_Sudoku")
net.WriteEntity(self)
net.WriteFloat(num)
net.WriteFloat(0)
net.Broadcast()
return
 elseif self:GetXDE_NM()>0 then
 if self.XDE_DataTM[ num]>0 then
 self:EmitSound("buttons/button10.wav",70,100,0.75,CHAN_STATIC)
return
 end
 for k,v in pairs(self:XDESD_Rule(num))do
 if math.abs(self.XDE_DataTM[ v])==self:GetXDE_NM()then
 self:EmitSound("buttons/button10.wav",70,100,0.75,CHAN_STATIC)
return
 end
 end local win=true
 self.XDE_DataTM[ num]=-self:GetXDE_NM()
for i=1,81 do if self.XDE_DataTM[ i]==0 then win=false break end end
 if win then
 if badges&&self:GetXDE_TM()<300 then
 ply:AddBadgeProgress("sudoku_master",1)
end

 net.Start("xdeshe_S2C_SudokuFull")
net.WriteEntity(self)
net.WriteString(util.TableToJSON(self.XDE_DataTM))
net.Broadcast()
self:SetXDE_FN(true)self:SetXDE_NM(0)self:SetXDE_PS(0)
self:EmitSound("garrysmod/save_load"..math.random(1,4)..".wav",75,100,0.75,CHAN_STATIC)
else
 self:EmitSound("weapons/ar2/ar2_empty.wav",70,100,0.75,CHAN_STATIC)
net.Start("xdeshe_S2C_Sudoku")
net.WriteEntity(self)
net.WriteFloat(num)
net.WriteFloat(-self:GetXDE_NM())
net.Broadcast()
end
 end
 end
 end
 if InBox(15.6,0,22.5,46)then
 self:EmitSound("buttons/button15.wav",70,100,0.75,CHAN_STATIC)
self:SetXDE_NG(!self:GetXDE_NG())
return
 end
end


function ENT:Draw()
self:DrawModel()
if EyePos():Distance(self:GetPos())<=128 then
 local pp,aa=LocalToWorld(Vector(0,0,1.75),Angle(0,90,0),self:WorldSpaceCenter(),self:GetAngles())
local mul=10 cam.Start3D2D(pp,aa,1/mul)local aim,all,num={},false,0
 local tune=render.GetToneMappingScaleLinear()
render.SetToneMappingScaleLinear(Vector(0.8,0,0))
local pp=self:WorldToLocal(LocalPlayer():GetEyeTrace().HitPos)
local function InBox(xa,ya,xb,yb)
return(pp.x>=xa&&pp.x<=xb&&pp.y>=ya&&pp.y<=yb)
end
 if LocalPlayer():GetEyeTrace().Entity==self then
 if InBox(-23,-47,23,47)then all=true
 if InBox(-22.4,-46.4,22.4,-1.5)then
 local heng=10 -(1 -math.ceil((pp.y+1.4)/46*9))
local shu=(math.ceil((pp.x+22.4)/44.8*9))
num=self:XDESD_GetCube(heng,shu)
for k,v in pairs(self:XDESD_Rule(num))do if aim[ v]then continue end aim[ v]=0 end
 end
 end
 end
 local inb=InBox(-22.4,0,-17.4,22.5)
local col=(inb&&Color(226,235,243)||Color(187,222,251))
draw.RoundedBox(0,-47*mul,-23*mul,94*mul,46*mul,Color(255,255,255))
draw.RoundedBox(0,0,-22.4*mul,22.5*mul,5*mul,col)
draw.RoundedBox(0,23.5*mul,-22.4*mul,22.5*mul,5*mul,Color(187,222,251))
local tim=self:GetXDE_TM()
local mii=math.floor(tim/60)local sec=(tim -mii*60)
local hou=math.floor(mii/60)mii=mii -hou*60
 local str=tim>=86400&&language.GetPhrase("xdeshe.Sudoku2")||xdeshe.SNum(hou)..":"..xdeshe.SNum(mii)..":"..xdeshe.SNum(sec)
local pau=(self:GetXDE_FN()||self:GetXDE_PS())
draw.SimpleTextOutlined(str,"xdeshe_Font2",6.25*mul,-19.8*mul,pau&&Color(50,90,175)||Color(255,255,255),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,1,Color(0,0,0))
draw.SimpleTextOutlined(language.GetPhrase("xdeshe.Difficulty")..": "..language.GetPhrase(xdesd_diffs[ self:GetXDE_DF()]||"???"),"xdeshe_Font2",(11.25+23.5)*mul,-19.8*mul,Color(255,255,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0))
draw.NoTexture()surface.SetDrawColor(255,255,255)xdeshe.Circle(3*mul,-19.9*mul,2*mul,32)
draw.SimpleText(pau&&"▷"||"▶","xdeshe_Font10",3.2*mul,-20*mul,col,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
local ler=math.Clamp((self.XDE_Lerp -SysTime())/0.25,0,1)
if!self:GetXDE_NG()then ler=1-ler end
 if self:GetXDE_NG()||self.XDE_Lerp>SysTime()then local alp=(1-ler)*255
 for i=1,#xdesd_diffs do
 local inb=InBox(-16.4+(i-1)*6.3,0,5.8 -16.4+(i-1)*6.3,46)
draw.RoundedBox(0,0,-16.4*mul+(i-1)*6.3*mul,46*mul,5.8*mul,inb&&Color(226,235,243,alp)||Color(187,222,251,alp))
surface.SetDrawColor(255,255,255,alp)xdeshe.Circle(3*mul,-16.4*mul+(i-1)*6.3*mul+2.9*mul,2.5*mul,32)
draw.SimpleText(i,"xdeshe_Font10",3*mul,-16.2*mul+(i-1)*6.3*mul+2.9*mul,Color(187,222,251,alp),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
draw.SimpleTextOutlined(language.GetPhrase(xdesd_diffs[ i]),"xdeshe_Font3",7*mul,-16.4*mul+(i-1)*6.3*mul+3*mul,Color(255,255,255,alp),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,1,Color(0,0,0,alp))
draw.SimpleTextOutlined("-","xdeshe_Font3",24*mul,-16.4*mul+(i-1)*6.3*mul+3*mul,Color(255,255,255,alp),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,1,Color(0,0,0,alp))
draw.SimpleTextOutlined(language.GetPhrase(xdesd_blnks[ i]).." "..language.GetPhrase("xdeshe.Sudoku3"),"xdeshe_Font3",29*mul,-16.4*mul+(i-1)*6.3*mul+3*mul,Color(255,255,255,alp),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,1,Color(0,0,0,alp))
end
 end
 if!self:GetXDE_NG()||self.XDE_Lerp>SysTime()then local alp=ler*255
 for i=1,9 do
 local heng=math.ceil(i/3)-1
 local shu=i -heng*3 -1
 local inb=InBox(-16.4+heng*10.5,15.5*shu,-16.4+heng*10.5+10,15.5*shu+15)
local col=(self:GetXDE_NM()==i&&Color(50,90,175,alp)||Color(255,255,255,alp))
draw.RoundedBox(0,15.5*mul*shu,-16.4*mul+heng*10.5*mul,15*mul,10*mul,inb&&Color(226,235,243,alp)||Color(187,222,251,alp))
draw.SimpleTextOutlined(i,"xdeshe_Font9",15.5*mul*shu+7.5*mul,-16.4*mul+heng*10.5*mul+5*mul,col,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0,alp))
end
 end
 local inb=InBox(15.6,0,22.5,46)
draw.RoundedBox(0,0,15.6*mul,46*mul,6.9*mul,inb&&Color(226,235,243)||(self:GetXDE_NG()&&Color(187,222,251)||(self:GetXDE_FN()&&Color(128,255,128)||Color(50,90,175))))
draw.SimpleTextOutlined(language.GetPhrase("xdeshe.Sudoku"..(self:GetXDE_FN()&&"4"||"5")),"xdeshe_Font3",15.5*mul*1+7.5*mul,19*mul,self:GetXDE_NG()&&Color(50,90,175)||Color(255,255,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0))
local tab,noo=self.XDE_DataCL,false
 if self:GetXDE_PS()&&!self:GetXDE_FN()then
 surface.SetDrawColor(50,90,175)xdeshe.Circle((-4.65*mul+15*1.5)*mul,(-2.25*mul+15*1.5)*mul,6*mul,32)
draw.SimpleText("▶","xdeshe_Font7",(-4.65*mul+15*1.5+0.5)*mul,(-2.25*mul+15*1.5 -0.5)*mul,Color(255,255,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
else
 for i=1,81 do
 local shu=math.ceil(i/9)local heng=i -(shu -1)*9
 surface.SetDrawColor(128,128,128)surface.DrawOutlinedRect((-4.65*mul+5*(heng -1))*mul,(-2.25*mul+5*(shu -1))*mul,5*mul,5*mul)
if self:GetXDE_FN()then
 surface.SetDrawColor(128,255,128)
surface.DrawRect((-4.65*mul+5*(heng -1))*mul+2,(-2.25*mul+5*(shu -1))*mul+2,5*mul -4,5*mul -4)
elseif num!=i&&aim[ i]==0 then
 local col=Color(226,235,243)
if self:GetXDE_NM()>0&&tab[ i]&&math.abs(tab[ i])==self:GetXDE_NM()then col=Color(255,128,128)noo=true end
 if num==i&&!tab[ i]then col=(noo&&Color(255,128,128)||Color(187,222,251))end
 surface.SetDrawColor(col)
surface.DrawRect((-4.65*mul+5*(heng -1))*mul+2,(-2.25*mul+5*(shu -1))*mul+2,5*mul -4,5*mul -4)
end
 if tab[ i]&&tab[ i]!=0&&(tab[ i]>0||num!=i||self:GetXDE_FN())then
 local col=(tab[ i]<0&&Color(50,90,175)||Color(255,255,255))
draw.SimpleTextOutlined(math.abs(tab[ i]),"xdeshe_Font3",(-4.4*mul+5*(heng -1))*mul,(-1.99*mul+5*(shu -1))*mul,col,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0))
end
 end
 if!self:GetXDE_FN()&&num&&num!=0&&tab[ num]&&tab[ num]<=0 then
 surface.SetDrawColor(noo&&Color(255,128,128)||(self:GetXDE_NM()>0&&Color(187,222,251)||Color(226,235,243)))
local shu=math.ceil(num/9)local heng=num -(shu -1)*9
 surface.DrawRect((-4.65*mul+5*(heng -1))*mul+2,(-2.25*mul+5*(shu -1))*mul+2,5*mul -4,5*mul -4)
if tab[ num]&&tab[ num]!=0 then
 draw.SimpleTextOutlined(math.abs(tab[ num]),"xdeshe_Font3",(-4.4*mul+5*(heng -1))*mul,(-1.99*mul+5*(shu -1))*mul,Color(187,222,251),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0))
end
 end
 end
 for i=1,9 do
 local shu=math.ceil(i/3)local heng=i -(shu -1)*3
 surface.SetDrawColor(0,0,0)surface.DrawOutlinedRect((-4.65*mul+15*(heng -1))*mul,(-2.25*mul+15*(shu -1))*mul,15*mul,15*mul)
end
 if all then
 draw.SimpleTextOutlined("○","xdeshe_Font3",pp.y*mul,pp.x*mul -mul/2,Color(255,255,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,1,Color(0,0,0))
end
 render.SetToneMappingScaleLinear(tune)
cam.End3D2D()
end
end
