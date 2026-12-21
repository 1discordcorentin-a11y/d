-- oink.industries
-- lua source: addons/igs/lua/igs/dependencies/plurals.lua
local plural_type=function(i)
return i%10==1&&i%100~=11&&1
||(i%10>=2&&i%10<=4&&(i%100<10||i%100>=20)&&2
||3
)
end

function util.formatPlural(plurals,num)
local type=plural_type(num)
local suffix=plurals[type]
return num .. " ".. suffix,suffix
end

function PLUR(plurals)
return function(num)
return util.formatPlural(plurals,num)
end
end
