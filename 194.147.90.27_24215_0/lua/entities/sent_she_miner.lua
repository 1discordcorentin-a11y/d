-- oink.industries
-- lua source: lua/entities/sent_she_miner.lua
local xdems_cols









do
 net.Receive("xdeshe_S2C_Miner",function()
local ent,pos,num=net.ReadEntity(),math.Round(net.ReadFloat()),math.Round(net.ReadFloat())
if IsValid(ent)&&ent:GetClass()=="sent_she_miner"then
 ent.XDE_DataCL[ pos]=num
 end
 end)
net.Receive("xdeshe_S2C_MinerFlag",function()
local ent,pos,flg=net.ReadEntity(),math.Round(net.ReadFloat()),net.ReadBool()
if IsValid(ent)&&ent:GetClass()=="sent_she_miner"&&(!ent.XDE_DataCL[ pos]||ent.XDE_DataCL[ pos]==0)then
 ent.XDE_Flags[ pos]=flg
 end
 end)
net.Receive("xdeshe_S2C_MinerFull",function()
local ent,ful,flg=net.ReadEntity(),util.JSONToTable(net.ReadString()),util.JSONToTable(net.ReadString())
if IsValid(ent)&&ent:GetClass()=="sent_she_miner"then
 ent.XDE_DataCL,ent.XDE_Flags=ful,flg
 end
 end)
xdems_cols={
Color(0,0,255),Color(0,192,0),Color(255,128,128),
Color(96,0,192),Color(64,255,192),Color(64,64,128),
Color(64,64,128),Color(64,64,128),Color(0,0,0),Color(0,0,0),
}
end

AddCSLuaFile()

ENT.PrintName="#sent_she_miner"
ENT.Category="#spawnmenu.category.fun_games"
ENT.Author="LemonCola3424"
ENT.Spawnable=true
ENT.Base="base_gmodentity"
ENT.RenderGroup=RENDERGROUP_OPAQUE
ENT.NextUse=0
ENT.NextTouch=0
ENT.XDE_DataSV={}
ENT.XDE_DataCL={}
ENT.XDE_Flags={}
ENT.XDE_Total=0
function ENT:SetupDataTables()
self:NetworkVar("Entity",0,"XDE_US")
self:NetworkVar("Bool",0,"XDE_FS")
self:NetworkVar("Int",0,"XDE_ST")
self:NetworkVar("Int",1,"XDE_TT")
do return end




end
function ENT:SpawnFunction(ply,tr,ClassName)
if!ply:CheckLimit("minigames")then
 return
 end

 if!tr.Hit then return end
 local yaw=math.Round(ply:EyeAngles().yaw/90+2)*90
 local ent=ents.Create(ClassName)
ply:AddCount("minigames",ent)
ent:SetPos(tr.HitPos+tr.HitNormal)
ent:SetAngles(Angle(0,yaw,0))
ent:Spawn()
ent:Activate()
xdeshe.HelperNote(ply,"sent_miner",{"#xdeshe.Miner1"})
return ent
end
function ENT:Initialize()
do return end















end
function ENT:RefreshData()
self.NextUse=0
 self.NextTouch=0
 self:SetXDE_US(nil)
end
function ENT:OnDuplicated()self:RefreshData()end
function ENT:OnRestore()end
function ENT:CheckNear(num)
if num<16&&num>1 then return{num-1,num+1,num+16-1,num+16,num+16+1}
elseif num<256&&num>256-15 then return{num-16-1,num-16,num-16+1,num-1,num+1}
elseif num%16==0&&num!=256&&num!=16 then return{num-16-1,num-16,num-1,num+16-1,num+16}
elseif(num -math.floor(num/16)*16)==1&&num!=1&&num!=256-15 then return{num-16,num-16+1,num+1,num+16,num+16+1}
elseif num!=1&&num!=16&&num!=256-15&&num!=256 then return{num-16-1,num-16,num-16+1,num-1,num+1,num+16-1,num+16,num+16+1}
elseif num==1 then return{num+1,num+16,num+16+1}
elseif num==16 then return{num-1,num+16-1,num+16}
elseif num==256-15 then return{num-16,num-16+1,num+1}
elseif num==256 then return{num-16-1,num-16,num-1}else return{}end
end
function ENT:ResetBoard(num)self.XDE_DataSV={}self.XDE_DataCL={}self.XDE_Flags={}
local temp,total={},(num||40)
for i=1,256 do table.insert(temp,i)table.insert(self.XDE_DataSV,0)table.insert(self.XDE_Flags,false)end
 for k,v in RandomPairs(temp)do if total<=0 then break end
 self.XDE_DataSV[ v]=9 total=total -1
 for n,m in pairs(self:CheckNear(k))do if self.XDE_DataSV[ m]&&self.XDE_DataSV[ m]!=9 then self.XDE_DataSV[ m]=self.XDE_DataSV[ m]+1 end end
 end
 net.Start("xdeshe_S2C_MinerFull")net.WriteEntity(self)
net.WriteString(util.TableToJSON(self.XDE_DataCL))
net.WriteString(util.TableToJSON(self.XDE_Flags))net.Broadcast()
self:SetXDE_ST(1)self:SetXDE_FS(true)
self.TouchedMine=nil
 self.NextTouch=CurTime()+0.1 self.XDE_Total=0
end
function ENT:FlagBoard(num)
do return end








end
function ENT:TouchBoard(num,auto)
do return end

































































end
function ENT:Use(ply)
if!ply:IsPlayer()||!ply:Alive()||!ply:IsAdmin()||self.NextUse>CurTime()||self:GetXDE_ST()==0 then return end self.NextUse=CurTime()+0.25
 xdeshe.MenuOpen(ply,"xdems",self,40)
end
function ENT:OnTakeDamage(dmg)
self:TakePhysicsDamage(dmg)self:RemoveAllDecals()
local ply=dmg:GetAttacker()if(!ply:IsPlayer()&&!ply:IsNPC())||ply:Health()<=0 then return end
 local pp=self:WorldToLocal(dmg:GetDamagePosition())
if math.abs(pp.x)>560||math.abs(pp.y)>560 then return end
 local px,py=math.ceil(pp.y/70)+8,math.ceil(pp.x/70)+8
 if ply:IsPlayer()&&(ply:KeyDown(IN_DUCK)||self.XDE_Flags[ px+(py-1)*16])then
 self:FlagBoard(px+(py-1)*16)
else self:TouchBoard(px+(py-1)*16)end
end
function ENT:PhysicsCollide(dat,phy)
if dat.Speed>=60&&dat.DeltaTime>0.25 then
 self:EmitSound(dat.Speed>=300&&"Default.ImpactHard"||"Default.ImpactSoft")
end
end
function ENT:Touch(ply)
if(!ply:IsPlayer()&&!ply:IsNPC())||ply:Health()<=0 then return end
 local pp=self:WorldToLocal(ply:GetPos())
if math.abs(pp.x)>560||math.abs(pp.y)>560 then return end
 local px,py=math.ceil(pp.y/70)+8,math.ceil(pp.x/70)+8
 self:TouchBoard(px+(py-1)*16)
end
function ENT:StartTouch(ply)
if!ply:IsPlayer()||!ply:Alive()||!ply:KeyDown(IN_DUCK)then return end
 local pp=self:WorldToLocal(ply:GetPos())
if math.abs(pp.x)>560||math.abs(pp.y)>560 then return end
 local px,py=math.ceil(pp.y/70)+8,math.ceil(pp.x/70)+8
 self:FlagBoard(px+(py-1)*16)
end
function ENT:Think()
do return end








end

















function ENT:Draw()
local ply=LocalPlayer()self:DrawModel()
if LocalPlayer():GetPos():DistToSqr(self:GetPos())<=512^2&&!LocalPlayer():ShouldDrawLocalPlayer()then
 local alp=math.Clamp(1 -(LocalPlayer():GetPos():DistToSqr(self:GetPos()))/(512^2),0,1)*255
 if IsValid(self:GetXDE_US())&&self:GetXDE_US():IsPlayer()&&self:GetXDE_US()!=LocalPlayer()then
 local scr=self:WorldSpaceCenter():ToScreen()
cam.Start2D()
draw.TextShadow({
text=language.GetPhrase("xdeshe.User")..": "..self:GetXDE_US():Nick(),
pos={math.Round(scr.x),math.Round(scr.y)},
font="xdeshe_Font2",
xalign=TEXT_ALIGN_CENTER,
yalign=TEXT_ALIGN_CENTER,
color=Color(255,255,255,alp)
},1,alp)
cam.End2D()
end
 end
 if LocalPlayer():GetPos():Distance(self:GetPos())<=1024 then
 local pp,aa=LocalToWorld(Vector(0,0,3),Angle(0,90,0),self:WorldSpaceCenter(),self:GetAngles())
local mul=5 cam.Start3D2D(pp,aa,1/mul)local px,py=0,0
 render.SetColorMaterial()
surface.SetDrawColor(0,0,0)surface.DrawRect(-560*mul,-560*mul,2*560*mul,2*560*mul)
surface.SetDrawColor(255,255,255)surface.DrawOutlinedRect(-560*mul,-560*mul,2*561*mul,2*561*mul,2*mul)
local tab=self.XDE_DataCL
 for i=1,15 do
 surface.DrawRect(-560*mul,-560*mul+i*70*mul,2*561*mul,2*mul)
surface.DrawRect(-560*mul+i*70*mul,-560*mul,2*mul,2*561*mul)
end
 for i=1,256 do
 local shu=math.ceil(i/16)local heng=i -(shu -1)*16 local col=Color(128,128,128)
if tab[ i]then col=(tab[ i]>=9&&(tab[ i]==10&&Color(0,255,0)||Color(255,0,0))||Color(32,32,32))end
 draw.RoundedBox(0,(-556+70*(heng -1))*mul,(-556+70*(shu -1))*mul,64*mul,64*mul,col)
if tab[ i]&&tab[ i]!=0 then
 draw.TextShadow({
text=tab[ i]>=9&&"※"||tab[ i],
pos={(-525+70*(heng -1))*mul,(-525+70*(shu -1))*mul},
font="xdeshe_Font8",
xalign=TEXT_ALIGN_CENTER,
yalign=TEXT_ALIGN_CENTER,
color=xdems_cols[ tab[ i]]
},1,255)
elseif self.XDE_Flags[ i]then
 draw.TextShadow({
text="▲",
pos={(-525+70*(heng -1))*mul,(-525+70*(shu -1))*mul},
font="xdeshe_Font8",
xalign=TEXT_ALIGN_CENTER,
yalign=TEXT_ALIGN_CENTER,
color=Color(0,255,0),
},1,255)
end
 end
 cam.End3D2D()
end
end
local Gra=xdeshe.OnceMat("gui/center_gradient")
xdeshe.MenuRegister("xdems",function(id,ent,dat)
local now=IsValid(xdeshe.vguis[ id])
local pan=(IsValid(xdeshe.vguis[ id])&&xdeshe.vguis[ id]||vgui.Create("DFrame"))
surface.PlaySound("ui/hint.wav")
pan:Show()
pan:SetSize(400,40)
pan:SetPos(ScrW()/2 -200,ScrH()/2 -20,0.2)
pan:MakePopup()
pan:SetAlpha(1)
pan:AlphaTo(255,0.2)
pan:SizeTo(400,120,0.2)
pan:MoveTo(ScrW()/2 -200,ScrH()/2 -60,0.2)
pan.B_Close=false
 if now then return end
 pan:SetTitle("")
pan:ShowCloseButton(false)
pan:SetScreenLock(true)
pan:SetDeleteOnClose(true)
pan.N_Num=tonumber(dat[ 1])
function pan:Paint(w,h)
surface.SetDrawColor(Color(75,0,130))
surface.DrawRect(0,0,w,h)
surface.SetDrawColor(Color(0,0,0))
surface.DrawOutlinedRect(0,0,w,h)
surface.SetDrawColor(Color(138,43,226))
surface.DrawOutlinedRect(2,2,w -4,h -4)
draw.TextShadow({
text=language.GetPhrase("xdeshe.Miner2"),
pos={128,36},
font="xdeshe_Font2",
xalign=TEXT_ALIGN_RIGHT,
yalign=TEXT_ALIGN_CENTER,
color=Color(255,255,255)
},1,alp)
draw.TextShadow({
text="( 4 ~ 256 )",
pos={74,56},
font="xdeshe_Font4",
xalign=TEXT_ALIGN_CENTER,
yalign=TEXT_ALIGN_CENTER,
color=Color(128,128,128)
},1,alp)
local xx,yy,ww,hh=136,20,246,38
 surface.SetDrawColor(36,36,36)
surface.DrawRect(xx,yy,ww,hh)
surface.SetDrawColor(138,43,226)
surface.DrawOutlinedRect(xx,yy,ww,hh,2)
surface.SetDrawColor(0,0,0)
surface.DrawOutlinedRect(xx,yy,ww,hh,1)
end
 for i=1,2 do
 local but=vgui.Create("DButton",pan)
but:SetPos(400/2 -128+(i-1)*128+(i==1&&-1||1)*16,74)
but:SetSize(128,36)
but:SetText("")
but.B_Hover=false
 but.N_Lerp=0
 function but:Paint(w,h)
but.N_Lerp=Lerp(0.2,but.N_Lerp,but.B_Hover&&1||0)
local ler=but.N_Lerp
 surface.SetDrawColor(Color(75,0,130))
surface.DrawRect(0,0,w,h)
surface.SetMaterial(Gra)
surface.SetDrawColor(Color(Color(75,0,130).r+ler*55,Color(75,0,130).g+ler*55,Color(75,0,130).b+ler*55))
surface.DrawTexturedRect(0,0,w,h)
surface.SetDrawColor(Color(138,43,226))
surface.DrawOutlinedRect(0,0,w,h,2)
surface.SetDrawColor(Color(0,0,0))
surface.DrawOutlinedRect(0,0,w,h,1)
draw.TextShadow({
text=language.GetPhrase("xdeshe."..(i==1&&"No"||"Yes")),
pos={w/2,h/2},
font="xdeshe_Font2",
xalign=TEXT_ALIGN_CENTER,
yalign=TEXT_ALIGN_CENTER,
color=Color(255,255,255,255)
},1,alp)
end
 function but:OnCursorEntered()but.B_Hover=true end
 function but:OnCursorExited()but.B_Hover=false end
 function but:DoClick()
xdeshe.MenuAction(LocalPlayer(),id,i==2&&pan.N_Num||0)
pan:MenuClose()
end
 end
 function pan:MenuClose()
if pan.B_Close then return end pan.B_Close=true pan:AlphaTo(1,0.2)
timer.Simple(0.2,function()if IsValid(pan)then pan:Hide()end end)
pan:SetMouseInputEnabled(false)pan:SetKeyboardInputEnabled(false)
net.Start("xdeshe_C2S_MenuClose")net.SendToServer()
end
 if true then
 pan.P_Entry=vgui.Create("DTextEntry",pan)local pax=pan.P_Entry
 pax:SetPos(142,20)
pax:SetSize(232,40)
pax:SetPaintBackground(false)
pax:SetNumeric(true)
pax:SetTextColor(Color(255,255,255))
pax:SetCursorColor(Color(255,255,255))
pax:SetMultiline(false)
pax:SetFont("xdeshe_Font2")
pax:SetPlaceholderText("")
pax:SetUpdateOnType(true)
pax:SetValue(tostring(pan.N_Num))
function pax:OnValueChange(val)
local num=tonumber(val)
if!isnumber(num)||num<4||num>256 then
 num=(!isnumber(num)&&(val==""&&4||40)||math.Clamp(num,4,256))
pax:SetText(tostring(num))
end
 pan.N_Num=num
 end
 end
 return pan
end)
