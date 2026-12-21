-- oink.industries
-- lua source: addons/improved-stacker/lua/improvedstacker/improvedstacker.lua
































local math=math
local hook=hook
local Angle=Angle
local Vector=Vector
local GetConVar=GetConVar
local duplicator=duplicator





module("improvedstacker",package.seeall)






MODE_WORLD=1
MODE_PROP=2


Modes={
[MODE_WORLD]=true,
[MODE_PROP]=true,
}


DIRECTION_FRONT=1
DIRECTION_BACK=2
DIRECTION_RIGHT=3
DIRECTION_LEFT=4
DIRECTION_UP=5
DIRECTION_DOWN=6


Directions={
[DIRECTION_FRONT]=true,
[DIRECTION_BACK]=true,
[DIRECTION_RIGHT]=true,
[DIRECTION_LEFT]=true,
[DIRECTION_UP]=true,
[DIRECTION_DOWN]=true,
}


ANGLE_ZERO=Angle(0,0,0)
VECTOR_FRONT=ANGLE_ZERO:Forward()
VECTOR_RIGHT=ANGLE_ZERO:Right()
VECTOR_UP=ANGLE_ZERO:Up()
VECTOR_BACK=-VECTOR_FRONT
VECTOR_LEFT=-VECTOR_RIGHT
VECTOR_DOWN=-VECTOR_UP



MAGIC_OFFSET=-0.5

















































































































































 do





 m_Ghosts=m_Ghosts||{}
m_LookingAt=m_LookingAt||nil
 m_LookedAt=m_LookedAt||nil




 function GetGhosts()
return m_Ghosts
 end



 function SetGhosts(tbl)
m_Ghosts=tbl
 end




 function GetLookingAt()
return m_LookingAt
 end



 function SetLookingAt(ent)
m_LookingAt=ent
 end




 function GetLookedAt()
return m_LookedAt
 end



 function SetLookedAt(ent)
m_LookedAt=ent
 end







 function ReleaseGhosts()
if#m_Ghosts==0 then return end

 for i=1,#m_Ghosts do
 if!IsValid(m_Ghosts[ i])then continue end
 SafeRemoveEntityDelayed(m_Ghosts[ i],0)
m_Ghosts[ i]=nil
 end
 end








 function Initialize(mode)
mode=mode||"stacker_improved"

SETTINGS_DEFAULT={
[mode.."_set_max_per_player"]="-1",
[mode.."_set_max_per_stack"]="15",
[mode.."_set_delay"]="0.5",
[mode.."_set_max_offsetx"]="200",
[mode.."_set_max_offsety"]="200",
[mode.."_set_max_offsetz"]="200",
[mode.."_set_force_freeze"]="0",
[mode.."_set_force_weld"]="0",
[mode.."_set_force_nocollide"]="0",
[mode.."_set_force_stayinworld"]="1",
}

SETTINGS_SANDBOX={
[mode.."_set_max_per_player"]="-1",
[mode.."_set_max_per_stack"]="30",
[mode.."_set_delay"]="0.5",
[mode.."_set_max_offsetx"]="1000",
[mode.."_set_max_offsety"]="1000",
[mode.."_set_max_offsetz"]="1000",
[mode.."_set_force_freeze"]="0",
[mode.."_set_force_weld"]="0",
[mode.."_set_force_nocollide"]="0",
[mode.."_set_force_stayinworld"]="0",
}

SETTINGS_DARKRP={
[mode.."_set_max_per_player"]="50",
[mode.."_set_max_per_stack"]="5",
[mode.."_set_delay"]="1",
[mode.."_set_max_offsetx"]="200",
[mode.."_set_max_offsety"]="200",
[mode.."_set_max_offsetz"]="200",
[mode.."_set_force_freeze"]="1",
[mode.."_set_force_weld"]="0",
[mode.."_set_force_nocollide"]="1",
[mode.."_set_force_stayinworld"]="1",
}

SETTINGS_SINGLEPLAYER={
[mode.."_set_max_per_player"]="-1",
[mode.."_set_max_per_stack"]="100",
[mode.."_set_delay"]="0",
[mode.."_set_max_offsetx"]="10000",
[mode.."_set_max_offsety"]="10000",
[mode.."_set_max_offsetz"]="10000",
[mode.."_set_force_freeze"]="0",
[mode.."_set_force_weld"]="0",
[mode.."_set_force_nocollide"]="0",
[mode.."_set_force_stayinworld"]="0",
}
end

end







DirectionFunctions={
[MODE_WORLD]={
[DIRECTION_FRONT]=function()return VECTOR_FRONT end,
[DIRECTION_BACK]=function()return VECTOR_BACK end,
[DIRECTION_RIGHT]=function()return VECTOR_RIGHT end,
[DIRECTION_LEFT]=function()return VECTOR_LEFT end,
[DIRECTION_UP]=function()return VECTOR_UP end,
[DIRECTION_DOWN]=function()return VECTOR_DOWN end,
},

[MODE_PROP]={
[DIRECTION_FRONT]=function(angle)return angle:Forward()end,
[DIRECTION_BACK]=function(angle)return -angle:Forward()end,
[DIRECTION_RIGHT]=function(angle)return angle:Right()end,
[DIRECTION_LEFT]=function(angle)return -angle:Right()end,
[DIRECTION_UP]=function(angle)return angle:Up()end,
[DIRECTION_DOWN]=function(angle)return -angle:Up()end,
}
}



DistanceFunctions={
[DIRECTION_FRONT]=function(min,max)return math.abs(max.x - min.x)end,
[DIRECTION_BACK]=function(min,max)return math.abs(max.x - min.x)end,
[DIRECTION_RIGHT]=function(min,max)return math.abs(max.y - min.y)end,
[DIRECTION_LEFT]=function(min,max)return math.abs(max.y - min.y)end,
[DIRECTION_UP]=function(min,max)return math.abs(max.z - min.z)end,
[DIRECTION_DOWN]=function(min,max)return math.abs(max.z - min.z)end,
}



OffsetFunctions={
[DIRECTION_FRONT]=function(angle,offset)return(angle:Forward()*offset.x)+(angle:Up()*offset.z)+(angle:Right()*offset.y)end,
[DIRECTION_BACK]=function(angle,offset)return(-angle:Forward()*offset.x)+(angle:Up()*offset.z)+(-angle:Right()*offset.y)end,
[DIRECTION_RIGHT]=function(angle,offset)return(angle:Right()*offset.x)+(angle:Up()*offset.z)+(-angle:Forward()*offset.y)end,
[DIRECTION_LEFT]=function(angle,offset)return(-angle:Right()*offset.x)+(angle:Up()*offset.z)+(angle:Forward()*offset.y)end,
[DIRECTION_UP]=function(angle,offset)return(angle:Up()*offset.x)+(-angle:Forward()*offset.z)+(angle:Right()*offset.y)end,
[DIRECTION_DOWN]=function(angle,offset)return(-angle:Up()*offset.x)+(angle:Forward()*offset.z)+(angle:Right()*offset.y)end,
}

RotationFunctions={
[DIRECTION_FRONT]=function(angle)return angle:Right(),angle:Up(),angle:Forward()end,
[DIRECTION_BACK]=function(angle)return -angle:Right(),angle:Up(),-angle:Forward()end,
[DIRECTION_RIGHT]=function(angle)return -angle:Forward(),angle:Up(),angle:Right()end,
[DIRECTION_LEFT]=function(angle)return angle:Forward(),angle:Up(),-angle:Right()end,
[DIRECTION_UP]=function(angle)return -angle:Right(),angle:Forward(),angle:Up()end,
[DIRECTION_DOWN]=function(angle)return angle:Right(),angle:Forward(),-angle:Up()end,
}







function GetDirection(stackMode,stackDir,angle)
return DirectionFunctions[ stackMode][ stackDir](angle)
end








function GetDistance(stackMode,stackDir,ent)
if stackMode==MODE_WORLD then
 return DistanceFunctions[ stackDir](ent:WorldSpaceAABB())
elseif stackMode==MODE_PROP then
 return DistanceFunctions[ stackDir](ent:OBBMins(),ent:OBBMaxs())
end
end







function GetOffset(stackMode,stackDir,angle,offset)

if stackMode==MODE_WORLD then
 local direction=DirectionFunctions[ stackMode][ stackDir]()
direction=direction*MAGIC_OFFSET
 return offset+direction

 elseif stackMode==MODE_PROP then
 local trueOffset=Vector()
trueOffset:Set(offset)
trueOffset.x=trueOffset.x+MAGIC_OFFSET
 return OffsetFunctions[ stackDir](angle,trueOffset)
end
end









function RotateAngle(stackMode,stackDir,angle,rotation)
local axisPitch,axisYaw,axisRoll=RotationFunctions[stackDir](angle)

angle:RotateAroundAxis(axisPitch,rotation.p)
angle:RotateAroundAxis(axisYaw,-rotation.y)
angle:RotateAroundAxis(axisRoll,rotation.r)
end
