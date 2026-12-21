-- oink.industries
-- lua source: addons/m9k_monorepo/lua/autorun/m9k_misc.lua








function M9K_Spread(distance,diameter)
diameter=diameter||14

 local inches=(diameter/ 2)/ 0.75
 local yards=(range/ 0.75)/ 36
 local MOA=(inches*100)/ yards

 return math.rad(MOA/ 60)
end
