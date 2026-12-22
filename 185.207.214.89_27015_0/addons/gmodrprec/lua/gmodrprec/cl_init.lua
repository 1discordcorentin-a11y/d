-- oink.industries
-- lua source: addons/gmodrprec/lua/gmodrprec/cl_init.lua
local function createFonts()
    surface.CreateFont( 'mr_text_75', { font = 'VK Sans Display', size = mr.scale( 75 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mr_text_75_s', { font = 'VK Sans Display', size = mr.scale( 75 ), blursize = 3, weight = 800, extended = true, antialias = true } )

    surface.CreateFont( 'mr_text_45', { font = 'VK Sans Display', size = mr.scale( 45 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mr_text_45_s', { font = 'VK Sans Display', size = mr.scale( 45 ), blursize = 3, weight = 800, extended = true, antialias = true } )

    surface.CreateFont( 'mr_text_36', { font = 'VK Sans Display', size = mr.scale( 36 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mr_text_36_s', { font = 'VK Sans Display', size = mr.scale( 36 ), blursize = 3, weight = 800, extended = true, antialias = true } )

    surface.CreateFont( 'mr_text_28', { font = 'VK Sans Display', size = mr.scale( 28 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mr_text_28_s', { font = 'VK Sans Display', size = mr.scale( 28 ), blursize = 3, weight = 800, extended = true, antialias = true } )

    surface.CreateFont( 'mr_text_25', { font = 'VK Sans Display', size = mr.scale( 25 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mr_text_25_s', { font = 'VK Sans Display', size = mr.scale( 25 ), blursize = 3, weight = 800, extended = true, antialias = true } )
end

net.Receive( 'MR_OpenMenu', function()
    if IsValid( mr.frame ) then
        return
    end

    local fr = vgui.Create( 'MR_Frame' )
    fr:SetDiscount( true )
    fr:MakeBlocks()

    mr.frame = fr
end )

hook.Add( 'OnScreenSizeChanged', 'MR_CreateFonts', function()
    createFonts()
end )

hook.Add( 'PreRender', 'MR_Bind', function()
    if not input.IsKeyDown( KEY_ESCAPE ) then
        return
    end

    local popup = mr.popup
    local fr = mr.frame

    if IsValid( popup ) then
        popup:Close()
    elseif IsValid( fr ) then
        fr:Close()
    end
    if IsValid(escapeVGUI) and (IsValid( fr ) or IsValid( popup )) then
        closeESC()
    end
end )

createFonts()
