-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/gambling/test_cl.lua
net.Receive( "color_chatprit", function( )
	chat.AddText( unpack( net.ReadTable( ) ) )
end )


