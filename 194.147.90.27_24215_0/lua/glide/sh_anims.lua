-- oink.industries
-- lua source: lua/glide/sh_anims.lua
local IsValid=IsValid
local LocalPlayer=LocalPlayer
local NormalizeAngle=math.NormalizeAngle

hook.Add("UpdateAnimation","Glide.OverridePlayerAnim",function(ply)
local vehicle=ply:GlideGetVehicle()
if!IsValid(vehicle)then return end
 if!vehicle.UpdatePlayerPoseParameters then return end


 do
 local parent=ply:GetParent()

if IsValid(parent)then
 local ang=parent:WorldToLocalAngles(ply:EyeAngles())



if ply~=LocalPlayer()then
 ang=parent:WorldToLocalAngles(ang)
end

 ang[2]=NormalizeAngle(ang[2]- 90)

ply:SetPoseParameter("head_pitch",ang[1])
ply:SetPoseParameter("head_yaw",ang[2])
end
 end

 local updated=vehicle:UpdatePlayerPoseParameters(ply)

if updated then
 GAMEMODE:GrabEarAnimation(ply)

do
 GAMEMODE:MouthMoveAnimation(ply)
end
 end

 return false
end)

local holdTypeSequences={
["pistol"]="sit_pistol",
["smg"]="sit_smg1",
["grenade"]="sit_grenade",
["ar2"]="sit_ar2",
["shotgun"]="sit_shotgun",
["rpg"]="sit_rpg",
["physgun"]="sit_physgun",
["crossbow"]="sit_crossbow",
["melee"]="sit_melee",
["slam"]="sit_slam",
["fist"]="sit_fist",
["camera"]="sit_camera",
["passive"]="sit_passive"
}

local GetTable=FindMetaTable("Entity").GetTable

hook.Add("CalcMainActivity","Glide.OverridePlayerActivity",function(ply)
local vehicle=ply:GlideGetVehicle()

local vehTbl=GetTable(vehicle)
if!vehTbl then return end
 if!vehTbl.GetPlayerSitSequence then return end

 local plyTbl=GetTable(ply)
if plyTbl.m_bWasNoclipping then
 plyTbl.m_bWasNoclipping=nil
 ply:AnimResetGestureSlot(6)

do
 ply:SetIK(true)
end
 end

 local anim=vehicle:GetPlayerSitSequence(ply:GlideGetSeatIndex())

plyTbl.CalcIdeal=47
 plyTbl.CalcSeqOverride=ply:LookupSequence(anim)


if anim=="sit"&&ply:GetAllowWeaponsInVehicle()then
 local activeWep=ply:GetActiveWeapon()

if!IsValid(activeWep)then
 return plyTbl.CalcIdeal,plyTbl.CalcSeqOverride
 end

 local holdType=activeWep:GetHoldType()
local sitSequence=holdTypeSequences[holdType]


if sitSequence then
 local sequenceID=ply:LookupSequence(sitSequence)

if sequenceID~=-1 then
 plyTbl.CalcIdeal=1970
 plyTbl.CalcSeqOverride=sequenceID
 end
 end
 end

 return plyTbl.CalcIdeal,plyTbl.CalcSeqOverride
end)



function Glide.ApplyBoneManipulations(ply,pose)
local max=ply:GetBoneCount()- 1
 local name

 for i=0,max do
 name=ply:GetBoneName(i)

if name&&pose[name]then
 ply:ManipulateBoneAngles(i,pose[name],false)
end
 end

 ply.GlideHasPose=true
end

function Glide.ResetBoneManipulations(ply)
if!ply.GlideHasPose then return end

 local max=ply:GetBoneCount()- 1
 local zeroAng=Angle()

for i=0,max do
 ply:ManipulateBoneAngles(i,zeroAng,false)
end

 ply.GlideHasPose=nil
end

local ApplyBoneManipulations=Glide.ApplyBoneManipulations

hook.Add("PrePlayerDraw","Glide.ManipulatePlayerBones",function(ply)
local vehicle=ply:GlideGetVehicle()

if IsValid(vehicle)&&vehicle.GetSeatBoneManipulations then
 local pose=vehicle:GetSeatBoneManipulations(ply:GlideGetSeatIndex())

if pose then
 ApplyBoneManipulations(ply,pose)
end

 elseif ply.GlideHasPose then
 Glide.ResetBoneManipulations(ply)
end
end)
