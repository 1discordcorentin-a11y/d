-- oink.industries
-- lua source: addons/classicbox-scripts/gamemodes/base/gamemode/animations.lua



local ENTITY=FindMetaTable("Entity")
local PLAYER=FindMetaTable("Player")
local WEAPON=FindMetaTable("Weapon")
local VECTOR=FindMetaTable("Vector")

function GM:HandlePlayerJumping(ply,velocity,tab,move_type,on_ground)
if move_type==MOVETYPE_NOCLIP then
 tab.m_bJumping=false
 return
 end

 if!tab.m_bJumping&&!on_ground&&ENTITY.WaterLevel(ply)<=0 then
 if!tab.m_fGroundTime then
 tab.m_fGroundTime=CurTime()
elseif(CurTime()- tab.m_fGroundTime)>0&&VECTOR.Length2DSqr(velocity)<0.25 then
 tab.m_bJumping=true
 tab.m_bFirstJumpFrame=false
 tab.m_flJumpStartTime=0
 end
 end

 if tab.m_bJumping then
 if tab.m_bFirstJumpFrame then
 tab.m_bFirstJumpFrame=false
 PLAYER.AnimRestartMainSequence(ply)
end

 if ENTITY.WaterLevel(ply)>=2||((CurTime()- tab.m_flJumpStartTime)>0.2&&on_ground)then
 tab.m_bJumping=false
 tab.m_fGroundTime=nil
 PLAYER.AnimRestartMainSequence(ply)
end

 if tab.m_bJumping then
 tab.CalcIdeal=ACT_MP_JUMP
 return true
 end
 end

 return false
end

function GM:HandlePlayerDucking(ply,velocity,tab)
if!ENTITY.IsFlagSet(ply,FL_ANIMDUCKING)then return false end

 if VECTOR.Length2DSqr(velocity)>0.25 then
 tab.CalcIdeal=ACT_MP_CROUCHWALK
 else
 tab.CalcIdeal=ACT_MP_CROUCH_IDLE
 end

 return true
end

function GM:HandlePlayerNoClipping(ply,velocity,tab,move_type,in_vehicle)
if move_type~=MOVETYPE_NOCLIP||in_vehicle then
 if tab.m_bWasNoclipping then
 tab.m_bWasNoclipping=nil
 PLAYER.AnimResetGestureSlot(ply,GESTURE_SLOT_CUSTOM)

do
 ENTITY.SetIK(ply,true)
end
 end

 return
 end

 if!tab.m_bWasNoclipping then
 PLAYER.AnimRestartGesture(ply,GESTURE_SLOT_CUSTOM,ACT_GMOD_NOCLIP_LAYER,false)

do
 ENTITY.SetIK(ply,false)
end
 end

 return true
end

function GM:HandlePlayerVaulting(ply,velocity,tab,on_ground)
if on_ground then return end
 if VECTOR.LengthSqr(velocity)<1000000 then return end

 tab.CalcIdeal=ACT_MP_SWIM

 return true
end

function GM:HandlePlayerSwimming(ply,velocity,tab,on_ground)
if ENTITY.WaterLevel(ply)<2||on_ground then
 tab.m_bInSwim=false
 return false
 end

 tab.CalcIdeal=ACT_MP_SWIM
 tab.m_bInSwim=true

 return true
end

function GM:HandlePlayerLanding(ply,velocity,was_on_ground,move_type,on_ground)
if move_type~=MOVETYPE_NOCLIP&&on_ground&&!was_on_ground then
 PLAYER.AnimRestartGesture(ply,GESTURE_SLOT_JUMP,ACT_LAND,true)
end
end

function GM:HandlePlayerDriving(ply,tab,in_vehicle)
if!in_vehicle||!ENTITY.IsValid(ENTITY.GetParent(ply))then return false end

 local vehicle=PLAYER.GetVehicle(ply)
local vehicle_tab=ENTITY.GetTable(vehicle)

if!vehicle_tab.HandleAnimation&&vehicle.GetVehicleClass then
 local list_entry=list.GetForEdit("Vehicles")[vehicle:GetVehicleClass()]

if list_entry&&list_entry.Members&&list_entry.Members.HandleAnimation then
 vehicle_tab.HandleAnimation=list_entry.Members.HandleAnimation
 else
 vehicle_tab.HandleAnimation=true
 end
 end

 if isfunction(vehicle_tab.HandleAnimation)then
 local seq=vehicle_tab.HandleAnimation(vehicle,ply)

if seq~=nil then
 tab.CalcSeqOverride=seq
 end
 end

 if tab.CalcSeqOverride==-1 then
 local class=ENTITY.GetClass(vehicle)

if class=="prop_vehicle_jeep"then
 tab.CalcSeqOverride=ENTITY.LookupSequence(ply,"drive_jeep")
elseif class=="prop_vehicle_airboat"then
 tab.CalcSeqOverride=ENTITY.LookupSequence(ply,"drive_airboat")
elseif class=="prop_vehicle_prisoner_pod"&&ENTITY.GetModel(vehicle)=="models/vehicles/prisoner_pod_inner.mdl"then
 tab.CalcSeqOverride=ENTITY.LookupSequence(ply,"drive_pd")
else
 tab.CalcSeqOverride=ENTITY.LookupSequence(ply,"sit_rollercoaster")
end
 end

 if PLAYER.GetAllowWeaponsInVehicle(ply)&&ENTITY.IsValid(PLAYER.GetActiveWeapon(ply))&&(tab.CalcSeqOverride==ENTITY.LookupSequence(ply,"sit_rollercoaster")||tab.CalcSeqOverride==ENTITY.LookupSequence(ply,"sit"))then
 local holdtype=WEAPON.GetHoldType(PLAYER.GetActiveWeapon(ply))
if holdtype=="smg"then holdtype="smg1"end

 local seqid=ENTITY.LookupSequence(ply,"sit_".. holdtype)

if seqid~=-1 then
 tab.CalcSeqOverride=seqid
 end
 end

 return true
end

function GM:UpdateAnimation(ply,velocity,maxseqgroundspeed)
local len=VECTOR.Length(velocity)
local movement=1

 if len>0.2 then
 movement=len/ maxseqgroundspeed
 end

 local rate=math.min(movement,2)

if ENTITY.WaterLevel(ply)>=2 then
 rate=math.max(rate,0.5)
elseif!ENTITY.OnGround(ply)&&len>=1000 then
 rate=0.1
 end

 ENTITY.SetPlaybackRate(ply,rate)

if PLAYER.InVehicle(ply)then
 local vehicle=PLAYER.GetVehicle(ply)
local up=ENTITY.GetUp(vehicle)
local dp=VECTOR.Dot(up,vector_up)
ENTITY.SetPoseParameter(ply,"vertical_velocity",(dp<0&&dp||0)+VECTOR.Dot(up,ENTITY.GetVelocity(vehicle))*0.005)

local steer

 if ENTITY.GetClass(vehicle)=="prop_vehicle_prisoner_pod"then
 steer=0.5
 ENTITY.SetPoseParameter(ply,"aim_yaw",math.NormalizeAngle(VECTOR.Angle(PLAYER.GetAimVector(ply)).y - ENTITY.GetAngles(vehicle).y - 90))
else
 steer=ENTITY.GetPoseParameter(vehicle,"vehicle_steer")
end

 do
 steer=steer*2 - 1
 end

 ENTITY.SetPoseParameter(ply,"vehicle_steer",steer)
end

 self:GrabEarAnimation(ply)

do
 self:MouthMoveAnimation(ply)
end
end

function GM:GrabEarAnimation(ply)
local tab=ENTITY.GetTable(ply)
local is_typing=PLAYER.IsTyping(ply)

local gesture_weight=tab.ChatGestureWeight||0
 if!is_typing&&gesture_weight==0 then return end

 gesture_weight=math.Approach(gesture_weight||0,is_typing&&1||0,FrameTime()*5)
tab.ChatGestureWeight=gesture_weight

 if gesture_weight>0&&!PLAYER.IsPlayingTaunt(ply)then
 PLAYER.AnimRestartGesture(ply,GESTURE_SLOT_VCD,ACT_GMOD_IN_CHAT,true)
PLAYER.AnimSetGestureWeight(ply,GESTURE_SLOT_VCD,gesture_weight)
end
end

function GM:MouthMoveAnimation()

end

function GM:CalcMainActivity(ply,velocity)
local tab=ENTITY.GetTable(ply)
tab.CalcIdeal=ACT_MP_STAND_IDLE
 tab.CalcSeqOverride=-1

 local in_vehicle=PLAYER.InVehicle(ply)
local move_type=ENTITY.GetMoveType(ply)
local on_ground=ENTITY.OnGround(ply)

self:HandlePlayerLanding(ply,velocity,tab.m_bWasOnGround,move_type,on_ground)

if!(self:HandlePlayerNoClipping(ply,velocity,tab,move_type,in_vehicle)||
self:HandlePlayerDriving(ply,tab,in_vehicle)||
self:HandlePlayerVaulting(ply,velocity,tab,on_ground)||
self:HandlePlayerJumping(ply,velocity,tab,move_type,on_ground)||
self:HandlePlayerSwimming(ply,velocity,tab,on_ground)||
self:HandlePlayerDucking(ply,velocity,tab))
then
 local len2d=VECTOR.Length2DSqr(velocity)

if len2d>22500 then
 tab.CalcIdeal=ACT_MP_RUN
 elseif len2d>0.25 then
 tab.CalcIdeal=ACT_MP_WALK
 end
 end

 tab.m_bWasOnGround=on_ground
 tab.m_bWasNoclipping=move_type==MOVETYPE_NOCLIP&&!in_vehicle

 return tab.CalcIdeal,tab.CalcSeqOverride
end

local idle_activity={
[ACT_MP_STAND_IDLE]=ACT_HL2MP_IDLE,
[ACT_MP_WALK]=ACT_HL2MP_IDLE+1,
[ACT_MP_RUN]=ACT_HL2MP_IDLE+2,
[ACT_MP_CROUCH_IDLE]=ACT_HL2MP_IDLE+3,
[ACT_MP_CROUCHWALK]=ACT_HL2MP_IDLE+4,
[ACT_MP_ATTACK_STAND_PRIMARYFIRE]=ACT_HL2MP_IDLE+5,
[ACT_MP_ATTACK_CROUCH_PRIMARYFIRE]=ACT_HL2MP_IDLE+5,
[ACT_MP_RELOAD_STAND]=ACT_HL2MP_IDLE+6,
[ACT_MP_RELOAD_CROUCH]=ACT_HL2MP_IDLE+6,
[ACT_MP_JUMP]=ACT_HL2MP_JUMP_SLAM,
[ACT_MP_SWIM]=ACT_HL2MP_IDLE+9,
[ACT_LAND]=ACT_LAND,
}

function GM:TranslateActivity(ply,act)
local newact=PLAYER.TranslateWeaponActivity(ply,act)

if act==newact then
 return idle_activity[act]
end

 return newact
end

function GM:DoAnimationEvent(ply,event,data)
if event==PLAYERANIMEVENT_ATTACK_PRIMARY then
 if ENTITY.IsFlagSet(ply,FL_ANIMDUCKING)then
 PLAYER.AnimRestartGesture(ply,GESTURE_SLOT_ATTACK_AND_RELOAD,ACT_MP_ATTACK_CROUCH_PRIMARYFIRE,true)
else
 PLAYER.AnimRestartGesture(ply,GESTURE_SLOT_ATTACK_AND_RELOAD,ACT_MP_ATTACK_STAND_PRIMARYFIRE,true)
end

 return ACT_VM_PRIMARYATTACK
 elseif event==PLAYERANIMEVENT_ATTACK_SECONDARY then
 return ACT_VM_SECONDARYATTACK
 elseif event==PLAYERANIMEVENT_RELOAD then
 if ENTITY.IsFlagSet(ply,FL_ANIMDUCKING)then
 PLAYER.AnimRestartGesture(ply,GESTURE_SLOT_ATTACK_AND_RELOAD,ACT_MP_RELOAD_CROUCH,true)
else
 PLAYER.AnimRestartGesture(ply,GESTURE_SLOT_ATTACK_AND_RELOAD,ACT_MP_RELOAD_STAND,true)
end

 return ACT_INVALID
 elseif event==PLAYERANIMEVENT_JUMP then
 local tab=ENTITY.GetTable(ply)
tab.m_bJumping=true
 tab.m_bFirstJumpFrame=true
 tab.m_flJumpStartTime=CurTime()
PLAYER.AnimRestartMainSequence(ply)

return ACT_INVALID
 elseif event==PLAYERANIMEVENT_CANCEL_RELOAD then
 PLAYER.AnimResetGestureSlot(ply,GESTURE_SLOT_ATTACK_AND_RELOAD)

return ACT_INVALID
 end
end
