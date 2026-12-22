-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/bonuses/cl_hud.lua
local function scale( value )
    return value * math.min( ScrW() / 1920, ScrH() / 1080 )
end

local function createFonts()
    for _, info in ipairs( {
        { 'title', 24, 700 },
        { 'text', 16, 600 },
        { 'help', 14, 600 }
    } ) do
        local name = 'mb_hud_' .. info[1]
        surface.CreateFont( name, { font = 'Montserrat', size = math.max( 1, math.Round( scale( info[2] ) ) ), weight = info[3], extended = true, antialias = true } )
        surface.CreateFont( name .. '_sd', { font = 'Montserrat', size = math.max( 1, math.Round( scale( info[2] ) ) ), weight = info[3], blursize = 3, extended = true, antialias = true } )
    end
end

createFonts()
hook.Add( 'OnScreenSizeChanged', 'MB_HUDFonts', createFonts )

local MAT_GLOW = WebMaterial( 'gmodrpbot/awards/glow.png', 'smooth mips noclamp' )
local MAT_SOCIAL = WebMaterial( 'gmodrpbot/awards/social-art.png', 'smooth mips noclamp' )
local MAT_F1 = WebMaterial( 'gmodrpbot/awards/key-f1.png', 'smooth mips noclamp' )
local MAT_BONUS = WebMaterial( 'gmodrpbot/awards/key-bonus.png', 'smooth mips noclamp' )

local COL_TITLE = Color( 249, 231, 211 )
local COL_GOLD = Color( 250, 197, 103 )
local COL_HELP = Color( 255, 255, 255, 128 )
local COL_SHADOW = Color( 0, 0, 0, 160 )
local COL_HELP_SHADOW = Color( 0, 0, 0, 80 )

local TITLE_FIRST = 'ПОЛУЧИТЕ'
local TITLE_LAST = 'ЗА ПОДПИСКУ'
local MORE = 'Подробнее'
local CONJUNCTION = 'или'
local HELP_FIRST = 'Чтобы скрыть это уведомление,'
local HELP_LAST = 'подпишитесь на все соц. сети'

local layout, configuredBonuses
local checkedPlayer, checkedBonuses, allTaken

hook.Add( 'OnScreenSizeChanged', 'MB_HUD_Layout', function()
    layout = nil
end )

local function measureLayout( bonuses )
    local total = 0
    for _, amount in pairs( bonuses ) do
        total = total + amount
    end

    local x = ScrW() / 2
    local center = x + scale( 16 )
    local reward = string.Comma( total, ' ' ) .. ' РУБ'
    local gap = scale( 8 )

    surface.SetFont( 'mb_hud_title' )
    local firstWidth = surface.GetTextSize( TITLE_FIRST )
    local rewardWidth = surface.GetTextSize( reward )
    local lastWidth = surface.GetTextSize( TITLE_LAST )
    local titleX = center - ( firstWidth + rewardWidth + lastWidth + gap * 2 ) / 2

    surface.SetFont( 'mb_hud_text' )
    local moreWidth = surface.GetTextSize( MORE )
    local orWidth = surface.GetTextSize( CONJUNCTION )
    local keyWidth, commandWidth = scale( 36 ), scale( 69 )
    local moreX = center - ( moreWidth + orWidth + keyWidth + commandWidth + gap * 3 ) / 2
    local keyX = moreX + moreWidth + gap
    local orX = keyX + keyWidth + gap

    surface.SetFont( 'mb_hud_help' )
    local helpFirstWidth = surface.GetTextSize( HELP_FIRST )
    local helpLastWidth = surface.GetTextSize( HELP_LAST )
    surface.SetFont( 'mb_hud_help_sd' )
    local shadowFirstWidth = surface.GetTextSize( HELP_FIRST )
    local shadowLastWidth = surface.GetTextSize( HELP_LAST )

    return {
        reward = reward,
        glowX = x - scale( 960 ), glowWidth = scale( 1920 ), glowHeight = scale( 300 ),
        socialX = x - scale( 200 ), socialY = scale( -7 ),
        socialWidth = scale( 428.4507 ), socialHeight = scale( 191.9139 ),
        titleX = titleX, titleY = scale( 43 ),
        rewardX = titleX + firstWidth + gap, lastX = titleX + firstWidth + rewardWidth + gap * 2,
        moreX = moreX, orX = orX, detailsY = scale( 88.5 ),
        keyX = keyX, commandX = orX + orWidth + gap, keyY = scale( 86 ),
        keyWidth = keyWidth, commandWidth = commandWidth, keyHeight = scale( 25 ), keyRadius = scale( 5 ),
        helpFirstX = center - helpFirstWidth / 2, helpLastX = center - helpLastWidth / 2,
        shadowFirstX = center - shadowFirstWidth / 2, shadowLastX = center - shadowLastWidth / 2,
        helpFirstY = scale( 129 ), helpLastY = scale( 146 )
    }
end

local function drawTextAt( text, font, x, y, color )
    surface.SetFont( font )
    surface.SetTextColor( color.r, color.g, color.b, color.a )
    surface.SetTextPos( math.ceil( x ), math.ceil( y ) )
    surface.DrawText( text )
end

local function drawLabel( text, font, x, y, color, shadow )
    drawTextAt( text, font .. '_sd', x, y, shadow or COL_SHADOW )
    drawTextAt( text, font, x, y, color )
end

hook.Add( 'HUDPaint', 'MB_HUD', function()
    local client = LocalPlayer()
    if not IsValid( client ) or WepSwitchDrawable then return end

    local bonuses = client:GetNetVar( 'mb_bonuses' )
    if client ~= checkedPlayer or bonuses ~= checkedBonuses then
        checkedPlayer, checkedBonuses = client, bonuses
        allTaken = mb.taken( client )
    end
    if allTaken then return end

    local config = mb.cfg.bonuses
    if not layout or config ~= configuredBonuses then
        configuredBonuses = config
        layout = measureLayout( config )
    end
    local l = layout

    RNDX.DrawMaterial( 0, l.glowX, 0, l.glowWidth, l.glowHeight, color_white, MAT_GLOW )
    RNDX.DrawMaterial( 0, l.socialX, l.socialY, l.socialWidth, l.socialHeight, color_white, MAT_SOCIAL )

    drawLabel( TITLE_FIRST, 'mb_hud_title', l.titleX, l.titleY, COL_TITLE )
    drawLabel( l.reward, 'mb_hud_title', l.rewardX, l.titleY, COL_GOLD )
    drawLabel( TITLE_LAST, 'mb_hud_title', l.lastX, l.titleY, COL_TITLE )

    drawLabel( MORE, 'mb_hud_text', l.moreX, l.detailsY, COL_HELP, COL_HELP_SHADOW )
    RNDX.DrawMaterial( l.keyRadius, l.keyX, l.keyY, l.keyWidth, l.keyHeight, COL_HELP, MAT_F1, RNDX.SHAPE_FIGMA )
    drawLabel( CONJUNCTION, 'mb_hud_text', l.orX, l.detailsY, COL_HELP, COL_HELP_SHADOW )
    RNDX.DrawMaterial( l.keyRadius, l.commandX, l.keyY, l.commandWidth, l.keyHeight, COL_HELP, MAT_BONUS, RNDX.SHAPE_FIGMA )

    drawTextAt( HELP_FIRST, 'mb_hud_help_sd', l.shadowFirstX, l.helpFirstY, COL_HELP_SHADOW )
    drawTextAt( HELP_FIRST, 'mb_hud_help', l.helpFirstX, l.helpFirstY, COL_HELP )
    drawTextAt( HELP_LAST, 'mb_hud_help_sd', l.shadowLastX, l.helpLastY, COL_HELP_SHADOW )
    drawTextAt( HELP_LAST, 'mb_hud_help', l.helpLastX, l.helpLastY, COL_HELP )
end )

timer.Remove( 'MB_UpdateAuth' )

