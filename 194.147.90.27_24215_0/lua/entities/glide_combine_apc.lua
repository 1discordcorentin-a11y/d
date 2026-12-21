-- oink.industries
-- lua source: lua/entities/glide_combine_apc.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Combine APC"
ENT.Author=".kkrill"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/kkrill/combine_apc.mdl"
ENT.CanSwitchSiren=true

ENT.MaxChassisHealth=3000

ENT.CanSwitchHeadlights=true

ENT.VehicleType=Glide.VEHICLE_TYPE.TANK

DEFINE_BASECLASS("base_glide_car")

function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Angle","AimAng")
end

 do
 ENT.CameraOffset=Vector(-380,0,90)
ENT.CameraCenterOffset=Vector(0,0,60)

ENT.HornSound=""

ENT.SirenLoopSound=")ambient/alarms/apc_alarm_loop1.wav"
ENT.SirenLoopAltSound=")glide/horns/police_horn_2.wav"
ENT.SirenInterruptSound=""
ENT.SirenVolume=1.25

 ENT.StartSound="apc_engine_start"

ENT.EngineFireOffsets={
{offset=Vector(-70,0,103),angle=Angle(0,0,0),scale=1.5}
}
ENT.EngineSmokeStrips={
{offset=Vector(-51.35,-22,101.63),angle=Angle(0,-90,0),width=5},
{offset=Vector(-51.35,22,101.63),angle=Angle(0,90,0),width=5},
{offset=Vector(-75.33,-22,101.63),angle=Angle(0,-90,0),width=5},
{offset=Vector(-75.35,22,101.63),angle=Angle(0,90,0),width=5},
}

function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)







self.piston=self:LookupBone("APC.piston")
self.turret=self:LookupBone("APC.Gun_Base")
self.muzzle=self:LookupAttachment("muzzle")
end




 function ENT:OnUpdateAnimations()


BaseClass.OnUpdateAnimations(self)

if!self.muzzle then return end

 local driver=self:GetDriver()

if driver==LocalPlayer()then
 local att=self:GetAttachment(self.muzzle)
if!att then return end

 local pos=att.Pos
 local aimPos=Glide.GetCameraAimPos()

local dir=aimPos - pos
 local ang=dir:Angle()
ang=self:WorldToLocalAngles(ang)

self:ManipulateTurretBones(ang)
else
 self:ManipulateTurretBones(self:GetAimAng())
end
















 end

 function ENT:OnCreateEngineStream(stream)

stream:AddLayer("apc_firstgear_loop1","vehicles/apc/apc_drive_loop.wav",{
{"rpmFraction",0,0.5,"volume",0,1.3},
{"throttle",0,1,"pitch",0.9,1.1},
{"rpmFraction",0.5,1,"pitch",1,1.3},
})

stream:AddLayer("apc_idle1","vehicles/apc/apc_idle1.wav",{
{"rpmFraction",0,0.5,"volume",1,0},
{"throttle",0,1,"pitch",1,2.5},
})

end

 ENT.Headlights={}

ENT.LightSprites={}

function ENT:AllowFirstPersonMuffledSound(seat)
return seat!=1
 end

 local headlightColor=Glide.DEFAULT_HEADLIGHT_COLOR

 local IsValid=IsValid
 local DrawLightSprite=Glide.DrawLightSprite
 local LocalToWorld=LocalToWorld

 local offset=Vector(-20,0,-2.5)

function ENT:UpdateLights(selfTbl)
if!selfTbl.muzzle then return end
 local headlightState=self:GetHeadlightState()

local att=self:GetAttachment(selfTbl.muzzle)
if!att then return end

 if selfTbl.headlightState~=headlightState then
 selfTbl.headlightState=headlightState
 self:RemoveHeadlights()

if headlightState==0 then return end

 self:CreateHeadlight(1,vector_origin,angle_zero,headlightColor)
end

 local pos=att.Pos
 local ang=att.Ang
 local dir=ang:Forward()

if headlightState>0&&selfTbl.shouldThinkNow then
 local l,hasLight

 l=selfTbl.activeHeadlights[1]
hasLight=IsValid(l)

if hasLight then
 l:SetPos(pos)
l:SetAngles(ang)
l:Update()
end
 end

 local offsetPos=LocalToWorld(offset,angle_zero,pos,ang)


if headlightState>0 then
 DrawLightSprite(offsetPos,dir,headlightState==1&&30||40,headlightColor)
end
 end
end




















































































































































































local ang=Angle()
local pos=Vector()

function ENT:ManipulateTurretBones(turretAng)
if!self.turret then return end

 local rotation=180 - math.abs((turretAng[2]+270)%360 - 180)

ang[1]=turretAng[2]
ang[2]=0
 ang[3]=turretAng[1]

pos[2]=rotation/ 180*24

 self:ManipulateBoneAngles(self.turret,ang,false)
self:ManipulateBonePosition(self.piston,pos,false)
end

local firstPersonOffset=Vector(0,0,126)

function ENT:GetFirstPersonOffset()
return firstPersonOffset
end
