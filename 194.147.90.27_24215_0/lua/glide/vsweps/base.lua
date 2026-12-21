-- oink.industries
-- lua source: lua/glide/vsweps/base.lua
VSWEP.Name="#glide.weapons.mgs"
VSWEP.Icon="glide/icons/bullets.png"















































do
 VSWEP.LocalCrosshairOrigin=Vector()
VSWEP.LocalCrosshairAngle=Angle()


VSWEP.CrosshairSize=0.05


 VSWEP.CrosshairImage="glide/aim_dot.png"
end






























































































































































 do















 function VSWEP:Initialize()
self.maxAmmo=0
 self.ammo=0
 self.progressBar=0
 self.reloadProgress=0
 end









 function VSWEP:OnReadData()
self.maxAmmo=net.ReadUInt(16)
self.ammo=net.ReadUInt(16)
self.reloadProgress=net.ReadFloat()
end

 local Floor=math.floor
 local Clamp=math.Clamp
 local ExpDecay=Glide.ExpDecay

 local SetColor=surface.SetDrawColor
 local DrawRect=surface.DrawRect
 local DrawSimpleText=draw.SimpleText
 local DrawIcon=Glide.DrawIcon

 local colors={
accent=Glide.THEME_COLOR,
text=Color(255,255,255),
lowAmmo=Color(255,115,0),
noAmmo=Color(255,50,50)
}

local ammoText="%d / %d"


function VSWEP:DrawHUD(screenW,screenH)
self:DrawCrosshair()

local ammo=self.ammo||0
 local maxAmmo=self.maxAmmo||0
 local text=maxAmmo>0&&ammoText:format(ammo,maxAmmo)||"ꝏ"

surface.SetFont("GlideHUD")
local textW=surface.GetTextSize(text)

local h=Floor(screenH*0.04)
local margin=Floor(screenH*0.005)
local iconSize=h*0.8
 local w=textW+iconSize+margin*3

 local x=Floor((screenW*0.5)-(w*0.5))
local y=screenH - Floor(screenH*0.02)- h

 SetColor(30,30,30,230)
DrawRect(x,y,w,h)


local progressBar=self.reloadProgress>0&&self.reloadProgress||(maxAmmo>0&&ammo/ maxAmmo||0)

self.progressBar=ExpDecay(self.progressBar,Clamp(progressBar,0,1),6,FrameTime())

if self.progressBar>0 then
 SetColor(colors.accent)
DrawRect(x+1,y+1,(w - 2)*self.progressBar,h - 2)
end

 local ammoColor=colors.text

 if maxAmmo>0 then
 ammoColor=ammo>0&&(ammo>maxAmmo*0.3&&colors.text||colors.lowAmmo)||colors.noAmmo
 end

 DrawSimpleText(text,"GlideHUD",x+iconSize+margin,y+h*0.5,ammoColor,0,1)
DrawIcon(x+margin+iconSize*0.5,y+h*0.5,self.Icon,iconSize,colors.text,0)
end

 local LOCKON_STATE_COLORS={
[0]=Color(255,255,255),
[1]=Color(100,255,100),
[2]=Color(255,0,0),
}

local DrawWeaponCrosshair=Glide.DrawWeaponCrosshair
 local TraceLine=util.TraceLine
 local IsValid=IsValid

 local traceData={
filter={NULL,"glide_missile","glide_projectile"}
}

function VSWEP:DrawCrosshair()
if self.CrosshairImage==""then return end

 local vehicle=self.Vehicle
 local lockOnTarget=vehicle:GetLockOnTarget()
local origin,color

 if IsValid(lockOnTarget)then
 origin=lockOnTarget:GetPos()
color=LOCKON_STATE_COLORS[vehicle:GetLockOnState()]
else
 origin=vehicle:LocalToWorld(self.LocalCrosshairOrigin)
color=LOCKON_STATE_COLORS[0]

local ang=vehicle:LocalToWorldAngles(self.LocalCrosshairAngle)

traceData.start=origin
 traceData.endpos=origin+ang:Forward()*10000
 traceData.filter[1]=vehicle

 origin=TraceLine(traceData).HitPos
 end

 local pos=origin:ToScreen()

if pos.visible then
 DrawWeaponCrosshair(pos.x,pos.y,self.CrosshairImage,self.CrosshairSize,color)
end
 end
end
