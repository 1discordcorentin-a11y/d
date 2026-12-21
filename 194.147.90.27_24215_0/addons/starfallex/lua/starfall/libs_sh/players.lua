-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/players.lua

local checkluatype=SF.CheckLuaType
local checkvalidnumber=SF.CheckValidNumber
local registerprivilege=SF.Permissions.registerPrivilege
local ENT_META=FindMetaTable("Entity")
local PLY_META=FindMetaTable("Player")

local Ent_SetCycle=ENT_META.SetCycle

 do
 registerprivilege("player.getFriendStatus","FriendStatus","Whether friend status can be retrieved",{client={default=1}})
end


local playerAnimAdd
local playerAnimRemove
local playerAnimGet
 do
 local playerAnimation

 playerAnimAdd=function(ply,anim)
if next(playerAnimation)==nil then
 hook.Add("CalcMainActivity","sf_player_animation",function(ply,vel)
local anim=playerAnimation[ply]
if!anim then return end

 if anim.auto then
 anim.progress=anim.progress+FrameTime()/ anim.duration*anim.rate/ anim.range

 local more=anim.progress>1
 if more||anim.progress<0 then
 if anim.loop then
 if anim.bounce then
 anim.rate=-anim.rate
 anim.progress=-anim.progress+(more&&2||0)
else
 anim.progress=anim.progress%1
 end
 else
 playerAnimRemove(ply)

return
 end
 end
 end

 Ent_SetCycle(ply,anim.min+anim.progress*anim.range)

local seq=anim.sequence
 return anim.activity||seq,seq
 end)
end

 playerAnimation[ply]=anim

 return anim
 end

 playerAnimRemove=function(ply)
if table.IsEmpty(playerAnimation)then
 hook.Remove("CalcMainActivity","sf_player_animation")
end
 end

 playerAnimGet=function(ply)
return playerAnimation[ply]
end

 playerAnimation=SF.EntityTable("playerAnimation",playerAnimRemove)
end





SF.RegisterType("Player","entity",nil,PLY_META,"Entity")


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local Ent_GetFriction,Ent_GetMoveType,Ent_GetSequenceActivity,Ent_LookupSequence,Ent_SequenceDuration,Ent_SetCycle=ENT_META.GetFriction,ENT_META.GetMoveType,ENT_META.GetSequenceActivity,ENT_META.LookupSequence,ENT_META.SequenceDuration,ENT_META.SetCycle
local Ply_Alive,Ply_AnimResetGestureSlot,Ply_AnimRestartGesture,Ply_AnimSetGestureWeight,Ply_Armor,Ply_Crouching,Ply_Deaths,Ply_FlashlightIsOn,Ply_Frags,Ply_GetActiveWeapon,Ply_GetAimVector,Ply_GetAmmoCount,Ply_GetCrouchedWalkSpeed,Ply_GetDuckSpeed,Ply_GetEntityInUse,Ply_GetEyeTrace,Ply_GetFOV,Ply_GetFriendStatus,Ply_GetHull,Ply_GetHullDuck,Ply_GetJumpPower,Ply_GetLadderClimbSpeed,Ply_GetMaxArmor,Ply_GetMaxSpeed,Ply_GetName,Ply_GetPlayerColor,Ply_GetRagdollEntity,Ply_GetRunSpeed,Ply_GetShootPos,Ply_GetSlowWalkSpeed,Ply_GetStepSize,Ply_GetSuitPower,Ply_GetUnDuckSpeed,Ply_GetUserGroup,Ply_GetVehicle,Ply_GetViewEntity,Ply_GetViewModel,Ply_GetViewPunchAngles,Ply_GetWalkSpeed,Ply_GetWeapon,Ply_GetWeaponColor,Ply_GetWeapons,Ply_InVehicle,Ply_IsAdmin,Ply_IsBot,Ply_IsFrozen,Ply_IsMuted,Ply_IsPlayingTaunt,Ply_IsSpeaking,Ply_IsSprinting,Ply_IsSuitEquipped,Ply_IsSuperAdmin,Ply_IsTyping,Ply_IsUserGroup,Ply_IsWalking,Ply_KeyDown,Ply_KeyDownLast,Ply_KeyPressed,Ply_KeyReleased,Ply_OwnerSteamID64,Ply_Ping,Ply_ShouldDrawLocalPlayer,Ply_SteamID,Ply_SteamID64,Ply_Team,Ply_UserID,Ply_VoiceVolume=PLY_META.Alive,PLY_META.AnimResetGestureSlot,PLY_META.AnimRestartGesture,PLY_META.AnimSetGestureWeight,PLY_META.Armor,PLY_META.Crouching,PLY_META.Deaths,PLY_META.FlashlightIsOn,PLY_META.Frags,PLY_META.GetActiveWeapon,PLY_META.GetAimVector,PLY_META.GetAmmoCount,PLY_META.GetCrouchedWalkSpeed,PLY_META.GetDuckSpeed,PLY_META.GetEntityInUse,PLY_META.GetEyeTrace,PLY_META.GetFOV,PLY_META.GetFriendStatus,PLY_META.GetHull,PLY_META.GetHullDuck,PLY_META.GetJumpPower,PLY_META.GetLadderClimbSpeed,PLY_META.GetMaxArmor,PLY_META.GetMaxSpeed,PLY_META.GetName,PLY_META.GetPlayerColor,PLY_META.GetRagdollEntity,PLY_META.GetRunSpeed,PLY_META.GetShootPos,PLY_META.GetSlowWalkSpeed,PLY_META.GetStepSize,PLY_META.GetSuitPower,PLY_META.GetUnDuckSpeed,PLY_META.GetUserGroup,PLY_META.GetVehicle,PLY_META.GetViewEntity,PLY_META.GetViewModel,PLY_META.GetViewPunchAngles,PLY_META.GetWalkSpeed,PLY_META.GetWeapon,PLY_META.GetWeaponColor,PLY_META.GetWeapons,PLY_META.InVehicle,PLY_META.IsAdmin,PLY_META.IsBot,PLY_META.IsFrozen,PLY_META.IsMuted,PLY_META.IsPlayingTaunt,PLY_META.IsSpeaking,PLY_META.IsSprinting,PLY_META.IsSuitEquipped,PLY_META.IsSuperAdmin,PLY_META.IsTyping,PLY_META.IsUserGroup,PLY_META.IsWalking,PLY_META.KeyDown,PLY_META.KeyDownLast,PLY_META.KeyPressed,PLY_META.KeyReleased,PLY_META.OwnerSteamID64,PLY_META.Ping,PLY_META.ShouldDrawLocalPlayer,PLY_META.SteamID,PLY_META.SteamID64,PLY_META.Team,PLY_META.UserID,PLY_META.VoiceVolume

local player_methods,player_meta,wrap,unwrap=instance.Types.Player.Methods,instance.Types.Player,instance.Types.Player.Wrap,instance.Types.Player.Unwrap
local owrap,ounwrap=instance.WrapObject,instance.UnwrapObject
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local wep_meta,wwrap,wunwrap=instance.Types.Weapon,instance.Types.Weapon.Wrap,instance.Types.Weapon.Unwrap
local veh_meta,vhwrap,vhunwrap=instance.Types.Vehicle,instance.Types.Vehicle.Wrap,instance.Types.Vehicle.Unwrap

instance:AddHook("initialize",function()
player_meta.__tostring=ent_meta.__tostring
end)
player_meta.GetPlayer=player_meta.Unwrap





function player_methods:isAlive()
return Ply_Alive(unwrap(self))
end




function player_methods:getArmor()
return Ply_Armor(unwrap(self))
end




function player_methods:getMaxArmor()
return Ply_GetMaxArmor(unwrap(self))
end




function player_methods:getSuitPower()
return Ply_GetSuitPower(unwrap(self))
end




function player_methods:isSuitEquipped()
return Ply_IsSuitEquipped(unwrap(self))
end




function player_methods:getCrouchedWalkSpeed()
return Ply_GetCrouchedWalkSpeed(unwrap(self))
end




function player_methods:getDuckSpeed()
return Ply_GetDuckSpeed(unwrap(self))
end




function player_methods:getUnDuckSpeed()
return Ply_GetUnDuckSpeed(unwrap(self))
end




function player_methods:getLadderClimbSpeed()
return Ply_GetLadderClimbSpeed(unwrap(self))
end




function player_methods:getMaxSpeed()
return Ply_GetMaxSpeed(unwrap(self))
end




function player_methods:getRunSpeed()
return Ply_GetRunSpeed(unwrap(self))
end




function player_methods:getSlowWalkSpeed()
return Ply_GetSlowWalkSpeed(unwrap(self))
end




function player_methods:getWalkSpeed()
return Ply_GetWalkSpeed(unwrap(self))
end




function player_methods:getJumpPower()
return Ply_GetJumpPower(unwrap(self))
end




function player_methods:getFriction()
return Ent_GetFriction(unwrap(self))*cvars.Number("sv_friction")
end




function player_methods:getStepSize()
return Ply_GetStepSize(unwrap(self))
end




function player_methods:isCrouching()
return Ply_Crouching(unwrap(self))
end




function player_methods:getDeaths()
return Ply_Deaths(unwrap(self))
end




function player_methods:isFlashlightOn()
return Ply_FlashlightIsOn(unwrap(self))
end




function player_methods:isNoclipped()
return Ent_GetMoveType(unwrap(self))==MOVETYPE_NOCLIP
end




function player_methods:getFrags()
return Ply_Frags(unwrap(self))
end




function player_methods:getActiveWeapon()
return wwrap(Ply_GetActiveWeapon(unwrap(self)))
end




function player_methods:getAimVector()
return vwrap(Ply_GetAimVector(unwrap(self)))
end




function player_methods:getFOV()
return Ply_GetFOV(unwrap(self))
end




function player_methods:getName()
return Ply_GetName(unwrap(self))
end




function player_methods:getEntityInUse()
return owrap(Ply_GetEntityInUse(unwrap(self)))
end




function player_methods:getShootPos()
return vwrap(Ply_GetShootPos(unwrap(self)))
end




function player_methods:inVehicle()
return Ply_InVehicle(unwrap(self))
end




function player_methods:getVehicle()
return vhwrap(Ply_GetVehicle(unwrap(self)))
end




function player_methods:isAdmin()
return Ply_IsAdmin(unwrap(self))
end




function player_methods:isBot()
return Ply_IsBot(unwrap(self))
end




function player_methods:isFrozen()
return Ply_IsFrozen(unwrap(self))
end




function player_methods:isSuperAdmin()
return Ply_IsSuperAdmin(unwrap(self))
end





function player_methods:isUserGroup(group)
return Ply_IsUserGroup(unwrap(self),group)
end




function player_methods:getUserGroup()
return Ply_GetUserGroup(unwrap(self))
end




function player_methods:getPing()
return Ply_Ping(unwrap(self))
end




function player_methods:getSteamID()
return Ply_SteamID(unwrap(self))
end








function player_methods:getSteamID64(owner)
if owner then
 return Ply_OwnerSteamID64(unwrap(self))
else
 return Ply_SteamID64(unwrap(self))
end
end




function player_methods:getTeam()
return Ply_Team(unwrap(self))
end




function player_methods:getTeamName()
return team.GetName(Ply_Team(unwrap(self)))
end




function player_methods:getUserID()
return Ply_UserID(unwrap(self))
end




function player_methods:getEyeTrace()
return SF.StructWrapper(instance,Ply_GetEyeTrace(unwrap(self)),"TraceResult")
end




function player_methods:getViewEntity()
return owrap(Ply_GetViewEntity(unwrap(self)))
end





function player_methods:getViewModel()
return owrap(Ply_GetViewModel(unwrap(self),0))
end



function player_methods:getViewPunchAngles()
return awrap(Ply_GetViewPunchAngles(unwrap(self)))
end




function player_methods:getWeapons()
return instance.Sanitize(Ply_GetWeapons(unwrap(self)))
end





function player_methods:getWeapon(wep)
checkluatype(wep,TYPE_STRING)
return wwrap(Ply_GetWeapon(unwrap(self),wep))
end






function player_methods:getWeaponColor()
return vwrap(Ply_GetWeaponColor(unwrap(self)))
end






function player_methods:getPlayerColor()
return vwrap(Ply_GetPlayerColor(unwrap(self)))
end





function player_methods:getAmmoCount(id)
if!isnumber(id)&&!isstring(id)then SF.ThrowTypeError("number or string",SF.GetType(id),2)end

 return Ply_GetAmmoCount(unwrap(self),id)
end




function player_methods:isTyping()
return Ply_IsTyping(unwrap(self))
end




function player_methods:isSprinting()
return Ply_IsSprinting(unwrap(self))
end





function player_methods:isWalking()
return Ply_IsWalking(unwrap(self))
end



function player_methods:getDeathRagdoll()
return owrap(Ply_GetRagdollEntity(unwrap(self)))
end





function player_methods:keyDown(key)
return Ply_KeyDown(unwrap(self),key)
end





function player_methods:keyDownLast(key)
return Ply_KeyDownLast(unwrap(self),key)
end





function player_methods:keyPressed(key)
return Ply_KeyPressed(unwrap(self),key)
end





function player_methods:keyReleased(key)
return Ply_KeyReleased(unwrap(self),key)
end



function player_methods:isPlayingTaunt()
return Ply_IsPlayingTaunt(unwrap(self))
end





function player_methods:getHull()
local mins,maxs=Ply_GetHull(unwrap(self))
return vwrap(mins),vwrap(maxs)
end





function player_methods:getHullDuck()
local mins,maxs=Ply_GetHullDuck(unwrap(self))
return vwrap(mins),vwrap(maxs)
end

 do



 function player_methods:getFriendStatus()
checkpermission(instance,nil,"player.getFriendStatus")
return Ply_GetFriendStatus(unwrap(self))
end




 function player_methods:isMuted()
return Ply_IsMuted(unwrap(self))
end




 function player_methods:isSpeaking()
return Ply_IsSpeaking(unwrap(self))
end




 function player_methods:voiceVolume()
return Ply_VoiceVolume(unwrap(self))
end







 function player_methods:playGesture(animation,loop,slot,weight)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 if slot==nil then
 slot=GESTURE_SLOT_CUSTOM
 else
 checkvalidnumber(slot)
if slot<0||slot>6 then return end
 end

 if weight==nil then weight=1 else checkvalidnumber(weight)end

 if isstring(animation)then
 animation=Ent_GetSequenceActivity(ply,Ent_LookupSequence(ply,animation))
elseif!isnumber(animation)then
 SF.ThrowTypeError("number or string",SF.GetType(animation),2)
end

 Ply_AnimResetGestureSlot(ply,slot)
Ply_AnimRestartGesture(ply,slot,animation,!loop)
Ply_AnimSetGestureWeight(ply,slot,weight)
end




 function player_methods:resetGesture(slot)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 if slot==nil then slot=GESTURE_SLOT_CUSTOM else checkvalidnumber(slot)end

 Ply_AnimResetGestureSlot(ply,slot)
end





 function player_methods:setGestureWeight(slot,weight)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 if slot==nil then slot=GESTURE_SLOT_CUSTOM else checkvalidnumber(slot)end
 if weight==nil then weight=1 else checkvalidnumber(weight)end

 Ply_AnimSetGestureWeight(ply,slot,weight)
end









 function player_methods:setAnimation(seq,progress,rate,loop,auto_advance,act)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 if isstring(seq)then
 seq=Ent_LookupSequence(ply,seq)
elseif!isnumber(seq)then
 SF.ThrowTypeError("number or string",SF.GetType(seq),2)
end

 if progress==nil then progress=0 else checkvalidnumber(progress)end
 if rate==nil then rate=1 else checkvalidnumber(rate)end
 if loop==nil then loop=false else checkluatype(loop,TYPE_BOOL)end
 if auto_advance==nil then auto_advance=true else checkluatype(auto_advance,TYPE_BOOL)end

 if act~=nil then
 if isstring(act)then
 act=Ent_LookupSequence(ply,act)
elseif!isnumber(act)then
 SF.ThrowTypeError("number, string or nil",SF.GetType(act),2)
end
 end

 Ent_SetCycle(ply,progress)

local anim=playerAnimAdd(ply,{})
anim.sequence=seq
 anim.activity=act
 anim.rate=rate
 anim.loop=loop
 anim.auto=auto_advance
 anim.bounce=false
 anim.min=0
 anim.max=1

 anim.range=1
 anim.progress=progress
 anim.duration=Ent_SequenceDuration(ply,seq)
end



 function player_methods:resetAnimation()
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 playerAnimRemove(ply)
end




 function player_methods:setAnimationActivity(act)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 if isstring(act)then
 act=Ent_LookupSequence(ply,act)
elseif act~=nil&&!isnumber(act)then
 SF.ThrowTypeError("number, string or nil",SF.GetType(act),2)
end

 anim.activity=act
 end




 function player_methods:setAnimationProgress(progress)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 checkvalidnumber(progress)

anim.progress=progress
 end




 function player_methods:setAnimationTime(time)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 checkvalidnumber(time)

anim.progress=(time/ anim.duration - anim.min)*(1/ anim.range)
end




 function player_methods:setAnimationRate(rate)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 checkvalidnumber(rate)

anim.rate=rate
 end




 function player_methods:setAnimationAutoAdvance(auto_advance)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 checkluatype(auto_advance,TYPE_BOOL)

anim.auto=auto_advance
 end




 function player_methods:setAnimationBounce(bounce)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 checkluatype(bounce,TYPE_BOOL)

anim.bounce=bounce
 end




 function player_methods:setAnimationLoop(loop)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 checkluatype(loop,TYPE_BOOL)

anim.loop=loop
 end





 function player_methods:setAnimationRange(min,max)
local ply=unwrap(self)
if instance.owner~=ply then checkpermission(instance,ply,"entities.setRenderProperty")end

 local anim=playerAnimGet(ply)
if!anim then SF.Throw("No animation is playing.",2)end

 checkvalidnumber(min)
checkvalidnumber(max)

anim.min=math.max(min,0)
anim.max=math.min(max,1)
anim.range=anim.max - anim.min
 end




 function player_methods:isPlayingAnimation()
local ply=unwrap(self)
return playerAnimGet(ply)~=nil
 end




 function player_methods:getAnimationProgress()
local ply=unwrap(self)
local anim=playerAnimGet(ply)

if!anim then return 0 end
 return anim.progress
 end




 function player_methods:getAnimationTime()
local ply=unwrap(self)
local anim=playerAnimGet(ply)

if!anim then return 0 end
 return(anim.progress*anim.range+anim.min)*anim.duration
 end




 function player_methods:shouldDrawLocalPlayer()
return Ply_ShouldDrawLocalPlayer(unwrap(self))
end
end

end
