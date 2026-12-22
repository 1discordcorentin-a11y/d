-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/core/sh_vars.lua
timer.Simple( 0, function()
  nw.Register( 'cards_weapons' )
    :Write( net.WriteTable )
    :Read( net.ReadTable )
    :SetLocalPlayer()

  nw.Register( 'cards_auras' )
    :Write( net.WriteTable )
    :Read( net.ReadTable )
    :SetPlayer()
end )
