-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/money_printer/cl_init.lua
include('shared.lua')

local color_red 	= Color(255,50,50)
local color_yellow 	= Color(255,255,50)
local color_green 	= Color(50,255,50)
local color_grey 	= Color(50,50,50)
local color_black 	= Color(0,0,0)
local color_white 	= Color(245,245,245)
local color_sup     = Color(27, 82, 102, 60)

local surface_SetDrawColor 		= surface.SetDrawColor
local surface_DrawRect 			= surface.DrawRect
local surface_SetMaterial 		= surface.SetMaterial
local surface_DrawTexturedRect 	= surface.DrawTexturedRect
local surface_SetFont 			= surface.SetFont
local surface_GetTextSize 		= surface.GetTextSize
local surface_SetTextPos 		= surface.SetTextPos
local surface_SetTextColor 		= surface.SetTextColor
local surface_DrawText 			= surface.DrawText
local draw_Outline 				= draw.Outline
local draw_Box 					= draw.Box
local cam_Start3D2D 			= cam.Start3D2D
local cam_End3D2D 				= cam.End3D2D
local math_Clamp 				= math.Clamp
local math_Round 				= math.Round
local math_ceil 				= math.ceil
local bit_band 					= bit.band
local tostring 					= tostring
local CurTime 					= CurTime
local IsValid 					= IsValid

local SHADOW_DEPTH = STUDIO_SHADOWDEPTHTEXTURE

local ENTITY = FindMetaTable('Entity')
local Entity_DrawModel = ENTITY.DrawModel
local Entity_GetPos = ENTITY.GetPos
local Entity_GetAngles = ENTITY.GetAngles

local font 			= '3d2d'
local printdelay 	= rp.cfg.PrintDelay

local x, y, w, h = -475, 634, 2081, 458
local bx1, by1, bh1, bw1 = x + 10, 			y + 200, w/3 - 10, h - 210
local bx2, by2, bh2, bw2 = bx1 + bh1 + 10, 	y + 200, w/3 - 10, h - 210
local bx3, by3, bh3, bw3 = bx2 + bh2 + 10, 	y + 200, w/3 - 10, h - 210
local tx, ty = w * .5 + x, y + 30


local function predict(timeValue, value)
	return math_Clamp(math_Round((CurTime() - timeValue)/value, 2), 0, 1)
end

local function barcolor(perc)
	return ((perc <= .39) and color_red or ((perc <= .75) and color_yellow or color_green))
end

local logo = Material "icons/money.png"

local sizes, sizes_count = {}, 0
local function Measure(text)
	local m = sizes[text]
	if m then return m[1], m[2] end

	surface_SetFont(font)
	local tw, th = surface_GetTextSize(text)
	if sizes_count >= 512 then
		sizes, sizes_count = {}, 0
	end
	sizes_count = sizes_count + 1
	sizes[text] = { tw, th }
	return tw, th
end

local function TextCentered(text, tx, ty, color)
	text = tostring(text)
	local tw, th = Measure(text)
	surface_SetFont(font)
	surface_SetTextPos(math_ceil(tx - tw / 2), math_ceil(ty - th / 2))
	surface_SetTextColor(color.r, color.g, color.b, color.a)
	surface_DrawText(text)
end

local function TextTop(text, tx, ty, color)
	text = tostring(text)
	local tw = Measure(text)
	surface_SetFont(font)
	surface_SetTextPos(math_ceil(tx - tw / 2), math_ceil(ty))
	surface_SetTextColor(color.r, color.g, color.b, color.a)
	surface_DrawText(text)
end

local percents = {}
local function PercentText(perc)
	if perc ~= perc or perc < 0 or perc > 1 then return perc * 100 .. '%' end
	local text = percents[perc]
	if not text then
		text = perc * 100 .. '%'
		percents[perc] = text
	end
	return text
end

local function drawbar(x, y, w, h, perc, mat, text)
	local s = h - 40
	surface_SetDrawColor(color_black.r, color_black.g, color_black.b)
	surface_DrawRect(x + 5, y + 5, h - 5, h - 5)

	draw_Outline(x, y, w, h, color_white, 5)
	draw_Outline(x, y, h, h, color_white, 5)

	surface_SetMaterial(mat)
	surface_DrawTexturedRect(x + 20, y + 20, s, s)

	local bw = (w - h - 4)
	bw =  math_Clamp((bw * perc), 0, bw)
	if (bw > 0) then
		draw_Box(x + h, y + 5, bw, h - 10, barcolor(perc))
	end

	TextCentered(text or PercentText(perc), x + ((w + h) * .5), y + (h * .5), color_black)
end


local ink_texts = setmetatable({}, { __mode = 'k' })

local material_ink 		= WebMaterial 'sup/printer/ink-cartridge-refill.png'
local material_hp 		= WebMaterial 'sup/printer/health-care.png'
local material_print 	= WebMaterial 'sup/printer/printer.png'

function ENT:Draw(flags)
	Entity_DrawModel(self)

	local ink = self:GetInk()

	if SHADOW_DEPTH and flags and bit_band(flags, SHADOW_DEPTH) ~= 0 then return end
	if (not self:InDistance(150000)) then return end

	local pos = Entity_GetPos(self)
	local ang = Entity_GetAngles(self)

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 39.6)

	cam_Start3D2D(pos + ang:Up() * 24.99, ang, 0.01)
		draw_Box(x, y, w, h, color_grey)

		local maxInk = self:GetMaxInk()
		local cached = ink_texts[self]
		if not cached then
			cached = {}
			ink_texts[self] = cached
		end
		if cached[1] ~= ink or cached[2] ~= maxInk then
			cached[1], cached[2], cached[3] = ink, maxInk, ink .. '/' .. maxInk
		end
		drawbar(bx1, by1, bh1, bw1, ink/maxInk, material_ink, cached[3])
		drawbar(bx2, by2, bh2, bw2, self:GetHP()/100, material_hp)

		local printperc = predict(self:GetLastPrint(), printdelay)
		drawbar(bx3, by3, bh3, bw3, printperc, material_print)

		local pl = self:Getowning_ent()
		if IsValid(pl) then
			TextTop(pl:Name(), tx, ty, color_white)
		else
			TextTop('Unknown', tx, ty, color_white)
		end
	cam_End3D2D()
end

function ENT:Think()
	self.PressKeyText = (self:GetInk() < 5) and 'Установить новые чернилы' or nil
end

