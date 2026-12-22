-- oink.industries
-- lua source: addons/gmodrp_superpowers/lua/autorun/superpowers.lua
SuperPowers = SuperPowers or {
  All = {
    wallhack = {
      Name = 'Зрение тепловизора'
    },
    bunnyhop = {
      Name = 'Лапы кенгуру'
    },
    karma = {
      Name = 'Мгновенная карма'
    },
    touch = {
      Name = 'Смертельное касание'
    },
    antitouch = {
      Name = 'Анти смертельное касание',
      Passive = true
    },
    peanut = {
      Name = 'Крепкий орешек'
    },
    lockpick = {
      Name = 'Ловкие руки'
    },
    ammo = {
      Name = 'Бесконечная обойма'
    },
    aim = {
      Name = 'Меткий стрелок'
    }
  }
}

AddCSLuaFile( 'superpowers/sh_beans.lua' )
AddCSLuaFile( 'superpowers/cl_controller.lua' )
AddCSLuaFile( 'superpowers/all/cl_aim.lua' )
AddCSLuaFile( 'superpowers/all/cl_wallhack.lua' )
AddCSLuaFile( 'superpowers/all/cl_bunnyhop.lua' )

if SERVER then
  include( 'superpowers/sh_beans.lua' )
  include( 'superpowers/sv_controller.lua' )
  include( 'superpowers/all/sv_karma.lua' )
  include( 'superpowers/all/sv_touch.lua' )
  include( 'superpowers/all/sv_peanut.lua' )
  include( 'superpowers/all/sv_lockpick.lua' )
  include( 'superpowers/all/sv_ammo.lua' )
  include( 'superpowers/all/sv_aim.lua' )
else
  include( 'superpowers/sh_beans.lua' )
  include( 'superpowers/cl_controller.lua' )
  include( 'superpowers/all/cl_aim.lua' )
  include( 'superpowers/all/cl_wallhack.lua' )
  include( 'superpowers/all/cl_bunnyhop.lua' )
end
