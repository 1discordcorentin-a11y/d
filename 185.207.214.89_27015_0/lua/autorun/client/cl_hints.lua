-- oink.industries
-- lua source: lua/autorun/client/cl_hints.lua
local COLOR_BACKGROUND = Color( 0, 0, 0, 200 )
local COLOR_OUTLINE = Color( 0, 0, 0, 150 )
local COLOR_HIGHLIGHT = Color( 255, 203, 91 )

local HINTS = {
    { Key = 'F6', Text = 'Открыть Донат-магазин', Highlight = true },
    { Key = 'M', Text = 'Открыть меню крафтов' },
    { Key = 'L', Text = 'Открыть уровни' },
    { Key = 'E', Text = 'Взаимодействие' },
    { Key = 'Y', Text = 'Текстовый чат' },
    { Key = 'X', Text = 'Голосовой чат' },
    { Key = 'Q', Text = 'Открыть меню пропов' },
    { Key = 'C', Text = 'Открыть игровое меню' },
    { Key = 'F1', Text = 'Бонусы за подписки' },
    { Key = 'F2', Text = 'Открыть меню кейсов' },
    { Key = 'F3', Text = 'Скрыть/показать курсор' },
    { Key = 'F4', Text = 'Открыть меню сервера' },
    { Key = 'F7', Text = 'Открыть GMod Pass' },
    { Key = 'P', Text = 'Вкл/выкл подсказки' }
}

surface.CreateFont( 'hints.key', { font = 'Roboto', size = 16, weight = 600, antialias = true, extended = true } )
surface.CreateFont( 'hints.key.blur', { font = 'Roboto', 16, blursize = 3, weight = 600, antialias = true, extended = true } )

surface.CreateFont( 'hints.text', { font = 'Roboto', size = 14, weight = 550, antialias = true, extended = true } )
surface.CreateFont( 'hints.text.blur', { font = 'Roboto', size = 14, weight = 550, antialias = true, extended = true } )

local sw

local enabled = false
local init = false

local function load()
    enabled = cookie.GetNumber( 'draw_hints', 1 ) == 1
    init = true
end

local oy = 4
local ox = 4
local m = 20
local off = 32

local w = 215
local h = 24

local alpha = 128

local function getHintsTop(client)
    if ( not enabled ) or ( not init ) then
        surface.SetFont( 'hints.text' )
        local _, height = surface.GetTextSize( 'Нажмите P, чтобы включить подсказки' )
        height = height + m
        return ScrH() - 20 - height - (client:WithinGreenZone() and height + m * 2 or 0)
    end

    local height = ( #HINTS * ( h + oy ) ) - oy
    return math.max(off, ScrH() - height - 180) - (client:WithinGreenZone() and m * 3 or 0)
end

hook.Add( 'GmodRPHintsTop', 'DrawHints', getHintsTop )

hook.Add( 'HUDPaint', 'DrawHints', function()
    sw = ScrW()

    local client = LocalPlayer()
    if not IsValid(client) then return end

    if ( not enabled ) or ( not init ) then
        local text = 'Нажмите P, чтобы включить подсказки'
        local x = sw - ox

        surface.SetFont( 'hints.text' )
        local tw, th = surface.GetTextSize( text )
        tw = tw + m
        th = th + m
        local y = getHintsTop(client) + th

        surface.SetDrawColor( ColorAlpha( COLOR_BACKGROUND, alpha ) )
        surface.DrawRect( x - tw, y - th, tw, th )

        surface.SetDrawColor( ColorAlpha( COLOR_OUTLINE, alpha ) )
        surface.DrawOutlinedRect( x - tw, y - th, tw, th )

        x = x - ( m / 2 )
        y = y - ( m / 2 )

        for _ = 1, 3 do
            draw.SimpleText( text, 'hints.text.blur', x, y, ColorAlpha( color_black, alpha ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
        end

        draw.SimpleText( text, 'hints.text', x, y, ColorAlpha( color_white, alpha ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )

        return
    end

    local x = sw - w - off
    local y = getHintsTop(client)

    for _, info in ipairs( HINTS ) do
        local shouldDraw = ( info.ShouldDraw or function() return true end )()
        if not shouldDraw then
            continue
        end

        local col
        if info.Rainbow then
            col = HSVToColor( ( CurTime() * 100 ) % 360, 1, 1 )
        elseif info.Highlight then
            col = COLOR_HIGHLIGHT
        else
            col = color_white
        end

        surface.SetDrawColor( COLOR_BACKGROUND )
        surface.DrawRect( x, y, w - h - ( oy / 2 ), h )

        surface.SetDrawColor( COLOR_OUTLINE )
        surface.DrawOutlinedRect( x, y, w - h - ( oy / 2 ), h )

        surface.SetDrawColor( COLOR_BACKGROUND )
        surface.DrawRect( x + w - h, y, h, h )

        surface.SetDrawColor( COLOR_OUTLINE )
        surface.DrawOutlinedRect( x + w - h, y, h, h )

        local key do
            key = info.Key

            local kx = x + w - ( h / 2 )
            local ky = y + ( h / 2 )

            for _ = 1, 3 do
                draw.SimpleText( key, 'hints.key.blur', kx, ky, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end

            draw.SimpleText( key, 'hints.key', kx, ky, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end

        local text do
            text = info.Text

            local tx = x + oy
            local ty = y + ( h / 2 )

            for _ = 1, 3 do
                draw.SimpleText( text, 'hints.text.blur', tx, ty, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            end

            draw.SimpleText( text, 'hints.text', tx, ty, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end

        y = y + h + oy
    end

    rp.HintsWidth = w
end )

local nextDown = 0
hook.Add( 'PreRender', 'BindHints', function()
    if CurTime() < nextDown then
        return
    end

    local focus = vgui.GetKeyboardFocus()
    if IsValid( focus ) then
        return
    end

    if input.IsKeyDown( KEY_P ) then
        cookie.Set( 'draw_hints', enabled and 0 or 1 )
        enabled = not enabled
        nextDown = CurTime() + 0.25
        hook.Run( 'ToggleGmodRPHints', enabled )
    elseif input.IsKeyDown( KEY_F9 ) then
        RunConsoleCommand( 'referral', 'main' )
        nextDown = CurTime() + 0.25
    end
end )


timer.Simple( 0, load )

