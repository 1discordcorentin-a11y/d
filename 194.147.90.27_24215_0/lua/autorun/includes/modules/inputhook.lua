-- oink.industries
-- lua source: lua/autorun/includes/modules/inputhook.lua
















local IsValid=IsValid
local pairs=pairs
local istable=istable
local IsGameUIVisible=gui.IsGameUIVisible
local IsConsoleVisible=gui.IsConsoleVisible

_G.inputhook={}

local KeyCallbacks={}


local function OnPlayerButtonDown(ply,button)

if IsGameUIVisible()||IsConsoleVisible()then return end


 if ply~=LocalPlayer()then return end

 local callbacks=KeyCallbacks[button]
if!callbacks then return end

 for name,callback in pairs(callbacks)do
 if istable(name)then
 if IsValid(name)then
 callback(name,button)
else
 callbacks[name]=nil
 end
 else
 callback(button)
end
 end
end
hook.Add("PlayerButtonDown","InputHookSystem",OnPlayerButtonDown)








function inputhook.Add(key,name,callback)
if!(key&&callback)then return end

 KeyCallbacks[key]=KeyCallbacks[key]||{}
KeyCallbacks[key][name]=callback
end

function inputhook.AddKeyPress(key,name,callback)
inputhook.Add(key,name,callback)
end

function inputhook.AddKeyRelease(key,name,callback)


inputhook.Add(key,name,callback)
end







function inputhook.Remove(key,name)
if!KeyCallbacks[key]then return end
 KeyCallbacks[key][name]=nil
end
