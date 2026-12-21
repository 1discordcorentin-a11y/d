-- oink.industries
-- lua source: addons/igs/lua/igs/launcher.lua
IGS.C=IGS.C||{}

local function sh(path)return IGS.sh("igs/".. path)end
local function sv(path)return IGS.sv("igs/".. path)end
local function cl(path)return IGS.cl("igs/".. path)end

local function dir(path,fIncluder)return IGS.include_files("igs/".. path,fIncluder)end
local function mods(path)return IGS.load_modules("igs/".. path)end


sh("dependencies/plurals.lua")
sv("dependencies/stack.lua")
sv("dependencies/resources.lua")
sh("dependencies/bib.lua")


sh("dependencies/dash/nw.lua")


cl("dependencies/dash/misc.lua")

sh("settings/config_sh.lua")
sv("settings/config_sv.lua")


sh("objects/level.lua")
sh("objects/shop_group.lua")
sh("objects/shop_item.lua")

sh("network/nw_sh.lua")

sv("core_sv.lua")

sv("repeater.lua")
sv("apinator.lua")


sh("servers/serv_sh.lua")
sv("servers/serv_sv.lua")






sh("utils/ut_sh.lua")
sv("utils/ut_sv.lua")
cl("utils/ut_cl.lua")



dir("extensions",IGS.sh)

sh("settings/sh_additems.lua")
sh("settings/sh_addlevels.lua")

sv("network/net_sv.lua")
cl("network/net_cl.lua")


cl("interface/skin.lua")



dir("interface/vgui",IGS.cl)

cl("interface/core.lua")

dir("interface/activities",IGS.cl)
dir("interface/windows",IGS.cl)

mods("modules")

sv("processor_sv.lua")


hook.Add("IGS.ServersLoaded","IGS.Loaded",function()
hook.Run("IGS.Loaded")
end)

hook.Run("IGS.Initialized")
