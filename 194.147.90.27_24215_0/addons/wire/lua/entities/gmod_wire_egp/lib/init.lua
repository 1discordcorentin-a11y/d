-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/init.lua
E2Lib=E2Lib||{EGP={}}

local EGP=E2Lib.EGP
if!EGP then
 EGP={}
E2Lib.EGP=EGP
end

_G.EGP=EGP

EGP.ConVars={
MaxObjects=CreateConVar("wire_egp_max_objects",300,{FCVAR_NOTIFY,FCVAR_SERVER_CAN_EXECUTE,FCVAR_ARCHIVE},"Maximum objects on EGP screen"),
MaxPerSec=CreateConVar("wire_egp_max_bytes_per_sec",10000,{FCVAR_NOTIFY,FCVAR_SERVER_CAN_EXECUTE,FCVAR_ARCHIVE},"Maximum amount of data to transfer for EGP updates"),
MaxVertices=CreateConVar("wire_egp_max_poly_vertices",1024,{FCVAR_NOTIFY,FCVAR_SERVER_CAN_EXECUTE,FCVAR_ARCHIVE},"Maximum amount of vertices on a polygon"),
AllowEmitter=CreateConVar("wire_egp_allow_emitter",1,{FCVAR_NOTIFY,FCVAR_SERVER_CAN_EXECUTE,FCVAR_ARCHIVE},"Should EGP emitters be allowed?"),
AllowHUD=CreateConVar("wire_egp_allow_hud",1,{FCVAR_NOTIFY,FCVAR_SERVER_CAN_EXECUTE,FCVAR_ARCHIVE},"Should EGP HUDs be allowed?"),
AllowScreen=CreateConVar("wire_egp_allow_screen",1,{FCVAR_NOTIFY,FCVAR_SERVER_CAN_EXECUTE,FCVAR_ARCHIVE},"Should EGP screens be allowed?"),
}


local postinit={}


function EGP.HookPostInit(callback)
if postinit then
 table.insert(postinit,callback)
else
 callback()
end
end

local FOLDER="entities/gmod_wire_egp/lib/egplib/"
local entries=file.Find(FOLDER .. "*.lua","LUA")

for _,entry in ipairs(entries)do
 local p=FOLDER .. entry



 include(p)
end


for _,v in ipairs(postinit)do
 v()
end
postinit=nil
