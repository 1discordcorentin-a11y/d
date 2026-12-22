-- oink.industries
-- lua source: addons/script_plib/lua/autorun/p_modules_add.lua
if SERVER then
	AddCSLuaFile 'includes/modules/pmysql_interface.lua'
	AddCSLuaFile 'includes/modules/pon.lua'
	AddCSLuaFile 'includes/modules/xfn.lua'
	AddCSLuaFile 'includes/modules/async.lua'
	AddCSLuaFile 'includes/modules/rpc.lua'
	AddCSLuaFile 'includes/modules/pnet.lua'
	AddCSLuaFile 'includes/modules/dprint.lua'
end
