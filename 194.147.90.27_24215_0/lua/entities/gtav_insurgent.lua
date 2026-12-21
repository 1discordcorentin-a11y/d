-- oink.industries
-- lua source: lua/entities/gtav_insurgent.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Insurgent Pick-up"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/insurgent/chassis.mdl"
ENT.MaxChassisHealth=2000



local TURRET_SEAT_INDEX=5

DEFINE_BASECLASS("base_glide_car")

function ENT:SetupDataTables()


BaseClass.SetupDataTables(self)


self:NetworkVar("Entity","Turret")
self:NetworkVar("Entity","TurretSeat")
end



function ENT:GetPlayerSitSequence(seatIndex)
return seatIndex==TURRET_SEAT_INDEX&&"drive_airboat"||(seatIndex>1&&"sit"||"drive_jeep")
end

 do
 ENT.CameraOffset=Vector(-400,0,120)

ENT.ExhaustOffsets={
{pos=Vector(-65,40,7)},
{pos=Vector(-65,-40,7)}
}

ENT.EngineSmokeStrips={
{offset=Vector(119,0,14),angle=Angle(),width=45}
}

ENT.EngineSmokeMaxZVel=150

 ENT.EngineFireOffsets={
{offset=Vector(70,0,40),angle=Angle()}
}

ENT.Headlights={
{offset=Vector(115,34,18),color=color_white,texture="glide/effects/headlight_circle"},
{offset=Vector(115,-34,18),color=color_white,texture="glide/effects/headlight_circle"}
}

ENT.LightSprites={
{type="brake",offset=Vector(-132,30.5,11),dir=Vector(-1,0,0),size=60},
{type="brake",offset=Vector(-132,-30.5,11),dir=Vector(-1,0,0),size=60},
{type="taillight",offset=Vector(-132,30.5,11),dir=Vector(-1,0,0),size=20},
{type="taillight",offset=Vector(-132,-30.5,11),dir=Vector(-1,0,0),size=20},

{type="reverse",offset=Vector(-132,24,11),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-132,-24,11),dir=Vector(-1,0,0)},

{type="headlight",offset=Vector(115,34,17.5),dir=Vector(1,0,0),color=color_white},
{type="headlight",offset=Vector(115,-34,17.5),dir=Vector(1,0,0),color=color_white},

{type="signal_left",offset=Vector(-132,38.3,11),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-132,-38.3,11),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR}
}

ENT.ExhaustPopSound=""

function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("insurgent")
end

 function ENT:OnLocalPlayerEnter(seatIndex)
self:DisableCrosshair()


if seatIndex==TURRET_SEAT_INDEX then
 self:EnableCrosshair({iconType="dot",color=Color(0,255,0)})
else

 BaseClass.OnLocalPlayerEnter(self,seatIndex)
end
 end

 function ENT:OnLocalPlayerExit()
self:DisableCrosshair()
end


 function ENT:UpdateCrosshairPosition()

self.crosshair.origin=Glide.GetCameraAimPos()
end

 function ENT:OnActivateMisc()

BaseClass.OnActivateMisc(self)


self.turretBaseBone=self:LookupBone("turret_base")
self.turretWeaponBone=self:LookupBone("turret_weapon")
end


 local ang=Angle()
local offset=Vector()
local matrix=Matrix()

function ENT:OnUpdateAnimations()


BaseClass.OnUpdateAnimations(self)

local turret=self:GetTurret()
if!IsValid(turret)then return end

 local bodyAng=turret:GetLastBodyAngle()
local seat=self:GetTurretSeat()

if IsValid(seat)then
 ang[1]=0
 ang[2]=bodyAng[2]
ang[3]=0


 local rad=math.rad(ang[2])

offset[1]=math.sin(rad)*12.5
 offset[2]=13+math.cos(rad)*-13
 offset[3]=0

 matrix:SetTranslation(offset)
matrix:SetAngles(ang)
seat:EnableMatrix("RenderMultiply",matrix)
end

 if!self.turretBaseBone then return end



 bodyAng[1]=math.NormalizeAngle(bodyAng[1])

ang[1]=0
 ang[2]=bodyAng[2]
ang[3]=0
 self:ManipulateBoneAngles(self.turretBaseBone,ang)

ang[2]=0
 ang[3]=-bodyAng[1]*1.4
 self:ManipulateBoneAngles(self.turretWeaponBone,ang)
end


 function ENT:GetFirstPersonOffset(seatIndex,localEyePos)
if seatIndex==TURRET_SEAT_INDEX then
 return Vector(-30,0,115)
end

 localEyePos[1]=localEyePos[1]+5
 localEyePos[3]=localEyePos[3]+10

 return localEyePos
 end


 function ENT:GetCameraType(seatIndex)
return seatIndex==TURRET_SEAT_INDEX&&1||0
 end



 function ENT:AllowFirstPersonMuffledSound(seatIndex)
return seatIndex<TURRET_SEAT_INDEX
 end

 local POSE_DATA={
["ValveBiped.Bip01_L_UpperArm"]=Angle(0.1,-21.7,-18.1),
["ValveBiped.Bip01_L_Forearm"]=Angle(-6,-19.5,-64.5),

["ValveBiped.Bip01_R_UpperArm"]=Angle(0.1,-21.7,18.1),
["ValveBiped.Bip01_R_Forearm"]=Angle(-6.3,-16.4,90),

["ValveBiped.Bip01_L_Thigh"]=Angle(3,-4.3,0),
["ValveBiped.Bip01_L_Calf"]=Angle(-10.3,91.6,-16.3),

["ValveBiped.Bip01_R_Thigh"]=Angle(-3,-4.3,0),
["ValveBiped.Bip01_R_Calf"]=Angle(10.3,91.6,16.3)
}


function ENT:GetSeatBoneManipulations(seatIndex)
if seatIndex==TURRET_SEAT_INDEX then
 return POSE_DATA
 end
 end
end
