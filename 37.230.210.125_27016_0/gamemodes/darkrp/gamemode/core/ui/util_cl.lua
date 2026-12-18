-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/util_cl.lua
rp.ui = rp.ui or {}

local color_bg 		= ui.col.Background
local color_outline = ui.col.Outline

local math_clamp	= math.Clamp
local Color 		= Color

function rp.ui.DrawBar(x, y, w, h, perc)
	local color = Color(255 - (perc * 255), perc * 255, 0, 255)

	draw.OutlinedBox(x, y, math_clamp((w * perc), 3, w), h, color, color_outline)
end

function rp.ui.DrawProgress(x, y, w, h, perc, noSpacer)
	local color = Color(255 - (perc * 255), perc * 255, 0, 255)

	if (noSpacer) then
		draw.OutlinedBox(x, y, w, h, color_bg, color_outline)
		draw.Box(x + 1, y + 1, math_clamp((w * perc), 3, w - 2), h - 2, color)
	else
		draw.OutlinedBox(x, y, w, h, color_bg, color_outline)
		draw.OutlinedBox(x + 5, y + 5, math_clamp((w * perc) - 10, 3, w), h - 10, color, color_outline)
	end
end
