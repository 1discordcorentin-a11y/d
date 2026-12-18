-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/main_cl.lua
local surface = surface
local render = render
rp.ui = rp.ui or {}

surface.CreateFont('rp.ui.40', {
	font = 'roboto',
	size = 40,
	weight = 500
})

surface.CreateFont('rp.ui.39', {
	font = 'roboto',
	size = 39,
	weight = 500
})

surface.CreateFont('rp.ui.38', {
	font = 'roboto',
	size = 38,
	weight = 500
})

surface.CreateFont('rp.ui.37', {
	font = 'roboto',
	size = 37,
	weight = 500
})

surface.CreateFont('rp.ui.36', {
	font = 'roboto',
	size = 36,
	weight = 500
})

surface.CreateFont('rp.ui.35', {
	font = 'roboto',
	size = 35,
	weight = 500
})

surface.CreateFont('rp.ui.34', {
	font = 'roboto',
	size = 34,
	weight = 500
})

surface.CreateFont('rp.ui.33', {
	font = 'roboto',
	size = 33,
	weight = 500
})

surface.CreateFont('rp.ui.32', {
	font = 'roboto',
	size = 32,
	weight = 500
})

surface.CreateFont('rp.ui.31', {
	font = 'roboto',
	size = 31,
	weight = 500
})

surface.CreateFont('rp.ui.30', {
	font = 'roboto',
	size = 30,
	weight = 500
})

surface.CreateFont('rp.ui.29', {
	font = 'roboto',
	size = 29,
	weight = 500
})

surface.CreateFont('rp.ui.28', {
	font = 'roboto',
	size = 28,
	weight = 500
})

surface.CreateFont('rp.ui.27', {
	font = 'roboto',
	size = 27,
	weight = 400
})

surface.CreateFont('rp.ui.26', {
	font = 'roboto',
	size = 26,
	weight = 400
})

surface.CreateFont('rp.ui.25', {
	font = 'roboto',
	size = 25,
	weight = 400
})

surface.CreateFont('rp.ui.24', {
	font = 'roboto',
	size = 24,
	weight = 400
})

surface.CreateFont('rp.ui.23', {
	font = 'roboto',
	size = 23,
	weight = 400
})

surface.CreateFont('rp.ui.22', {
	font = 'roboto',
	size = 22,
	weight = 400
})

surface.CreateFont('rp.ui.20', {
	font = 'roboto',
	size = 20,
	weight = 400
})

surface.CreateFont('rp.ui.19', {
	font = 'roboto',
	size = 19,
	weight = 400
})

surface.CreateFont('rp.ui.18', {
	font = 'roboto',
	size = 18,
	weight = 400
})

surface.CreateFont('rp.ui.15', {
	font = 'roboto',
	size = 15,
	weight = 550
})

local vguiFucs = { -- TODO: FIX
	['DListView'] = function(self, p)
		for k, v in ipairs(self.Columns) do
			v:SetTextColor(rp.col.Close)
		end
	end,
	['DCollapsibleCategory'] = function(self, p)
		self.Header:SetFont('rp.ui.20')
		self.Header:SetTextColor(rp.col.ButtonText)
	end,
	['DTextEntry'] = function(self, p)
		self:SetFont('rp.ui.20')
	end,
	['DLabel'] = function(self, p)
		self:SetFont('rp.ui.22')
		self:SetColor(rp.col.ButtonText)
	end,
	['DButton'] = function(self, p)
		self:SetFont('rp.ui.20')
	end
}

function rp.ui.Label(txt, font, x, y, parent)
	return ui.Create('DLabel', function(self, p)
		self:SetText(txt)
		self:SetFont(font)
		self:SetTextColor(rp.col.White)
		self:SetPos(x, y)
		self:SizeToContents()
		self:SetWrap(true)
		self:SetAutoStretchVertical(true)
	end, parent)
end

function ui.DermaMenu(p)
	local m = DermaMenu(p)
	m:SetSkin('Roleplay')

	return m
end

--
-- Draw Shit
--
local color_bg = Color(0, 0, 0)
local color_outline = Color(245, 245, 245)
local math_clamp = math.Clamp
local Color = Color

function rp.ui.DrawBar(x, y, w, h, perc)
	local color = Color(255 - (perc * 255), perc * 255, 0, 255)
	draw.OutlinedBox(x, y, math_clamp((w * perc), 3, w), h, color, color_outline)
end

function rp.ui.DrawProgress(x, y, w, h, perc)
	local color = Color(255 - (perc * 255), perc * 255, 0, 255)
	draw.OutlinedBox(x, y, w, h, color_bg, color_outline)
	draw.OutlinedBox(x + 5, y + 5, math_clamp((w * perc) - 10, 3, w), h - 10, color, color_outline)
end
