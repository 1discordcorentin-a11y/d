-- oink.industries
-- lua source: addons/classicbox_ui/lua/autorun/sh_classicbox_ui.lua










do
 classicbox=classicbox||{}
classicbox.enums={color_base=Color(44,44,44),color_scoreboard=Color(66,66,66),color_nothovered=Color(88,88,88),color_hovered=Color(103,103,103)}

local rndx=include("classicbox_ui/libs/rndx.lua")
rndx.SetDefaultShape(rndx.SHAPE_CIRCLE)
rndx.SetLegacyGamma(true)
classicbox.rndx=rndx

 classicbox.cbdraw=include("classicbox_ui/libs/cbdraw.lua")
include("classicbox_ui/libs/fonts.lua")
end

local panels=file.Find("classicbox_ui/*","LUA")

for _,filename in ipairs(panels)do


 do
 include("classicbox_ui/".. filename)
end
end
