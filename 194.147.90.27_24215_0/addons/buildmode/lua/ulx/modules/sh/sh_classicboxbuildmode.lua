-- oink.industries
-- lua source: addons/buildmode/lua/ulx/modules/sh/sh_classicboxbuildmode.lua












local build=ulx.command("Fun","ulx build",ulx.build,"!build")
build:addParam{type=ULib.cmds.BoolArg,invisible=true}
build:defaultAccess(ULib.ACCESS_ALL)
build:help("Changes the mode")
build:setOpposite("ulx pvp",{_,true},"!pvp")











local togglemode=ulx.command("Fun","ulx togglemode",ulx.togglemode,"!togglemode")
togglemode:addParam{type=ULib.cmds.PlayersArg}
togglemode:addParam{type=ULib.cmds.BoolArg,hint="Build?"}
togglemode:defaultAccess(ULib.ACCESS_ADMIN)
togglemode:help("Toggle build/pvp mode")

















local disallowchange=ulx.command("Fun","ulx disallowchange",ulx.disallowchange,"!disallowchange")
disallowchange:addParam{type=ULib.cmds.PlayersArg}
disallowchange:addParam{type=ULib.cmds.BoolArg,hint="Allow?"}
disallowchange:defaultAccess(ULib.ACCESS_ADMIN)
disallowchange:help("Toggle build/pvp mode")
