-- oink.industries
-- lua source: lua/autorun/client/q3fonts.lua
surface.CreateFont( "Q3HUD", {
	font = "Quake3",
	size = ScrH() / 8,
	weight = 0,
	blursize = 1,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false
})

surface.CreateFont("q3pickupfont", {
	font = "Tahoma",
	size = ScrH()/20,
	weight = 0,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false
})
