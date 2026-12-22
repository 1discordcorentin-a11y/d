-- oink.industries
-- lua source: addons/gmodrpbot/lua/autorun/gmodrpbot.lua
mb = mb or {}
mb.cfg = mb.cfg or {}
mb.cache = mb.cache or {}
mb.fetched = mb.fetched or {}

AddCSLuaFile( 'gmodrpbot/player/sh_vars.lua' )
include( 'gmodrpbot/player/sh_vars.lua' )

AddCSLuaFile( 'gmodrpbot/cfg/sh_cfg.lua' )
include( 'gmodrpbot/cfg/sh_cfg.lua' )

AddCSLuaFile( 'gmodrpbot/utilities/cl_utils.lua' )
AddCSLuaFile( 'gmodrpbot/utilities/sh_utils.lua' )
include( 'gmodrpbot/utilities/sh_utils.lua' )

AddCSLuaFile( 'gmodrpbot/sh_theme.lua' )
include( 'gmodrpbot/sh_theme.lua' )

AddCSLuaFile( 'gmodrpbot/playermodels/sh_init.lua' )
include( 'gmodrpbot/playermodels/sh_init.lua' )

AddCSLuaFile( 'gmodrpbot/bonuses/vgui/cl_frame.lua' )
AddCSLuaFile( 'gmodrpbot/bonuses/cl_init.lua' )
AddCSLuaFile( 'gmodrpbot/bonuses/cl_hud.lua' )

if SERVER then
    require( 'ptmysql' )

    include( 'gmodrpbot/cfg/sv_cfg.lua' )
    include( 'gmodrpbot/sv_commands.lua' )

    include( 'gmodrpbot/db/sv_init.lua' )
    include( 'gmodrpbot/db/methods/sv_get.lua' )
    include( 'gmodrpbot/db/methods/sv_set.lua' )

    include( 'gmodrpbot/player/sv_spawn.lua' )
    include( 'gmodrpbot/player/sv_rank.lua' )
    include( 'gmodrpbot/player/sv_loadout.lua' )

    include( 'gmodrpbot/bonuses/sv_init.lua' )
    include( 'gmodrpbot/playermodels/sv_init.lua' )

    include( 'gmodrpbot/extensions/sv_igs.lua' )
    include( 'gmodrpbot/extensions/sv_badmin.lua' )
    include( 'gmodrpbot/extensions/sv_qmenu.lua' )

    include( 'gmodrpbot/sv_sync.lua' )
else
    include( 'gmodrpbot/utilities/cl_utils.lua' )

    include( 'gmodrpbot/bonuses/vgui/cl_frame.lua' )
    include( 'gmodrpbot/bonuses/cl_init.lua' )
    include( 'gmodrpbot/bonuses/cl_hud.lua' )
end
