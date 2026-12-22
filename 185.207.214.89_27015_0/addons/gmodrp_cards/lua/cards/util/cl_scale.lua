-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/util/cl_scale.lua
function Cards.Scale( size )
  return math.Round( ( size / 1920 ) * ScrW() )
end
