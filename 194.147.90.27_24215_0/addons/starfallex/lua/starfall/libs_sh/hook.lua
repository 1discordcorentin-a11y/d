-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/hook.lua

local checkluatype=SF.CheckLuaType
local haspermission=SF.Permissions.hasAccess
local registerprivilege=SF.Permissions.registerPrivilege

local ENT_META=FindMetaTable("Entity")
local Ent_IsValid=ENT_META.IsValid


local function returnOnlyOnYourself(instance,args,ply)
if args[1]&&(instance.player==ply||instance.player==SF.Superuser)then return args[2]end
end


local function returnOnlyOnYourselfFalse(instance,args,ply)
if args[1]&&args[2]==false&&(instance.player==ply||instance.player==SF.Superuser)then return false end
end

local add=SF.hookAdd








































































































































































































































































do







 add("StartChat")





add("FinishChat")










add("OnPlayerChat","playerchat",nil,function(instance,ret)
if ret[1]&&ret[2]&&(instance.player==LocalPlayer()||instance.player==SF.Superuser)then return true end
 end)







add("ChatTextChanged",nil,function(instance,txt)
if instance.player==SF.Superuser||haspermission(instance,nil,"input.chat")then
 return true,{txt}
end
 return false
 end)






add("NetworkEntityCreated")









add("NotifyShouldTransmit")


gameevent.Listen("player_hurt")
SF.hookAdd("player_hurt","playerhurt",function(instance,data)
return true,{instance.WrapObject(Player(data.userid)),instance.WrapObject(Player(data.attacker)),data.health}
end)







add("PlayerStartVoice",nil,nil,function(instance,args,ply)
if args[1]&&args[2]==true&&SF.IsHUDActive(instance.entity)then
 return true
 end
 end)









add("AdjustMouseSensitivity",nil,nil,function(instance,args,ply)
if args[1]&&isnumber(args[2])&&SF.IsHUDActive(instance.entity)then
 return args[2]
end
 end)






add("PlayerEndVoice")





add("OnContextMenuOpen")





add("OnContextMenuClose")






add("CreateMove")
end











add("PlayerNoClip")











add("PlayerFootstep",nil,function(instance,ply,pos,foot,sound,volume)
return true,{
instance.WrapObject(ply),
instance.Types.Vector.Wrap(pos),
foot,
sound,
volume,
}
end,returnOnlyOnYourself)







add("OnPlayerJump")









add("OnPlayerHitGround")







add("KeyPress")







add("KeyRelease")







add("GravGunPunt")








add("PhysgunPickup")







add("PhysgunDrop")








add("PlayerSwitchWeapon",nil,nil,returnOnlyOnYourselfFalse)









add("PlayerAmmoChanged")








add("DoAnimationEvent")








add("OnEntityCreated",nil,function(instance,ent)
timer.Simple(0,function()
instance:runScriptHook("onentitycreated",instance.WrapObject(ent))
end)
return false
end)














add("PropBreak")








add("EntityFireBullets",nil,function(instance,ent,data)
return true,{instance.WrapObject(ent),SF.StructWrapper(instance,data,"Bullet")}
end,function(instance,ret,ent,data)
if ret[1]&&isfunction(ret[2])then
 local originalCallback=data.Callback
 data.Callback=function(attacker,tr,dmginfo)
instance:runFunction(ret[2],instance.WrapObject(attacker),SF.StructWrapper(instance,tr,"TraceResult"))
if originalCallback then return originalCallback(attacker,tr,dmginfo)end
 end
 return true
 end
end,true)







add("PostEntityFireBullets",nil,function(instance,ent,data)
local ret=SF.StructWrapper(instance,data,"Bullet")
ret.Trace=SF.StructWrapper(instance,data.Trace,"TraceResult")
return true,{instance.WrapObject(ent),ret}
end)







add("EntityEmitSound",nil,function(instance,data)
return true,{SF.StructWrapper(instance,data,"EmitSoundInfo")}
end,function(instance,ret,data)
if ret[1]&&ret[2]==false&&(instance.player==SF.Superuser||haspermission(instance,data.Entity,"entities.emitSound"))then
 return ret[2]
end
end)









add("EndEntityDriving")







add("StartEntityDriving")





add("Tick")







add("StartCommand")








add("SetupMove")







add("FinishMove")








add("StarfallError",nil,function(instance,ent,owner,errply,_,err)
return true,{instance.WrapObject(ent),instance.WrapObject(errply),err}
end)










gameevent.Listen("player_changename")
add("player_changename","playerchangename",function(instance,data)
return true,{instance.WrapObject(Player(data.userid)),data.oldname,data.newname}
end)









gameevent.Listen("player_connect")
add("player_connect","playerconnect",function(instance,data)
return true,{data.networkid,data.name,data.userid,data.bot==1}
end)










gameevent.Listen("player_disconnect")
add("player_disconnect","playerdisconnect",function(instance,data)
return true,{data.networkid,data.name,instance.WrapObject(Player(data.userid)),data.reason,data.bot==1}
end)





SF.RegisterLibrary("hook")


return function(instance)

instance:AddHook("deinitialize",function()
SF.HookDestroyInstance(instance)
end)

local hook_library=instance.Libraries.hook
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local pwrap=instance.Types.Player.Wrap





function hook_library.add(hookname,name,func)
checkluatype(hookname,TYPE_STRING)
checkluatype(name,TYPE_STRING)
checkluatype(func,TYPE_FUNCTION)

hookname=string.lower(hookname)
local hooks=instance.hooks[hookname]
if!hooks then
 hooks=SF.HookTable()
instance.hooks[hookname]=hooks
 end
 hooks:add(name,func)

SF.HookAddInstance(instance,hookname)
end






function hook_library.run(hookname,...)
checkluatype(hookname,TYPE_STRING)

hookname=string.lower(hookname)
local hooks=instance.hooks[hookname]
if hooks then
 local tbl
 for name,func in hooks:pairs()do
 tbl={func(...)}
if tbl[1]~=nil then
 return unpack(tbl)
end
 end
 end
end










local hookrun=hook_library.run







function hook_library.runRemote(recipient,...)
local recipients
 if recipient then
 local ent=eunwrap(recipient)
if!ent.instance then SF.Throw("Entity has no starfall instance",2)end
 recipients={
[ent.instance]=true
}
else
 recipients=SF.allInstances
 end

 local owner=instance.player
 if owner==SF.Superuser then owner=game.GetWorld()end

 local argn=select("#",...)
local unsanitized=instance.Unsanitize({...})
local results={}
for k,_ in pairs(recipients)do
 local result
 if k==instance then
 result={true,hookrun("remote",ewrap(instance.entity),pwrap(owner),...)}
else
 result=k:runScriptHookForResult("remote",k.Types.Entity.Wrap(instance.entity),k.Types.Player.Wrap(owner),unpack(k.Sanitize(unsanitized),1,argn))
end

 if result[1]&&result[2]~=nil then
 local ok,ret=pcall(k.Unsanitize,{unpack(result,2)})
if ok then
 results[#results+1]=instance.Sanitize(ret)
else
 k:Error(SF.MakeError("'remote' hook returned invalid object!"))
end
 end

 end
 return results
end





function hook_library.remove(hookname,name)
checkluatype(hookname,TYPE_STRING)
checkluatype(name,TYPE_STRING)

hookname=string.lower(hookname)
local hooks=instance.hooks[hookname]
if hooks then
 hooks:remove(name)
if hooks:isEmpty()then
 instance.hooks[hookname]=nil
 SF.HookRemoveInstance(instance,hookname)
end
 end
end

end
