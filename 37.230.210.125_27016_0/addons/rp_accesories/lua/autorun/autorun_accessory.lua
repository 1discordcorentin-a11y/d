-- oink.industries
-- lua source: addons/rp_accesories/lua/autorun/autorun_accessory.lua
SH_ACC = {}

-- Don't modify this.
-- The script won't explode if you do but it's better for everyone if you don't mislead players.
_SH_ACC_VERSION = "1.0.5"

if (SERVER) then
	AddCSLuaFile("autorun/autorun_accessory.lua")
	AddCSLuaFile("accessory/cl_accessory.lua")
	AddCSLuaFile("accessory/cl_interface.lua")
	AddCSLuaFile("accessory/cl_notify.lua")
	AddCSLuaFile("accessory/cl_editor.lua")
	AddCSLuaFile("accessory/cl_obj_player_extend.lua")
	AddCSLuaFile("accessory/sh_obj_player_extend.lua")
	AddCSLuaFile("accessory_addons.lua")
	AddCSLuaFile("accessory_list.lua")
	AddCSLuaFile("accessory_offsets.lua")
	AddCSLuaFile("accessory_config.lua")

	include("accessory/sv_accessory.lua")
	include("accessory/sv_database.lua")
	include("accessory/sv_obj_player_extend.lua")
else
	include("accessory/cl_accessory.lua")
	include("accessory/cl_interface.lua")
	include("accessory/cl_notify.lua")
	include("accessory/cl_editor.lua")
	include("accessory/cl_obj_player_extend.lua")

	include("accessory_offsets.lua")
end
--plib.IncludeCL 'accessory/cl_accessory.lua'
include("accessory_addons.lua")
include("accessory_list.lua")
include("accessory_config.lua")
include("accessory/sh_obj_player_extend.lua")
