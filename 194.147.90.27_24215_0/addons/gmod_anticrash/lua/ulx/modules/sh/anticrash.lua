-- oink.industries
-- lua source: addons/gmod_anticrash/lua/ulx/modules/sh/anticrash.lua










local forceanticrash=ulx.command("Utility","ulx forceanticrash",ulx.forceanticrash,"!forceanticrash")
forceanticrash:defaultAccess(ULib.ACCESS_ADMIN)
forceanticrash:help("Forces anticrash start")
























































local getlag=ulx.command("Utility","ulx getlag",ulx.getlag,"!getlag")
getlag:defaultAccess(ULib.ACCESS_ALL)
getlag:help("Writes a possible reason for the lags")
