-- oink.industries
-- lua source: addons/ulx/lua/ulx/modules/sh/user.lua
local CATEGORY_NAME="User Management"

ulx.group_names={}
ulx.group_names_no_user={}

local checkForValidId























































local adduser=ulx.command(CATEGORY_NAME,"ulx adduser",ulx.adduser,nil,false,false,true)
adduser:addParam{type=ULib.cmds.PlayerArg}
adduser:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names_no_user,hint="group",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes}
adduser:defaultAccess(ULib.ACCESS_SUPERADMIN)
adduser:help("Add a user to specified group.")
























local adduserid=ulx.command(CATEGORY_NAME,"ulx adduserid",ulx.adduserid,nil,false,false,true)
adduserid:addParam{type=ULib.cmds.StringArg,hint="SteamID, IP, or UniqueID"}
adduserid:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names_no_user,hint="group",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes}
adduserid:defaultAccess(ULib.ACCESS_SUPERADMIN)
adduserid:help("Add a user by ID to specified group.")








local removeuser=ulx.command(CATEGORY_NAME,"ulx removeuser",ulx.removeuser,nil,false,false,true)
removeuser:addParam{type=ULib.cmds.PlayerArg}
removeuser:defaultAccess(ULib.ACCESS_SUPERADMIN)
removeuser:help("Permanently removes a user's access.")
























local removeuserid=ulx.command(CATEGORY_NAME,"ulx removeuserid",ulx.removeuserid,nil,false,false,true)
removeuserid:addParam{type=ULib.cmds.StringArg,hint="SteamID, IP, or UniqueID"}
removeuserid:defaultAccess(ULib.ACCESS_SUPERADMIN)
removeuserid:help("Permanently removes a user's access by ID.")



























local userallow=ulx.command(CATEGORY_NAME,"ulx userallow",ulx.userallow,nil,false,false,true)
userallow:addParam{type=ULib.cmds.PlayerArg}
userallow:addParam{type=ULib.cmds.StringArg,hint="command"}
userallow:addParam{type=ULib.cmds.StringArg,hint="access tag",ULib.cmds.optional}
userallow:defaultAccess(ULib.ACCESS_SUPERADMIN)
userallow:help("Add to a user's access.")


































local userallowid=ulx.command(CATEGORY_NAME,"ulx userallowid",ulx.userallowid,nil,false,false,true)
userallowid:addParam{type=ULib.cmds.StringArg,hint="SteamID, IP, or UniqueID"}
userallowid:addParam{type=ULib.cmds.StringArg,hint="command"}
userallowid:addParam{type=ULib.cmds.StringArg,hint="access tag",ULib.cmds.optional}
userallowid:defaultAccess(ULib.ACCESS_SUPERADMIN)
userallowid:help("Add to a user's access.")























local userdeny=ulx.command(CATEGORY_NAME,"ulx userdeny",ulx.userdeny,nil,false,false,true)
userdeny:addParam{type=ULib.cmds.PlayerArg}
userdeny:addParam{type=ULib.cmds.StringArg,hint="command"}
userdeny:addParam{type=ULib.cmds.BoolArg,hint="remove explicit allow or deny instead of outright denying",ULib.cmds.optional}
userdeny:defaultAccess(ULib.ACCESS_SUPERADMIN)
userdeny:help("Remove from a user's access.")


































local userdenyid=ulx.command(CATEGORY_NAME,"ulx userdenyid",ulx.userdenyid,nil,false,false,true)
userdenyid:addParam{type=ULib.cmds.StringArg,hint="SteamID, IP, or UniqueID"}
userdenyid:addParam{type=ULib.cmds.StringArg,hint="command"}
userdenyid:addParam{type=ULib.cmds.BoolArg,hint="remove explicit allow or deny instead of outright denying",ULib.cmds.optional}
userdenyid:defaultAccess(ULib.ACCESS_SUPERADMIN)
userdenyid:help("Remove from a user's access.")

















local addgroup=ulx.command(CATEGORY_NAME,"ulx addgroup",ulx.addgroup,nil,false,false,true)
addgroup:addParam{type=ULib.cmds.StringArg,hint="group"}
addgroup:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names,hint="inherits from",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes,default="user",ULib.cmds.optional}
addgroup:defaultAccess(ULib.ACCESS_SUPERADMIN)
addgroup:help("Create a new group with optional inheritance.")












local renamegroup=ulx.command(CATEGORY_NAME,"ulx renamegroup",ulx.renamegroup,nil,false,false,true)
renamegroup:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names_no_user,hint="current group",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes}
renamegroup:addParam{type=ULib.cmds.StringArg,hint="new group"}
renamegroup:defaultAccess(ULib.ACCESS_SUPERADMIN)
renamegroup:help("Renames a group.")












local setgroupcantarget=ulx.command(CATEGORY_NAME,"ulx setgroupcantarget",ulx.setGroupCanTarget,nil,false,false,true)
setgroupcantarget:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names,hint="group",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes}
setgroupcantarget:addParam{type=ULib.cmds.StringArg,hint="target string",ULib.cmds.optional}
setgroupcantarget:defaultAccess(ULib.ACCESS_SUPERADMIN)
setgroupcantarget:help("Sets what a group is allowed to target")







local removegroup=ulx.command(CATEGORY_NAME,"ulx removegroup",ulx.removegroup,nil,false,false,true)
removegroup:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names_no_user,hint="group",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes}
removegroup:defaultAccess(ULib.ACCESS_SUPERADMIN)
removegroup:help("Removes a group. USE WITH CAUTION.")
























local groupallow=ulx.command(CATEGORY_NAME,"ulx groupallow",ulx.groupallow,nil,false,false,true)
groupallow:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names,hint="group",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes}
groupallow:addParam{type=ULib.cmds.StringArg,hint="command"}
groupallow:addParam{type=ULib.cmds.StringArg,hint="access tag",ULib.cmds.optional}
groupallow:defaultAccess(ULib.ACCESS_SUPERADMIN)
groupallow:help("Add to a group's access.")


















local groupdeny=ulx.command(CATEGORY_NAME,"ulx groupdeny",ulx.groupdeny,nil,false,false,true)
groupdeny:addParam{type=ULib.cmds.StringArg,completes=ulx.group_names,hint="group",error="invalid group \"%s\" specified",ULib.cmds.restrictToCompletes}
groupdeny:addParam{type=ULib.cmds.StringArg,hint="command"}
groupdeny:defaultAccess(ULib.ACCESS_SUPERADMIN)
groupdeny:help("Remove from a group's access.")
