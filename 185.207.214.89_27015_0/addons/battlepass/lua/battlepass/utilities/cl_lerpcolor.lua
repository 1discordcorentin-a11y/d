-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/cl_lerpcolor.lua
function BATTLEPASS.LerpColor(t, from, to)
	return Color(
		(1 - t) * from.r + t * to.r,
		(1 - t) * from.g + t * to.g,
		(1 - t) * from.b + t * to.b,
		(1 - t) * from.a + t * to.a
	)
end
