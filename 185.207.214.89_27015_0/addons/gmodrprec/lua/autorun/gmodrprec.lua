-- oink.industries
-- lua source: addons/gmodrprec/lua/autorun/gmodrprec.lua
mr = mr or {}
mr.cfg = mr.cfg or {}

AddCSLuaFile( 'gmodrprec/sh_cfg.lua' )
include( 'gmodrprec/sh_cfg.lua' )

AddCSLuaFile( 'gmodrprec/cl_utils.lua' )
AddCSLuaFile( 'gmodrprec/vgui/cl_popup.lua' )
AddCSLuaFile( 'gmodrprec/vgui/cl_frame.lua' )
AddCSLuaFile( 'gmodrprec/cl_init.lua' )

if SERVER then
    include( 'gmodrprec/sv_init.lua' )
else
    include( 'gmodrprec/cl_utils.lua' )
    include( 'gmodrprec/vgui/cl_popup.lua' )
    include( 'gmodrprec/vgui/cl_frame.lua' )
    include( 'gmodrprec/cl_init.lua' )
end
