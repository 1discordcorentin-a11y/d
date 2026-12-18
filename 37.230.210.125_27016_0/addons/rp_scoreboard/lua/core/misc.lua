-- oink.industries
-- lua source: addons/rp_scoreboard/lua/core/misc.lua
local surface = surface

function draw.Box(x, y, w, h, col)
	surface.SetDrawColor(col)
	surface.DrawRect(x, y, w, h)
end

function draw.OutlinedBox(x, y, w, h, col, bordercol)
	surface.SetDrawColor(col)
	surface.DrawRect(x + 1, y + 1, w - 2, h - 2)
	
	surface.SetDrawColor(bordercol)
	surface.DrawOutlinedRect(x, y, w, h)
end

surface.CreateFont('ScoreBoardUI1', {
    size = 13,
    weight = 600,
    shadow = true,
    font = 'Tahoma'
})

surface.CreateFont('ScoreBoardUI2', {
    size = 25,
    weight = 600,
    font = 'Roboto'
})

surface.CreateFont('ScoreBoardUI3', {
    size = 70,
    weight = 900,
    font = 'Roboto'
})

surface.CreateFont('ScoreBoardUI3Row', {
	size = 22,
	weight = 350,
	font = 'Roboto'
})
