-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_headnames.lua
local offset_vector=Vector(0,0,15)
local offset_vector_big=Vector(0,0,18.5)
local enableheadnames=CreateClientConVar("classicbox_headnames","1")
local cbdraw=classicbox.cbdraw

cbdraw.CreateFont("HeadnameNick",{
font="Roboto",
extended=true,
size=72,
weight=500
},3)

local function HeadName(ply,eyepos,plypos)
local nickname=ec_markup.CachePlayer("NickName",ply,function()
return ec_markup.Parse(ply:RichNick(),nil,true,color_white,"HeadnameNick","HeadnameNick_Shadow")
end)

local desc=ply:GetCBString("player_description",false)
local bone=ply:LookupBone("ValveBiped.Bip01_Head1")
local pos

 if bone then
 pos=ply:GetBonePosition(bone)

if pos==plypos then
 local matrix=ply:GetBoneMatrix(bone)

if matrix then
 pos=matrix:GetTranslation()
pos:Add(desc&&offset_vector_big||offset_vector)
else
 pos=ply:OBBMaxs()
pos:SetUnpacked(0,0,pos.z)
pos:Add(plypos)
end
 else
 pos:Add(desc&&offset_vector_big||offset_vector)
end
 else
 pos=ply:OBBMaxs()
pos:SetUnpacked(0,0,pos.z)
pos:Add(plypos)
end

 plypos:Set(pos)
plypos:Sub(eyepos)

local angle=plypos:Angle()
angle:RotateAroundAxis(angle:Up(),-90)
angle:RotateAroundAxis(angle:Forward(),90)

cam.Start3D2D(pos,angle,0.05)
if desc then
 local plytable=ply:GetTable()
local description=plytable.NickDesc_Cache

 if!description||description.OriginalDescription~=desc then
 description=ec_markup.Parse(desc,nil,true,color_white,"HeadnameNick","HeadnameNick_Shadow")
description.OriginalDescription=desc
 plytable.NickDesc_Cache=description
 end

 description:Draw(-description:GetWidth()/ 2,nickname:GetHeight())
end

 nickname:Draw(-nickname:GetWidth()/ 2,0)
cam.End3D2D()
end

local drawing={}

local function AddHeadNames()
hook.Add("PostPlayerDraw","HeadNames",function(ply)
drawing[ply]=true
 end)

hook.Add("PostDrawTranslucentRenderables","HeadNames",function(depth,skybox)
if!depth&&!skybox then
 local eyepos=EyePos()

for _,ply in player.Iterator()do
 if drawing[ply]then
 local plypos=ply:GetPos()

if plypos:DistToSqr(eyepos)<262144 then
 HeadName(ply,eyepos,plypos)
end
 end
 end

 drawing={}
end
 end)
end

if enableheadnames:GetBool()then
 AddHeadNames()
end

cvars.AddChangeCallback("classicbox_headnames",function(convar,old,new)
if new=="1"then
 AddHeadNames()
else
 hook.Remove("PostPlayerDraw","HeadNames")
hook.Remove("PostDrawTranslucentRenderables","HeadNames")
drawing={}
end
end)
