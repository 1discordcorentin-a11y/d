-- oink.industries
-- lua source: lua/autorun/xdeshemod.lua




CreateConVar("sbox_maxminigames",5,FCVAR_REPLICATED)

xdeshe=xdeshe||{}

local actions,menus,mats,notes={},{},{},{}
xdeshe.vguis=xdeshe.vguis||{}































































































































do
 surface.CreateFont("xdeshe_Font1",{font="CSD",size=96,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font2",{font="keifont",size=24,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font3",{font="keifont",size=32,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font4",{font="keifont",size=16,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font5",{font="keifont",size=12,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font6",{font="keifont",size=160,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font7",{font="keifont",size=120,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font8",{font="keifont",size=192,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font9",{font="keifont",size=64,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font10",{font="keifont",size=48,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font11",{font="HalfLife2",size=64,weight=1,antialias=true})
surface.CreateFont("xdeshe_Font12",{font="CSD",size=36,weight=1,antialias=true})

function xdeshe.MenuRegister(id,func)
menus[ id]=func xdeshe.vguis[ id]=nil
 end
 function xdeshe.OnceMat(str)
if!mats[ str]then mats[ str]=Material(str)end
 return mats[ str]
end
 function xdeshe.Circle(x,y,radius,seg,per)
per=isnumber(per)&&per||1
 local cir={}
table.insert(cir,{x=x,y=y,u=0.5,v=0.5})
for i=0,seg do
 if i>math.ceil(seg*per)then break end
 local a=math.rad((i/seg)*-360+180)
table.insert(cir,{x=x+math.sin(a)*radius,y=y+math.cos(a)*radius,u=math.sin(a)/2+0.5,v=math.cos(a)/2+0.5})
end
 table.insert(cir,{x=x,y=y,u=0.5,v=0.5})
surface.DrawPoly(cir)
end


 net.Receive("xdeshe_S2C_BroadEffect",function()
local nam,dat=net.ReadString(),util.JSONToTable(net.ReadString())
if!istable(dat)then return end
 xdeshe.BroadEffect(nam,dat,net.ReadEntity())
end)
net.Receive("xdeshe_S2C_MenuOpen",function()
local id,ent,dat,onc=net.ReadString(),net.ReadEntity(),util.JSONToTable(net.ReadString()),net.ReadBool()
xdeshe.MenuOpen(LocalPlayer(),id,ent,dat,onc)
end)
net.Receive("xdeshe_S2C_MenuClose",function()
local id=net.ReadString()
if xdeshe.vguis[ id]&&!xdeshe.vguis[ id].B_Close&&xdeshe.vguis[ id].MenuClose then xdeshe.vguis[ id]:MenuClose()end
 end)
net.Receive("xdeshe_S2C_Helper",function()
xdeshe.HelperNote(LocalPlayer(),net.ReadString(),util.JSONToTable(net.ReadString()))
end)
end

function xdeshe.HelperNote(ply,id,dat)
if!IsValid(ply)||!ply:IsPlayer()||ply:IsBot()||!isstring(id)||dat==nil then return end



 if istable(dat)&&!notes[ id]then notes[ id]=true
 surface.PlaySound("ui/hint.wav")local txt=""
for k,v in ipairs(dat)do
 if string.Left(v,1)=="#"then
 txt=txt..language.GetPhrase(v)
else txt=txt..v end
 end
 notification.AddLegacy(txt,NOTIFY_HINT,5)
MsgC(Color(255,255,255),txt.."\n")
end
end
function xdeshe.MenuAction(ply,id,dat)
if!isstring(id)||(!isnumber(dat)&&!isstring(dat))then return end






 if menus[ id]then
 net.Start("xdeshe_C2S_MenuAction")net.WriteString(id)
net.WriteString(tostring(dat))net.SendToServer()
end
end
function xdeshe.MenuOpen(ply,id,ent,dat,onc)
if!isstring(id)||!IsValid(ply)||(ply.XDE_Cool&&ply.XDE_Cool>CurTime())then return end
 if!IsValid(ent)then ent=Entity(0)end
 if isstring(dat)||isnumber(dat)then dat={dat}elseif!istable(dat)then dat={}end













 do
 local func=menus[ id]
if isfunction(func)then
 local pax=func(id,ent,dat)
if ispanel(pax)then xdeshe.vguis[ id]=pax end
 end
 end
end
function xdeshe.SNum(num)
if num==0||num>=100 then return "00"end
 if num<10 then return "0"..num end
 return tostring(num)
end
function xdeshe.BroadEffect(nam,dat,ent)
if!isstring(nam)||!istable(dat)then return end






 do
 local eff=EffectData()
if isangle(dat.Angles)then eff:SetAngles(dat.Angles)end
 if isnumber(dat.Attachment)then eff:SetAttachment(dat.Attachment)end
 if isnumber(dat.Color)then eff:SetColor(dat.Color)end
 if isnumber(dat.DamageType)then eff:SetDamageType(dat.DamageType)end
 if isnumber(dat.EntIndex)then eff:SetEntIndex(dat.EntIndex)end
 if isnumber(dat.Flags)then eff:SetFlags(dat.Flags)end
 if isnumber(dat.HitBox)then eff:SetHitBox(dat.HitBox)end
 if isnumber(dat.Magnitude)then eff:SetMagnitude(dat.Magnitude)end
 if isnumber(dat.Scale)then eff:SetScale(dat.Scale)end
 if isnumber(dat.Radius)then eff:SetRadius(dat.Radius)end
 if isnumber(dat.MaterialIndex)then eff:SetMaterialIndex(dat.MaterialIndex)end
 if isvector(dat.Normal)then eff:SetNormal(dat.Normal)end
 if isvector(dat.Origin)then eff:SetOrigin(dat.Origin)end
 if isvector(dat.Start)then eff:SetStart(dat.Start)end
 if isnumber(dat.SurfaceProp)then eff:SetSurfaceProp(dat.SurfaceProp)end
 eff:SetEntity(ent||Entity(0))
util.Effect(nam,eff)
end
end
function xdeshe.NoTool(ent,inv)
if!IsValid(ent)then return end
 if isbool(inv)&&inv==true then
 ent.xdeshe_NoTool=false
 else
 ent.xdeshe_NoTool=true
 end
 if inv then
 ent:SetUnFreezable(false)
if IsValid(ent:GetPhysicsObject())then
 ent:GetPhysicsObject():ClearGameFlag(FVPHYSICS_NO_PLAYER_PICKUP)
end
 return
 end
 ent:SetUnFreezable(true)
if IsValid(ent:GetPhysicsObject())then
 ent:GetPhysicsObject():AddGameFlag(FVPHYSICS_NO_PLAYER_PICKUP)
end
end
