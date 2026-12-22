-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/player/sh_vars.lua
nw.Register( 'mb_auth' )
    :Write( net.WriteTable )
    :Read( net.ReadTable )
    :SetLocalPlayer()

nw.Register( 'mb_bonuses' )
    :Write( net.WriteTable )
    :Read( net.ReadTable )
    :SetLocalPlayer()

nw.Register( 'mb_products' )
    :Write( net.WriteTable )
    :Read( net.ReadTable )
    :SetPlayer()

nw.Register( 'mb_warns')
    :Write( net.WriteTable )
    :Read( net.ReadTable )
    :SetLocalPlayer()

nw.Register( 'mb_extensions')
    :Write( net.WriteTable )
    :Read( net.ReadTable )
    :SetPlayer()
