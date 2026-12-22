-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/thirdparty/paint_cl.lua
if not paint then
    include('autorun/!paint_autorun_sh.lua')
end

vg.paint = paint
vg.GetPanelPaintState = surface.GetPanelPaintState

