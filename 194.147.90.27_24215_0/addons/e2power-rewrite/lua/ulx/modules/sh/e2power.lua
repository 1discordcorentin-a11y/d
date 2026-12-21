-- oink.industries
-- lua source: addons/e2power-rewrite/lua/ulx/modules/sh/e2power.lua
function ulx.sete2power(calling_ply,steamid,status)
steamid=string.upper(steamid)

if!ULib.isValidSteamID(steamid)then
 ULib.tsayError(calling_ply,"Invalid steamid.")
return
 end

 E2Lib.SetE2Power(util.SteamIDTo64(steamid),status)
ulx.fancyLogAdmin(calling_ply,status&&"#A granted e2power to #s"||"#A removed e2power from #s",steamid)
end

local sete2power=ulx.command("Utility","ulx sete2power",ulx.sete2power,"!sete2power")
sete2power:addParam{type=ULib.cmds.StringArg,hint="steamid"}
sete2power:addParam{type=ULib.cmds.BoolArg,hint="Grant?"}
sete2power:defaultAccess(ULib.ACCESS_SUPERADMIN)
sete2power:help("Gives E2Power to the player.")
