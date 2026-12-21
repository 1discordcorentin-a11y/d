-- oink.industries
-- lua source: addons/ulx/lua/ulx/modules/sh/util.lua
local CATEGORY_NAME="Utility"















local map=ulx.command(CATEGORY_NAME,"ulx map",ulx.map,"!map")
map:addParam{type=ULib.cmds.StringArg,completes=ulx.maps,hint="map",error="invalid map \"%s\" specified",ULib.cmds.restrictToCompletes}
map:addParam{type=ULib.cmds.StringArg,completes=ulx.gamemodes,hint="gamemode",error="invalid gamemode \"%s\" specified",ULib.cmds.restrictToCompletes,ULib.cmds.optional}
map:defaultAccess(ULib.ACCESS_ADMIN)
map:help("Changes map and gamemode.")





















local kick=ulx.command(CATEGORY_NAME,"ulx kick",ulx.kick,"!kick")
kick:addParam{type=ULib.cmds.PlayerArg}
kick:addParam{type=ULib.cmds.StringArg,hint="reason",ULib.cmds.optional,ULib.cmds.takeRestOfLine,completes=ulx.common_kick_reasons}
kick:defaultAccess(ULib.ACCESS_ADMIN)
kick:help("Kicks target.")


















local ban=ulx.command(CATEGORY_NAME,"ulx ban",ulx.ban,"!ban",false,false,true)
ban:addParam{type=ULib.cmds.PlayerArg}
ban:addParam{type=ULib.cmds.NumArg,hint="minutes, 0 for perma",ULib.cmds.optional,ULib.cmds.allowTimeString,min=0}
ban:addParam{type=ULib.cmds.StringArg,hint="reason",ULib.cmds.optional,ULib.cmds.takeRestOfLine,completes=ulx.common_kick_reasons}
ban:defaultAccess(ULib.ACCESS_ADMIN)
ban:help("Bans target.")







































local banid=ulx.command(CATEGORY_NAME,"ulx banid",ulx.banid,"!banid",false,false,true)
banid:addParam{type=ULib.cmds.StringArg,hint="steamid"}
banid:addParam{type=ULib.cmds.NumArg,hint="minutes, 0 for perma",ULib.cmds.optional,ULib.cmds.allowTimeString,min=0}
banid:addParam{type=ULib.cmds.StringArg,hint="reason",ULib.cmds.optional,ULib.cmds.takeRestOfLine,completes=ulx.common_kick_reasons}
banid:defaultAccess(ULib.ACCESS_SUPERADMIN)
banid:help("Bans steamid.")




















local unban=ulx.command(CATEGORY_NAME,"ulx unban",ulx.unban,"!unban",false,false,true)
unban:addParam{type=ULib.cmds.StringArg,hint="steamid"}
unban:defaultAccess(ULib.ACCESS_ADMIN)
unban:help("Unbans steamid.")





























local noclip=ulx.command(CATEGORY_NAME,"ulx noclip",ulx.noclip,"!noclip")
noclip:addParam{type=ULib.cmds.PlayersArg,ULib.cmds.optional}
noclip:defaultAccess(ULib.ACCESS_ADMIN)
noclip:help("Toggles noclip on target(s).")










































































local spectate=ulx.command(CATEGORY_NAME,"ulx spectate",ulx.spectate,"!spectate",true)
spectate:addParam{type=ULib.cmds.PlayerArg,target="!^"}
spectate:defaultAccess(ULib.ACCESS_ADMIN)
spectate:help("Spectate target.")



































































































local debuginfo=ulx.command(CATEGORY_NAME,"ulx debuginfo",ulx.debuginfo)
debuginfo:help("Dump some debug information.")














































local resettodefaults=ulx.command(CATEGORY_NAME,"ulx resettodefaults",ulx.resettodefaults)
resettodefaults:addParam{type=ULib.cmds.StringArg,ULib.cmds.optional}
resettodefaults:help("Resets ALL ULX and ULib configuration!")











































local cl_cvar_pickup="cl_pickupplayers"
do CreateClientConVar(cl_cvar_pickup,"1",true,true)end
