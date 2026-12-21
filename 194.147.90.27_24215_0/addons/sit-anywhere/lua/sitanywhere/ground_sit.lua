-- oink.industries
-- lua source: addons/sit-anywhere/lua/sitanywhere/ground_sit.lua
SitAnywhere=SitAnywhere||{}
SitAnywhere.GroundSit=true
local TAG="SitAnyG_"

hook.Add("SetupMove",TAG .. "SetupMove",function(ply,mv)
if!ply:GetCBBool(TAG)then
 return
 end

 local butts=mv:GetButtons()
local getUp=bit.band(butts,IN_JUMP)==IN_JUMP||ply:GetMoveType()~=MOVETYPE_WALK||ply:InVehicle()||!ply:Alive()





local move=bit.band(butts,IN_DUCK)==IN_DUCK

 butts=bit.bxor(bit.bor(butts,bit.bor(IN_JUMP,IN_DUCK)),IN_JUMP)

if move then
 butts=bit.bxor(bit.bor(bit.bor(butts,IN_WALK),IN_SPEED),IN_SPEED)

mv:SetButtons(butts)
return
 end

 mv:SetButtons(butts)
mv:SetSideSpeed(0)
mv:SetForwardSpeed(0)
mv:SetUpSpeed(0)
end)

hook.Add("CalcMainActivity",TAG .. "CalcMainActivity",function(ply,vel)
if ply:GetCBBool(TAG)&&vel:Length2DSqr()<1 then
 local seq=ply:LookupSequence("pose_ducking_02")

if seq then
 return ACT_MP_SWIM,seq
 end
 end
end)

























do
 CreateClientConVar("sitting_ground_sit","1.00",true,true,"Toggles the ability for you to sit on the ground",0,1)
end
