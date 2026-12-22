-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/_core/cl_fonts.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
hook.Remove("OnScreenSizeChanged","ARadio_RegenFonts")

