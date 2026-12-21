-- oink.industries
-- lua source: addons/ulib/lua/ulib/cl_init.lua
ULib=ULib||{}

include("ulib/shared/defines.lua")
include("ulib/shared/misc.lua")
include("ulib/shared/util.lua")
include("ulib/shared/tables.lua")
include("ulib/client/commands.lua")
include("ulib/shared/messages.lua")
include("ulib/shared/player.lua")
include("ulib/client/cl_util.lua")
include("ulib/client/draw.lua")
include("ulib/shared/commands.lua")
include("ulib/shared/sh_ucl.lua")
include("ulib/shared/plugin.lua")
include("ulib/shared/cami_global.lua")
include("ulib/shared/cami_ulib.lua")


local files=file.Find("ulib/modules/*.lua","LUA")
if#files>0 then
 for _,file in ipairs(files)do
 Msg("[ULIB] Loading SHARED module: ".. file .. "\n")
include("ulib/modules/".. file)
end
end


local files=file.Find("ulib/modules/client/*.lua","LUA")
if#files>0 then
 for _,file in ipairs(files)do
 Msg("[ULIB] Loading CLIENT module: ".. file .. "\n")
include("ulib/modules/client/".. file)
end
end

local needs_auth={}

local function onEntCreated(ent)
if ent:IsPlayer()&&needs_auth[ ent:UserID()]then
 hook.Call(ULib.HOOK_UCLAUTH,_,ent)
needs_auth[ ent:UserID()]=nil
 end
end
hook.Add("OnEntityCreated","ULibPlayerAuthCheck",onEntCreated,HOOK_MONITOR_HIGH)

local function onInitPostEntity()
if LocalPlayer():IsValid()then
 hook.Call(ULib.HOOK_LOCALPLAYERREADY,_,LocalPlayer())
RunConsoleCommand("ulib_cl_ready")
end
end
hook.Add("InitPostEntity","ULibLocalPlayerReady",onInitPostEntity,HOOK_MONITOR_HIGH)


function authPlayerIfReady(ply,userid)
if ply&&ply:IsValid()then
 hook.Call(ULib.HOOK_UCLAUTH,_,ply)
else
 needs_auth[ userid]=true
 end
end
