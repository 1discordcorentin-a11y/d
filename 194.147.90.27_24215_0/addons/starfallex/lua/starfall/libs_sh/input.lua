-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/input.lua

local registerprivilege=SF.Permissions.registerPrivilege
local haspermission=SF.Permissions.hasAccess
local checkluatype=SF.CheckLuaType
local inputLockCooldown
 do
 inputLockCooldown=CreateConVar("sf_input_lock_cooldown",10,FCVAR_ARCHIVE,"Cooldown for input.lockControls() in seconds",0)
end


local PlayerButtonDown,PlayerButtonUp
if game.SinglePlayer()then
 PlayerButtonDown,PlayerButtonUp="SF_PlayerButtonDown","SF_PlayerButtonUp"

















do
 net.Receive("sf_relayinput",function(len,ply)
local down=net.ReadBool()
local key=net.ReadInt(16)
if down then
 hook.Run("SF_PlayerButtonDown",LocalPlayer(),key)
else
 hook.Run("SF_PlayerButtonUp",LocalPlayer(),key)
end
 end)
end
else
 PlayerButtonDown,PlayerButtonUp="PlayerButtonDown","PlayerButtonUp"
end





registerprivilege("input","Input","Allows the user to see what buttons you're pressing.",{client={}})
registerprivilege("input.chat","Input","Allows the user to see your chat keypresses.",{client={default=1}})
registerprivilege("input.bindings","Input","Allows the user to see your bindings.",{client={default=1}})
registerprivilege("input.emulate","Input","Allows starfall to emulate user input.",{client={default=1}})
registerprivilege("input.lockcontrols","Input","Allows starfall to lock game control input.",{client={default=5}})
registerprivilege("input.enablecursor","Input","Allows starfall to enable the game's cursor.",{client={default=5}})

local controlsLocked=false
local function unlockControls(instance)
instance.data.input.controlsLocked=false
 controlsLocked=false
 hook.Remove("PlayerBindPress","sf_keyboard_blockinput")
hook.Remove(PlayerButtonDown,"sf_keyboard_unblockinput")
end

local function lockControls(instance)
instance.data.input.controlsLocked=true
 controlsLocked=true
 LocalPlayer():ChatPrint("Starfall locked your controls. Press 'Alt' to regain control.")

hook.Add("PlayerBindPress","sf_keyboard_blockinput",function(ply,bind,pressed)
if bind~="+attack"&&bind~="+attack2"then return true end
 end)
hook.Add(PlayerButtonDown,"sf_keyboard_unblockinput",function(ply,but)
if but==KEY_LALT||but==KEY_RALT then
 unlockControls(instance)
end
 end)
end

net.Receive("starfall_lock_control",function()
local ent=net.ReadEntity()
if ent:IsValid()then
 local instance=ent.instance
 if instance&&!instance.error then
 if net.ReadBool()then
 lockControls(instance)
else
 unlockControls(instance)
end
 end
 end
end)

local isChatOpen=false
hook.Add("StartChat","SF_StartChat",function()isChatOpen=true end)
hook.Add("FinishChat","SF_StartChat",function()isChatOpen=false end)


local function CheckButtonPerms(instance,ply,button)
if!IsFirstTimePredicted()&&!game.SinglePlayer()then return false end
 if instance.player~=SF.Superuser then
 if!haspermission(instance,nil,"input")then return false end
 if isChatOpen&&!haspermission(instance,nil,"input.chat")then
 local isMouse=button>=MOUSE_FIRST&&button<=MOUSE_LAST
 local isJoy=button>=JOYSTICK_FIRST&&button<=JOYSTICK_LAST
 if!isMouse&&!isJoy then return false end
 end
 end

 return true,{button}
end






SF.hookAdd(PlayerButtonDown,"inputpressed",CheckButtonPerms)






SF.hookAdd(PlayerButtonUp,"inputreleased",CheckButtonPerms)







SF.hookAdd("PlayerBindPress","inputbindpressed",function(instance,ply,bind)
if instance.player==SF.Superuser||haspermission(instance,nil,"input")then
 return true,{bind}
end
 return false
end,
function(instance,args,ply)
if args[1]&&args[2]&&instance.player==LocalPlayer()then return true end
end)







SF.hookAdd("InputMouseApply","mousemoved",function(instance,_,x,y)
if instance.player==SF.Superuser||haspermission(instance,nil,"input")then
 if x~=0||y~=0 then
 return true,{x,y}
end
 return false
 end
 return false
end)






SF.hookAdd("StartCommand","mousewheeled",function(instance,ply,cmd)
if instance.player==SF.Superuser||haspermission(instance,nil,"input")then
 local delta=cmd:GetMouseWheel()
if delta~=0 then
 return true,{delta}
end
 return false
 end
 return false
end)

local wpanel=vgui.GetWorldPanel()
local oldOnMouseWheeled=wpanel.OnMouseWheeled||function()end
function wpanel:OnMouseWheeled(delta)
oldOnMouseWheeled(self,delta)
for inst,_ in pairs(SF.allInstances)do
 if inst.player==SF.Superuser||haspermission(inst,nil,"input")then
 inst:runScriptHook("mousewheeled",delta)
end
 end
end






SF.RegisterLibrary("input")


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local ents_methods,ent_meta,ewrap,eunwrap=instance.Types.Entity.Methods,instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap

local lockedControlCooldown=0

local inputdata={controlsLocked=false,cursorEnabled=false}
instance.data.input=inputdata

instance:AddHook("deinitialize",function()
if inputdata.cursorEnabled then
 gui.EnableScreenClicker(false)
end
 if inputdata.controlsLocked then
 unlockControls(instance)
end
end)

instance:AddHook("starfall_hud_disconnected",function()
if inputdata.cursorEnabled then
 gui.EnableScreenClicker(false)
end
end)


local input_library=instance.Libraries.input
local vwrap=instance.Types.Vector.Wrap






function input_library.lookupBinding(binding)
checkluatype(binding,TYPE_STRING)

checkpermission(instance,nil,"input")

local bind=input.LookupBinding(binding)
if bind then
 bind=bind:upper()

return instance.env.KEY[bind]||instance.env.MOUSE[bind],bind
 end
end





function input_library.lookupKeyBinding(key)
checkluatype(key,TYPE_NUMBER)
checkpermission(instance,nil,"input.bindings")
return input.LookupKeyBinding(key)
end





function input_library.isKeyDown(key)
checkluatype(key,TYPE_NUMBER)

checkpermission(instance,nil,"input")
if isChatOpen&&!(instance.player==SF.Superuser||haspermission(instance,nil,"input.chat"))then return false end

 return input.IsKeyDown(key)
end





function input_library.isMouseDown(key)
checkluatype(key,TYPE_NUMBER)

checkpermission(instance,nil,"input")

return input.IsMouseDown(key)
end





function input_library.getKeyName(key)
checkluatype(key,TYPE_NUMBER)

checkpermission(instance,nil,"input")

return input.GetKeyName(key)
end




function input_library.isShiftDown()
checkpermission(instance,nil,"input")

return input.IsShiftDown()
end




function input_library.isControlDown()
checkpermission(instance,nil,"input")

return input.IsControlDown()
end





function input_library.getCursorPos()
checkpermission(instance,nil,"input")

return input.GetCursorPos()
end




function input_library.getCursorVisible()
checkpermission(instance,nil,"input")

return vgui.CursorVisible()
end






function input_library.screenToVector(x,y)
checkpermission(instance,nil,"input")
checkluatype(x,TYPE_NUMBER)
checkluatype(y,TYPE_NUMBER)
return vwrap(gui.ScreenToVector(x,y))
end




function input_library.enableCursor(enabled)
checkluatype(enabled,TYPE_BOOL)
checkpermission(instance,nil,"input.enablecursor")

inputdata.cursorEnabled=enabled
 gui.EnableScreenClicker(enabled)
end




function input_library.selectWeapon(weapon)
local ent=eunwrap(weapon)
if!(ent:IsWeapon()&&ent:IsCarriedByLocalPlayer())then SF.Throw("This weapon is not your own!",2)end
 checkpermission(instance,nil,"input.emulate")
input.SelectWeapon(ent)
end





function input_library.setCursorPos(x,y)
checkpermission(instance,nil,"input.emulate")

if!vgui.CursorVisible()then
 SF.Throw("Your cursor is not visible",2)
end

 checkluatype(x,TYPE_NUMBER)
checkluatype(y,TYPE_NUMBER)

input.SetCursorPos(x,y)
end




function input_library.lockControls(enabled)
checkluatype(enabled,TYPE_BOOL)
checkpermission(instance,nil,"input.lockcontrols")

if enabled then
 if lockedControlCooldown+inputLockCooldown:GetFloat()>CurTime()then
 SF.Throw("Cannot lock the player's controls yet",2)
end
 lockedControlCooldown=CurTime()
lockControls(instance)
else
 unlockControls(instance)
end
end




function input_library.isControlLocked()
return controlsLocked
end




function input_library.canLockControls()
return instance.player==SF.Superuser||(haspermission(instance,nil,"input.lockcontrols")&&lockedControlCooldown+inputLockCooldown:GetFloat()<=CurTime())
end




function input_library.isGameUIVisible()
return gui.IsGameUIVisible()
end







input_library.getAnalogValue=input.GetAnalogValue

end
