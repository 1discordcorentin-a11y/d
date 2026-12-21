-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/usercmd.lua
local CUSERCMD_META=FindMetaTable("CUserCmd")
local CMOVEDATA_META=FindMetaTable("CMoveData")






SF.RegisterType("CUserCmd",true,false,CUSERCMD_META)






SF.RegisterType("CMoveData",true,false,CMOVEDATA_META)

return function(instance)
local usercmd_methods,usercmd_meta,cwrap,cunwrap=instance.Types.CUserCmd.Methods,instance.Types.CUserCmd,instance.Types.CUserCmd.Wrap,instance.Types.CUserCmd.Unwrap
 local awrap,aunwrap=instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
 local vwrap,vunwrap=instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

 usercmd_meta.__tostring=function(self)
return "CUserCmd [".. cunwrap(self):CommandNumber().. "]"
end



 function usercmd_methods:getCommandNumber()
return cunwrap(self):CommandNumber()
end



 function usercmd_methods:getButtons()
return cunwrap(self):GetButtons()
end



 function usercmd_methods:getForwardSpeed()
return cunwrap(self):GetForwardMove()
end



 function usercmd_methods:getImpulse()
return cunwrap(self):GetImpulse()
end



 function usercmd_methods:getMouseWheel()
return cunwrap(self):GetMouseWheel()
end



 function usercmd_methods:getMouseX()
return cunwrap(self):GetMouseX()
end



 function usercmd_methods:getMouseY()
return cunwrap(self):GetMouseY()
end



 function usercmd_methods:getSideSpeed()
return cunwrap(self):GetSideMove()
end



 function usercmd_methods:getUpSpeed()
return cunwrap(self):GetUpMove()
end



 function usercmd_methods:getEyeAngles()
return awrap(cunwrap(self):GetViewAngles())
end



 function usercmd_methods:isForced()
return cunwrap(self):IsForced()
end




 function usercmd_methods:keyDown(buttons)
return cunwrap(self):KeyDown(buttons)
end



 function usercmd_methods:getTickCount()
return cunwrap(self):TickCount()
end

 local movedata_methods,movedata_meta,mwrap,munwrap=instance.Types.CMoveData.Methods,instance.Types.CMoveData,instance.Types.CMoveData.Wrap,instance.Types.CMoveData.Unwrap
 movedata_meta.__tostring=function(self)
return "CMoveData"
end



 function movedata_methods:getEyeAngles()
return awrap(munwrap(self):GetAngles())
end



 function movedata_methods:getButtons()
return munwrap(self):GetButtons()
end



 function movedata_methods:getForwardSpeed()
return munwrap(self):GetForwardSpeed()
end



 function movedata_methods:getImpulse()
return munwrap(self):GetImpulseCommand()
end



 function movedata_methods:getMaxClientSpeed()
return munwrap(self):GetMaxClientSpeed()
end



 function movedata_methods:getMaxSpeed()
return munwrap(self):GetMaxSpeed()
end



 function movedata_methods:getOldButtons()
return munwrap(self):GetOldButtons()
end



 function movedata_methods:getOrigin()
return vwrap(munwrap(self):GetOrigin())
end



 function movedata_methods:getSideSpeed()
return munwrap(self):GetSideSpeed()
end



 function movedata_methods:getUpSpeed()
return munwrap(self):GetUpSpeed()
end



 function movedata_methods:getVelocity()
return vwrap(munwrap(self):GetVelocity())
end




 function movedata_methods:keyDown(buttons)
return munwrap(self):KeyDown(buttons)
end




 function movedata_methods:keyPressed(buttons)
return munwrap(self):KeyPressed(buttons)
end




 function movedata_methods:keyReleased(buttons)
return munwrap(self):KeyReleased(buttons)
end




 function movedata_methods:keyDownLast(buttons)
return munwrap(self):KeyDownLast(buttons)
end
end
