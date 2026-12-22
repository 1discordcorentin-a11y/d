-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/sh_init.lua
nw.Register( 'MAE_EFFECT' )
  :Write( net.WriteString )
  :Read( net.ReadString )
  :SetHook( 'MAE::EffectChanged' )
  :SetPlayer()

nw.Register( 'MAE_TRAIL' )
  :Write( net.WriteString )
  :Read( net.ReadString )
  :SetHook( 'MAE::TrailChanged' )
  :SetPlayer()

nw.Register( 'MAE_AURA' )
  :Write( net.WriteString )
  :Read( net.ReadString )
  :SetHook( 'MAE::AuraChanged' )
  :SetPlayer()

nw.Register( 'MAE_ZONE' )
  :Write( net.WriteString )
  :Read( net.ReadString )
  :SetHook( 'MAE::ZoneChanged' )
  :SetPlayer()

nw.Register( 'MAE_HEAD' )
  :Write( net.WriteString )
  :Read( net.ReadString )
  :SetHook( 'MAE::HeadChanged' )
  :SetPlayer()
