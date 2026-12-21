-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/notification.lua
local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege


registerprivilege("notification","Create notifications","Allows the user to create notifications on their screen",{client={default=5}})






SF.RegisterLibrary("notification")

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local notifications={}
instance:AddHook("deinitialize",function()
for n,_ in pairs(notifications)do
 notification.Kill(n)
end
end)


local notification_library=instance.Libraries.notification










function notification_library.addLegacy(text,type,length)
checkpermission(instance,nil,"notification")
checkluatype(text,TYPE_STRING)
checkluatype(type,TYPE_NUMBER)
checkluatype(length,TYPE_NUMBER)
length=math.Clamp(length,1,30)
notification.AddLegacy(text,type,length)
end






function notification_library.addProgress(id,text,progress)
checkpermission(instance,nil,"notification")
checkluatype(id,TYPE_STRING)
checkluatype(text,TYPE_STRING)
if progress~=nil then
 checkluatype(progress,TYPE_NUMBER)
progress=math.Clamp(progress,0,1)
end

 if#id>256 then SF.Throw("ID is greater than 256 limit!",2)end
 if#text>256 then SF.Throw("Text is greater than 256 limit!",2)end


 id="SF:"..instance.playerid64..id

 notification.AddProgress(id,text,progress)
notifications[id]=true
end



function notification_library.kill(id)
checkpermission(instance,nil,"notification")
checkluatype(id,TYPE_STRING)

id="SF:"..instance.playerid64..id

 if notifications[id]then
 notification.Kill(id)
notifications[id]=nil
 end
end

end
