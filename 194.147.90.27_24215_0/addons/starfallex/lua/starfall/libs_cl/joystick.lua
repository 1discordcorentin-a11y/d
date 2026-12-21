-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/joystick.lua
if!SF.Require("joystick")then return function()end end

local next_updates={}

local function refresh(enum)
enum=math.Clamp(math.floor(enum),0,12)
if CurTime()~=next_updates[enum]then
 next_updates[enum]=CurTime()
joystick.refresh(enum)
end
end





SF.RegisterLibrary("joystick")

return function(instance)

local joystick_library=instance.Libraries.joystick






function joystick_library.getAxis(enum,axis)
refresh(enum)
return joystick.axis(enum,axis)
end





function joystick_library.getPov(enum,pov)
refresh(enum)
return joystick.pov(enum,pov)
end





function joystick_library.getButton(enum,button)
refresh(enum)
return joystick.button(enum,button)
end




function joystick_library.getName(enum)
refresh(enum)
return joystick.name(enum)
end



function joystick_library.numJoysticks()
return joystick.count()
end




function joystick_library.numAxes(enum)
refresh(enum)
return joystick.count(enum,1)
end




function joystick_library.numButtons(enum)
refresh(enum)
return joystick.count(enum,2)
end




function joystick_library.numPovs(enum)
refresh(enum)
return joystick.count(enum,3)
end

end
