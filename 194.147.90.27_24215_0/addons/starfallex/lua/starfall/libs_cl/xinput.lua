-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/xinput.lua
if!SF.Require("xinput")then return function()end end

local checkluatype=SF.CheckLuaType







SF.hookAdd("xinputConnected","xinputconnected")







SF.hookAdd("xinputDisconnected","xinputdisconnected")








SF.hookAdd("xinputPressed","xinputpressed")








SF.hookAdd("xinputReleased","xinputreleased")









SF.hookAdd("xinputTrigger","xinputtrigger")










SF.hookAdd("xinputStick","xinputstick")





SF.RegisterLibrary("xinput")


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local xinputRumble={}
for i=0,3 do
 xinputRumble[i]={0,0}
end

instance:AddHook("deinitialize",function()
for i=0,3 do
 local rumble=xinputRumble[i]
if rumble[1]>0||rumble[2]>0 then
 xinput.setRumble(i,0,0)
end
 end
end)


local xinput_library=instance.Libraries.xinput






xinput_library.getState=xinput.getState







xinput_library.getButton=xinput.getButton







xinput_library.getTrigger=xinput.getTrigger








xinput_library.getStick=xinput.getStick







xinput_library.getBatteryLevel=xinput.getBatteryLevel





xinput_library.getControllers=xinput.getControllers





function xinput_library.setRumble(id,softPercent,hardPercent)

checkluatype(id,TYPE_NUMBER)
id=math.floor(id)
xinput.setRumble(id,softPercent,hardPercent)
xinputRumble[id][1]=softPercent
 xinputRumble[id][2]=hardPercent
end

end
