-- oink.industries
-- lua source: gamemodes/base/gamemode/player_shd.lua






function GM:PlayerTraceAttack(ply,dmginfo,dir,trace)

return false

end





function GM:SetPlayerSpeed(ply,walk,run)

ply:SetWalkSpeed(walk)
ply:SetRunSpeed(run)

end








function GM:PlayerFootstep(ply,vPos,iFoot,strSoundName,fVolume,pFilter)
if IsValid(ply)&&!ply:Alive()then
 return true
 end













end





function GM:PlayerStepSoundTime(ply,iType,bWalking)

local fStepTime=350
 local fMaxSpeed=ply:GetMaxSpeed()

if iType==STEPSOUNDTIME_NORMAL||iType==STEPSOUNDTIME_WATER_FOOT then

 if fMaxSpeed<=100 then
 fStepTime=400
 elseif fMaxSpeed<=300 then
 fStepTime=350
 else
 fStepTime=250
 end

 elseif iType==STEPSOUNDTIME_ON_LADDER then

 fStepTime=450

 elseif iType==STEPSOUNDTIME_WATER_KNEE then

 fStepTime=600

 end


 if ply:Crouching()then
 fStepTime=fStepTime+50
 end

 return fStepTime

end






function GM:PlayerNoClip(pl,on)
if!on then return true end

 return game.SinglePlayer()&&IsValid(pl)&&pl:Alive()

end




function GM:FindUseEntity(ply,ent)





if!IsValid(ent)then
 local traceEnt=util.TraceLine({
start=ply:GetShootPos(),
endpos=ply:GetShootPos()+ply:GetAimVector()*72,
filter=ply
}).Entity
 if IsValid(traceEnt)then return traceEnt end
 end

 return ent

end




function GM:PlayerTick(ply,mv)
end




function GM:PlayerSwitchWeapon(ply,oldwep,newwep)

return false

end
