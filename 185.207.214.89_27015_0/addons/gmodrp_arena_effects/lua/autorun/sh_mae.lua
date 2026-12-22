-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/autorun/sh_mae.lua
MAE = MAE or {}
MAE.List = MAE.List or {}

MAE.Types = {
  ['effect'] = {
    Category = 'Effects',
    MCraftsType = MCRAFTS_TYPES_EFFECT,
    NetVarHook = 'MAE::EffectChanged'
  },
  ['trail'] = {
    Category = 'Trails',
    MCraftsType = MCRAFTS_TYPES_TRAIL,
    NetVarHook = 'MAE::TrailChanged'
  },
  ['aura'] = {
    Category = 'Auras',
    MCraftsType = MCRAFTS_TYPES_AURA,
    NetVarHook = 'MAE::AuraChanged'
  },
  ['zone'] = {
    Category = 'Zones',
    MCraftsType = MCRAFTS_TYPES_ZONE,
    NetVarHook = 'MAE::ZoneChanged'
  },
  ['head'] = {
    Category = 'Heads',
    MCraftsType = MCRAFTS_TYPES_HEAD,
    NetVarHook = 'MAE::HeadChanged'
  }
}

AddCSLuaFile( 'mae/list/sh_effects.lua' )
include( 'mae/list/sh_effects.lua' )

AddCSLuaFile( 'mae/list/sh_trails.lua' )
include( 'mae/list/sh_trails.lua' )

AddCSLuaFile( 'mae/list/sh_auras.lua' )
include( 'mae/list/sh_auras.lua' )

AddCSLuaFile( 'mae/list/sh_zones.lua' )
include( 'mae/list/sh_zones.lua' )

AddCSLuaFile( 'mae/list/sh_heads.lua' )
include( 'mae/list/sh_heads.lua' )

AddCSLuaFile( 'mae/sh_init.lua' )
include( 'mae/sh_init.lua' )

AddCSLuaFile( 'mae/cl_init.lua' )
AddCSLuaFile( 'mae/cl_menu.lua' )

if SERVER then
  include( 'mae/sv_init.lua' )
else
  include( 'mae/cl_init.lua' )
  include( 'mae/cl_menu.lua' )
end
