-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/defcon/cl_fonts.lua
function RDV.DEFCON.RebuildFonts()
    PP.UI.Font("body")
    PP.UI.Font("worldTitle")
end
hook.Remove("OnScreenSizeChanged","RDV.DEFCON.RebuildFonts")

