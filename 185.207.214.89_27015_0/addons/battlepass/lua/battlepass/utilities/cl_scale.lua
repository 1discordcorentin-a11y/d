-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/cl_scale.lua
local scrW = ScrW()

function BATTLEPASS.ScreenScale(a)
	return (a / 1920) * scrW
end

hook.Add("OnScreenSizeChanged", "BATTLEPASS_Scaling", function()
	scrW = ScrW()
end)
