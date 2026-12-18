-- oink.industries
-- lua source: addons/rp_scoreboard/lua/autorun/init_sh.lua
local include_cl = (SERVER) and AddCSLuaFile or include

Board = Board or {}

include_cl('core/main_cl.lua')
include_cl('core/misc.lua')
include_cl('core/vgui_playerrow.lua')
include_cl('core/vgui_frame.lua') 
