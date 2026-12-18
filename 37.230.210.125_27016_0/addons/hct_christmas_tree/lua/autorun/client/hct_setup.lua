-- oink.industries
-- lua source: addons/hct_christmas_tree/lua/autorun/client/hct_setup.lua
if HXmasconfig.LightsMultipliedOnScale then 
	 HXmasconfig.LightsSize =  HXmasconfig.LightsSize * HXmasconfig.TreeScale
end

net.Receive( "hct_chatprit", function( )
	chat.AddText( unpack( net.ReadTable( ) ) )
end )
