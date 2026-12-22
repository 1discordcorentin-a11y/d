-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/_core/sh_colors.lua
if CLIENT then
    if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
    local c = PP.UI.Themes.radio
    local translucent = Color(c.text.r, c.text.g, c.text.b, 180)
    aradio.Colors = {Text=c.text, Text180=translucent, Text120=c.secondary, Text60=c.muted,
        Bg=c.background, Bg2=c.surface, Blue=c.cyan, Red=c.danger, TextBlue=c.cyan, Grey=c.line}
    hook.Add("PP.UI.ThemeChanged", "pp/radio/palette", function(group, key)
        if group == "radio" and key == "text" then
            translucent.r, translucent.g, translucent.b = c.text.r, c.text.g, c.text.b
        end
    end)
    return
end
aradio.Colors = {
    Text = Color(230, 240, 241),
    Text180 = Color(230, 240, 241, 180),
    Text120 = Color(230, 240, 241, 120),
    Text60 = Color(230, 240, 241, 60),
    Bg = Color(46, 50, 64),
    Bg2 = Color(67, 70, 82),
    Blue = Color(0, 162, 255),
    Red = Color(255, 0, 0),
    TextBlue = Color(20, 182, 255),
    Grey = Color(125, 125, 125),
}

