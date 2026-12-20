-- oink.industries
-- lua source: addons/outfitter_choose_your_player_model_160/lua/outfitter/skin.lua
local surface = surface
local draw = draw
local Color = Color

local SKIN = {}

SKIN.PrintName 		= "OutfitterNeon"
SKIN.Author 		= "Python1320 (Redesigned)"
SKIN.DermaVersion	= 1
SKIN.GwenTexture	= Material( "gwenskin/GModDefault.png" )

-- Цветовая палитра неонового интерфейса
local col_bg_dark = Color(20, 20, 25, 245)
local col_bg_lighter = Color(30, 30, 35, 245)
local col_neon_cyan = Color(0, 200, 255, 255)
local col_neon_cyan_glow = Color(0, 200, 255, 30)
local col_neon_hover = Color(0, 220, 255, 60)
local col_text = Color(240, 240, 255, 255)

SKIN.Colours = setmetatable({},{__index=function(t,k)
	setmetatable(t,{__index=error})
	SKIN.Colours = nil
	SKIN.Colours = table.Copy(SKIN.Colours)
	SKIN.Colours.Window.TitleActive		= col_neon_cyan
	SKIN.Colours.Window.TitleInactive	= Color(100,100,120,255)
	
	return SKIN.Colours[k]
end})

pcall(require,'urlimage')
local function URLImage(m)
	local first=true
	local img
	local function initator(...)
		if first then
			first = false
			img = surface.URLImage and surface.URLImage(m) -- begin fetching
		end
		if not img then return end 
		if img then
			return img(...)
		end
	end
	return initator
end
local xmashat = URLImage "https://metastruct.github.io/outfitter/xmashat.png"

function SKIN:PaintFrame( panel, w, h )
	
	if ( panel.m_bPaintShadow ) then
		DisableClipping( true )
		-- Неоновая мягкая тень
		draw.RoundedBox(12, -4, -4, w+8, h+8, Color(0, 0, 0, 100))
		DisableClipping( false )
	end
	
	-- Основной фон с закруглениями
	draw.RoundedBox(8, 0, 0, w, h, col_bg_dark)
	
	-- Верхняя панель (Header)
	draw.RoundedBoxEx(8, 0, 0, w, 24, Color(0, 150, 255, 40), true, true, false, false)
	
	-- Неоновые линии по краям для профессионального хай-тек вида
	draw.RoundedBox(0, 0, 23, w, 1, Color(0, 200, 255, 150))
	draw.RoundedBox(8, 0, 0, w, h, Color(0, 0, 0, 0))
	
	-- Эффект свечения обводки
	surface.SetDrawColor(0, 200, 255, 100)
	surface.DrawOutlinedRect(0, 0, w, h)
	surface.SetDrawColor(0, 200, 255, 30)
	surface.DrawOutlinedRect(1, 1, w-2, h-2)

	if ( panel.m_bPaintHat ) then
		DisableClipping( true )
		local hw,hh = xmashat()
		if hw then
			local now = RealTime()
			local startt = panel.skin_xhat_startt
			if startt==nil then 
				startt = now 
				panel.skin_xhat_startt = startt 
			end
			local f = now-startt
			f=f>1 and 1 or f
			surface.SetDrawColor(255,255,255,f*255)
			surface.DrawTexturedRect(-30,-32-8,64,64)
		end
		DisableClipping( false )
	end	
end

function SKIN:PaintTab( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	
	h = h - (panel:GetPropertySheet():GetActiveTab() == panel and 4 or 0)
	
	draw.RoundedBoxEx(6, 0, 0, w, h, Color(35, 35, 45, 200), true, true, false, false)
	
	if ( panel.Depressed ) then
		draw.RoundedBoxEx(6, 0, 0, w, h, Color(0, 150, 255, 80), true, true, false, false)
	elseif ( panel.Hovered ) then
		draw.RoundedBoxEx(6, 0, 0, w, h, col_neon_hover, true, true, false, false)
	end
	
	if ( panel:GetPropertySheet():GetActiveTab() == panel ) then
		draw.RoundedBoxEx(6, 0, 0, w, h, Color(45, 45, 55, 255), true, true, false, false)
		-- Светящаяся полоса активной вкладки
		draw.RoundedBox(0, 0, 0, w, 2, col_neon_cyan)
	end
end

function SKIN:PaintPropertySheet( panel, w, h )
	local ActiveTab = panel:GetActiveTab()
	
	-- Фон контента
	draw.RoundedBox(6, 0, 24, w, h-24, col_bg_lighter)
	
	-- Рамка контента
	surface.SetDrawColor(0, 200, 255, 50)
	surface.DrawOutlinedRect(0, 24, w, h-24)
end

function SKIN:PaintCheckBox( panel, w, h )

	if ( panel:GetDisabled() ) then
		local q = 0.5
		draw.RoundedBox(4, 0, 0, w, h, Color(30, 30, 30, 200))
		if ( panel:GetChecked() ) then
			draw.RoundedBox(2, 2, 2, w-4, h-4, Color(0, 100, 120, 255))
		end
	else
		-- Неоновый чекбокс
		draw.RoundedBox(4, 0, 0, w, h, Color(15, 15, 20, 255))
		surface.SetDrawColor(0, 200, 255, 100)
		surface.DrawOutlinedRect(0, 0, w, h)
		
		if ( panel:GetChecked() ) then
			-- Светящийся центр
			draw.RoundedBox(2, 2, 2, w-4, h-4, col_neon_cyan)
			-- Блик
			draw.RoundedBox(2, 1, 1, w-2, h-2, col_neon_cyan_glow)
		end
	end
end


function SKIN:PaintButton( panel, w, h )
	if ( !panel.m_bBackground ) then return end
	
	local rad = 6
	local btnColor = Color(35, 35, 45, 255)
	local outlineColor = Color(0, 150, 255, 80)
	
	if ( panel:GetDisabled() ) then
		btnColor = Color(20, 20, 25, 255)
		outlineColor = Color(50, 50, 50, 255)
	elseif ( panel.Depressed || panel:IsSelected() || panel:GetToggle() ) then
		btnColor = Color(0, 150, 255, 150)
		outlineColor = col_neon_cyan
	elseif ( panel.Hovered ) then
		btnColor = Color(0, 100, 150, 200)
		outlineColor = col_neon_cyan
		-- Добавляем легкое свечение при наведении
		draw.RoundedBox(rad, -1, -1, w+2, h+2, col_neon_cyan_glow)
	end

	draw.RoundedBox(rad, 0, 0, w, h, btnColor)
	
	-- Рисуем неоновую рамку
	surface.SetDrawColor(outlineColor.r, outlineColor.g, outlineColor.b, outlineColor.a)
	-- Эмулируем скругленную обводку поверх прямоугольника
	draw.RoundedBox(rad, 1, 1, w-2, h-2, Color(0,0,0,0))
end

derma.DefineSkin( "Outfitter", "OutfitterNeon", SKIN )
--derma.RefreshSkins()
