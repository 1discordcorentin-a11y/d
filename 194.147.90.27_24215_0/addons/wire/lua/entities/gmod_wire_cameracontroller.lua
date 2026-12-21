-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_cameracontroller.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Camera Controller"
ENT.WireDebugName="Camera Controller"


local function doRotate(curpos,curang,ply,parent,AutoMove,LocalMove,distance)
if AutoMove then

 if ply.LocalEyeAngles then
 curang=ply:LocalEyeAngles()
else
 curang=ply:EyeAngles()
local veh=ply:GetVehicle()

end

 if IsValid(parent)then
 if LocalMove then
 curpos=parent:LocalToWorld(curpos - curang:Forward()*distance)
curang=parent:LocalToWorldAngles(curang)
else
 curpos=parent:LocalToWorld(curpos)- curang:Forward()*distance
 end
 else
 curpos=curpos - curang:Forward()*distance
 end
 else
 if IsValid(parent)then
 curpos=parent:LocalToWorld(curpos - curang:Forward()*distance)
curang=parent:LocalToWorldAngles(curang)
end
 end

 return curpos,curang
end

 do






 local enabled=false
 local self

 local clientprop


 local pos=Vector(0,0,0)
local smoothpos=Vector(0,0,0)


local distance=0
 local curdistance=0
 local oldcurdistance=0
 local smoothdistance=0
 local maxdistance=16000
 local adjustmaxdistance=false

 local zoomdistance=0
 local zoombind=0


 local ang=Angle(0,0,0)
local smoothang=Angle(0,0,0)

local oldeyeang=Angle(0,0,0)
local unroll=false


 local ParentLocal=false
 local AutoMove=false
 local FreeMove=false
 local LocalMove=false
 local AutoUnclip=false
 local AutoUnclip_IgnoreWater=false
 local AllowZoom=false
 local DrawPlayer=true
 local DrawParent=true


 local resetViewAngles=false
 local max=math.max
 local abs=math.abs

 local pos_speed_convar=GetConVar("wire_cam_smooth_amount")

local Parent
 local function GetParent()
return Parent,IsValid(Parent)
end

 local function DoAutoUnclip(curpos,parent,HasParent)
local start,endpos

 if!AutoMove then
 if HasParent then
 start=parent:GetPos()
else
 start=self:GetPos()
end

 endpos=curpos
 else
 if HasParent then
 start=parent:LocalToWorld(pos)
else
 start=pos
 end

 endpos=curpos
 end

 local tr={
start=start,
endpos=endpos,
mask=(AutoUnclip_IgnoreWater&&CONTENTS_SOLID||bit.bor(MASK_WATER,CONTENTS_SOLID)),
mins=Vector(-8,-8,-8),
maxs=Vector(8,8,8)
}

local trace=util.TraceHull(tr)

if trace.Hit then
 return trace.HitPos
 end

 return curpos
 end

 hook.Remove("CalcView","wire_camera_controller_calcview")
hook.Add("CalcView","wire_camera_controller_calcview",function()
if!enabled then return end
 if!IsValid(self)then enabled=false return end

 local pos_speed=pos_speed_convar:GetFloat()
local ang_speed=pos_speed - 2

 local curpos=pos
 local curang=ang
 local curdistance=distance

 local parent,HasParent=GetParent()

local newview={}


if AutoMove then

 smoothpos=LerpVector(FrameTime()*pos_speed,smoothpos,curpos)

local pos_speed=pos_speed_convar:GetFloat()
local ang_speed=pos_speed - 2

 if AllowZoom then
 if zoombind~=0||adjustmaxdistance then
 zoomdistance=math.Clamp(zoomdistance+zoombind*FrameTime()*100*max((abs(curdistance)+abs(zoomdistance))/10,10),0,math.min(16000-curdistance,maxdistance))
zoombind=0
 adjustmaxdistance=false
 end
 curdistance=curdistance+zoomdistance
 end

 smoothdistance=Lerp(FrameTime()*pos_speed,smoothdistance,curdistance)
curpos,curang=doRotate(curpos,curang,LocalPlayer(),parent,AutoMove,LocalMove,smoothdistance)

if AutoUnclip then
 curpos=DoAutoUnclip(curpos,parent,HasParent)
end


 newview.origin=curpos
 newview.angles=curang
 elseif HasParent then

 smoothpos=LerpVector(FrameTime()*pos_speed,smoothpos,curpos)
smoothang=LerpAngle(FrameTime()*ang_speed,smoothang,curang)

curpos,curang=doRotate(smoothpos,smoothang,LocalPlayer(),parent,AutoMove,LocalMove,curdistance)


if AutoUnclip then
 curpos=DoAutoUnclip(curpos,parent,HasParent)
end


 newview.origin=curpos
 newview.angles=curang
 else

 if AutoUnclip then
 curpos=DoAutoUnclip(curpos,parent,HasParent)
end


 smoothpos=LerpVector(FrameTime()*pos_speed,smoothpos,curpos)
smoothang=LerpAngle(FrameTime()*ang_speed,smoothang,curang)
newview.origin=smoothpos
 newview.angles=smoothang
 end

 newview.drawviewer=DrawPlayer
 return newview
 end)

hook.Add("PlayerBindPress","wire_camera_controller_zoom",function(ply,bind,pressed)
if enabled&&AllowZoom then
 if bind=="invprev"then
 zoombind=-1
 return true
 elseif bind=="invnext"then
 zoombind=1
 return true
 end
 end
 end)

local mouse_sensitvity=GetConVar("sensitivity")

hook.Remove("InputMouseApply","wire_camera_controller_input_unlock")
hook.Add("InputMouseApply","wire_camera_controller_input_unlock",function(cmd,x,y,ang)
if resetViewAngles then
 cmd:SetViewAngles(Angle(0,ang.y,0))
resetViewAngles=false
 return true
 end

 if!enabled then return end
 if!FreeMove then return end
 if!IsValid(self)then enabled=false return end

 local smooth=mouse_sensitvity:GetFloat()*FrameTime()
local matrix=Matrix()
matrix:SetAngles(ang)

if unroll then
 local parent,hasParent=GetParent()
if hasParent then
 local parentMatrix=Matrix()
parentMatrix:SetAngles(parent:GetAngles())
local diffAngles=(matrix:GetInverseTR()*parentMatrix):GetAngles()
if math.abs(diffAngles.y)>90 then diffAngles.r=-diffAngles.r end
 matrix:Rotate(Angle(y*smooth,-x*smooth,diffAngles.r*smooth))
else
 matrix:Rotate(Angle(y*smooth,-x*smooth,-ang.r*smooth))
end
 else
 matrix:Rotate(Angle(y*smooth,-x*smooth,0))
end
 cmd:SetViewAngles(matrix:GetAngles())
return true
 end)





local WaitingForID
 local function ReadPositions()

pos.x=net.ReadFloat()
pos.y=net.ReadFloat()
pos.z=net.ReadFloat()
ang.p=net.ReadFloat()
ang.y=net.ReadFloat()
ang.r=net.ReadFloat()

unroll=net.ReadBit()~=0


 distance=math.Clamp(net.ReadFloat(),-16000,16000)
maxdistance=net.ReadFloat()
if AllowZoom&&AutoMove then
 adjustmaxdistance=true
 end


 WaitingForID=net.ReadInt(32)

if WaitingForID~=-1&&IsValid(Entity(WaitingForID))then
 Parent=Entity(WaitingForID)
WaitingForID=nil
 elseif WaitingForID==-1 then
 WaitingForID=nil
 end

 end




 hook.Add("NetworkEntityCreated","wire_camera_controller_network_entity",function(ent)
if WaitingForID&&ent:EntIndex()==WaitingForID then
 Parent=ent
 WaitingForID=nil
 end
 end)

net.Receive("wire_camera_controller_toggle",function(len)
local enable=net.ReadBit()~=0
 local cam=net.ReadEntity()

if cam~=self&&enabled then return end

 self=cam



 local parent,HasParent=GetParent()
if HasParent then
 parent:SetNoDraw(false)
end

 if enable then
 ParentLocal=net.ReadBit()~=0
 AutoMove=net.ReadBit()~=0
 FreeMove=net.ReadBit()~=0
 LocalMove=net.ReadBit()~=0
 AllowZoom=net.ReadBit()~=0
 AutoUnclip=net.ReadBit()~=0
 AutoUnclip_IgnoreWater=net.ReadBit()~=0
 DrawPlayer=net.ReadBit()~=0
 DrawParent=net.ReadBit()~=0
 ReadPositions()


local parent,HasParent=GetParent()
if HasParent&&!DrawParent then
 parent:SetNoDraw(true)
end


 if!enabled then

 smoothpos=Vector(pos.x,pos.y,pos.z)
smoothang=Angle(ang.p,ang.y,ang.r)
curdistance=distance
 smoothdistance=distance
 zoomdistance=0
 end
 else
 WaitingForID=nil
 if enabled then
 resetViewAngles=true
 end
 end

 enabled=enable
 end)

net.Receive("wire_camera_controller_sync",function(len)
if!enabled||!IsValid(self)then return end
 local cam=net.ReadEntity()
if cam~=self then return end

 ReadPositions()
end)

return
end
