-- oink.industries
-- lua source: addons/script_mcrafts/lua/mcrafts/cl_menu.lua
local ww = function( w )
    return ScrW( ) / 1920 * w
end
local hh = function( h )
    return ScrH( ) / 1080 * h
end

for _, font in ipairs( {
    { 30, true }, { 26, true }, { 22, false }, { 22, true },
    { 14, true }, { 23, true }, { 24, true }, { 65, true },
    { 17, true }, { 16, true }, { 14 }, { 20, true }, { 21, true },
    { 18, true }, { 18, false }, { 16, false }
} ) do
    local size = font[1]
    local bold = font[2]
    surface.CreateFont( "actay." .. size .. (bold and ".b" or ""), {
        font = "Actay Wide Bd",
        size = ww( size ),
        weight = bold and 700 or 300,
        extended = true
    } )
end

local Colors = {
    Back = Color( 12, 12, 12, 230 ),
    Background = HexToColor( "121212" ),
    BackgroundLight = HexToColor( "161616" ),
    Primary = HexToColor( "202020" ),
    OutlinePrimary = Color( 255, 255, 255, 13 ),
    Hover = Color( 255, 255, 255, 16 ),
    Selected = HexToColor( "372D18" ),
    OutlineSelected = Color( 234, 193, 89, 128 ),

    Black = Color( 0, 0, 0 ),
    White = Color( 255, 255, 255 ),

    Scrollbar = Color( 255, 255, 255, 77 ),
    ScrollbarBackground = Color( 77, 77, 77, 60 ),

    Yellow = Color( 234, 193, 89 ),
    Red = HexToColor( "EB4B4B" ),
    Green = HexToColor( "AAEA59" ),
    Blue = Color( 89, 190, 234 ),

    Secondary = Color( 70, 70, 70 ),
    Accent = Color( 100, 100, 100 ),
    Text = Color( 255, 255, 255, 51 ),
    TextActive = Color( 255, 255, 255, 128 ),
    TextSecondary = Color( 200, 200, 200 )
}

local Materials = {
    Close = Material( "gui/cross.png", "mips smooth" ),
    Search = WebMaterial( "donate/search.png", "mips smooth" ),
    Fuel = WebMaterial( "gmodrp/mcrafts/fuel.png", "mips smooth" ),
    Bonus = WebMaterial( "donate/bonus.png", "mips smooth" ),

    GradientLeft = Material( "vgui/gradient-l", "mips smooth" ),
    GradientRight = Material( "vgui/gradient-r", "mips smooth" ),
    Circle = WebMaterial( "battlepass/circle.png", "mips smooth" ),
    Arrow = WebMaterial( "battlepass/arrow_up.png", "mips smooth" ),
    Clover = WebMaterial( "donate/cards/luck.png", "mips smooth" ),
    Repair = WebMaterial( "gmodrp/mcrafts/repair.png", "mips smooth" ),
    Inventory = WebMaterial( "donate/shop.png", "mips smooth" ),
    Back = WebMaterial( "donate/back_image.png", "smooth" ),
}

local Rarities = MCrafts.RARITIES

net.Receive( "mcrafts.freecraft", function( )
    local ply = LocalPlayer( )
    if not IsValid( ply ) then return end
    ply:SetNWBool( "FreeCraftAvail", net.ReadBool( ) )
    ply:SetNWInt( "FreeCraftNeedLevel", net.ReadUInt( 12 ) )
    ply:SetNWInt( "FreeCraftAvail_time", net.ReadUInt( 11 ) )
end )

local function sendFreeCraftRequest( )
    if util.NetworkStringToID( "mcrafts.freecraft" ) == 0 or not IsValid( LocalPlayer( ) ) then return end
    timer.Remove( "mcrafts.freecraft.ready" )
    net.Start( "mcrafts.freecraft" )
    net.WriteBool( true )
    net.SendToServer( )
    return true
end

local function requestFreeCraftState( )
    if not sendFreeCraftRequest( ) and not timer.Exists( "mcrafts.freecraft.ready" ) then
        timer.Create( "mcrafts.freecraft.ready", 0.1, 100, sendFreeCraftRequest )
    end
end

hook.Add( "InitPostEntity", "mcrafts.freecraft", requestFreeCraftState )
if IsValid( LocalPlayer( ) ) then requestFreeCraftState( ) end

local craftResultPanel
net.Receive( "mcrafts.craft", function( )
    local success = net.ReadBool( )
    if !IsValid( craftResultPanel ) then
        return
    end

    craftResultPanel.resultMessage = success and "Успех" or "Неудача"

    if craftResultPanel.OnCraftResult then
        craftResultPanel:OnCraftResult( success )
    end
end )

net.Receive( "mcrafts", function( )
    local mode = net.ReadUInt( 4 )
    if mode == 1 then
        ui.Message( "Крафты", net.ReadString( ) )
    elseif mode == 2 then
        local ref = net.ReadString( )
        local inventory = LocalPlayer( ):GetMCraftsInventory( )
        if !inventory then
            return
        end

        for _, item in pairs( inventory ) do
            if item.item_ref == ref then
                item:NetRead( ref )
                return
            end
        end

        local itemInstance = setmetatable( {}, MCrafts.ITEM )
        itemInstance:NetRead( ref )

        table.insert( inventory, itemInstance )
        if inventory.InvalidateCache then
            inventory:InvalidateCache( )
        end
    end
end )

// Debugging
local reverseWW = function( w )
    return w / ScrW( ) * 1920
end

local reverseHH = function( h )
    return h / ScrH( ) * 1080
end

local debugPanel
function debugPanel( panel, inherit )
    if GetConVar( "developer" ):GetInt( ) != 10 then
        return
    end
    if !IsValid( panel ) then
        return
    end
    if panel._bDebugging then
        return
    end

    local old = panel.PaintOver
    panel._vColor = Color( math.random( 50, 255 ), math.random( 50, 255 ), math.random( 50, 255 ) )
    panel.PaintOver = function( s, w, h )
        if old then
            old( s, w, h )
        end

        local alpha = s:IsHovered( ) and 255 or math.sin( (CurTime( ) * 3) % 360 ) * 100
        if alpha < 0 then
            return
        end

        surface.SetDrawColor( ColorAlpha( s._vColor, alpha ) )
        surface.DrawOutlinedRect( 0, 0, w, h, 2 )

        if !inherit then
            surface.DisableClipping( true )
            draw.SimpleText( "DEV MODE", "DermaLarge", w / 2, -0, Color( 255, 255, 255, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
            surface.DisableClipping( false )
        end

        if s:IsHovered( ) then
            local before = DisableClipping( true )
            local x, y = s:GetPos( )
            local wide, tall = s:GetSize( )
            local info = string.format( "x: %s, y: %s, w: %s, h: %s", x, y, reverseWW( wide ), reverseHH( tall ) )
            draw.SimpleText( info, "DermaDefault", w / 2, h - 2, Color( 255, 255, 255, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )
            DisableClipping( before )
        end
    end

    local old = panel.OnChildAdded
    panel._bDebugging = true
    panel.OnChildAdded = function( s, child )
        if old then
            old( s, child )
        end
        debugPanel( child, true )
    end

    for k, v in pairs( panel:GetTable( ) ) do
        if ispanel( v ) then
            debugPanel( v, true )
        end
    end
end

local function roundedBox( round, x, y, w, h, color )
    local limit = math.min( w, h ) / 2
    if round >= limit then
        return RNDX.Draw( limit, x, y, w, h, color, RNDX.SHAPE_CIRCLE )
    end

    return RNDX.Draw( round, x, y, w, h, color )
end

local function drawOutlinedRoundedBox( round, x, y, w, h, color, outlineColor )
    local limit = math.min( w, h ) / 2
    local shape = round >= limit and RNDX.SHAPE_CIRCLE or nil
    local radius = math.min( round, limit )

    RNDX.Draw( radius, x, y, w, h, color, shape )
    RNDX.DrawOutlined( radius, x, y, w, h, outlineColor, 1, shape )
end

local function colorOnDown( btn, color )
    if btn:IsDown( ) then
        local c = color:Copy( )
        c:SetBrightness( c:GetBrightness( ) - 0.05 )
        return c
    elseif btn:IsHovered( ) then
        local c = color:Copy( )
        c:SetBrightness( c:GetBrightness( ) + 0.05 )
        return c
    end

    return color
end

local rad_180 = math.rad( 180 )
local function createPolyCircle( x, y, radius, degree )
    local cir = {}

    table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
    for i = 0, 45 do
        local a = rad_180 - math.rad( (i / 45) * degree )
        table.insert( cir, {
            x = x + math.sin( a ) * radius,
            y = y + math.cos( a ) * radius,
            u = math.sin( a ) / 2 + 0.5,
            v = math.cos( a ) / 2 + 0.5
        } )
    end

    return cir
end

local function createItemRow( item, parent, options )
    local options = options or { showCrafted = false }
    local itemRow = vgui.Create( "DButton", parent )
    itemRow:Dock( TOP )
    itemRow:SetTall( hh( 84 ) )
    local gradientColor = HSVToColor( 0, 0, 0.3 )

    local position
    local velocity = Vector( 0, 0, 0 )
    local iconSize = ww( 16 )
    local badgeSize = ww( 22 )

    local function ownedCount( )
        local owned = LocalPlayer( ):GetMCraftsInvItems( item.uid )
        return owned and #owned or 0
    end

    itemRow.Paint = function( s, w, h )
        roundedBox( 16, 0, 0, w, h, Colors.Background )
        local owned = options.showCrafted and ownedCount( ) or 0

        if s.selected then
            surface.SetMaterial( Materials.GradientRight )
            surface.SetDrawColor( gradientColor )
            surface.DrawTexturedRect( w * 0.5, 0, w, h )
        end

        surface.SetMaterial( Materials.Arrow )
        surface.SetDrawColor( Colors.White )

        if owned > 0 then
            surface.SetFont( "actay.16.b" )
            local tw, th = surface.GetTextSize( owned )
            local wide = math.max( badgeSize, tw + ww( 14 ) )
            local x = w - ww( 24 ) - wide

            RNDX.Draw( badgeSize / 2, x, h / 2 - badgeSize / 2, wide, badgeSize, Colors.Green, RNDX.SHAPE_CIRCLE )
            draw.SimpleText( owned, "actay.16.b", x + (wide - tw) / 2, h / 2, Colors.Black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        else
            local dt = RealFrameTime( )
            position, velocity = SpringLerp( position or -iconSize, s.selected and ww( 37 ) or -iconSize, velocity, 100, 10, dt )
            surface.DrawTexturedRectRotated( w - position, h / 2, iconSize * 0.8, iconSize * 0.5, -90 )
        end
        return true
    end

    local icon = vgui.Create( "EditablePanel", itemRow )
    icon:Dock( LEFT )
    icon:SetWide( hh( 84 ) )
    icon.Paint = function( s, w, h )
        surface.SetDrawColor( 255, 255, 255 )
        surface.SetMaterial( item.icon )
        surface.DrawTexturedRect( 0, 0, w, h )
    end
    icon:SetMouseInputEnabled( false )

    local info = vgui.Create( "EditablePanel", itemRow )
    info:Dock( FILL )
    info:SetMouseInputEnabled( false )
    local spacing = ww( 18 )
    local rarity = MCrafts.GetRarity( item )
    local rarityInfo = Rarities[rarity]
    local subtitleColor = rarity == "rare" and Colors.TextActive or rarityInfo.clr
    info.Paint = function( s, w, h )
        local subtitle
        if item.limit then
            subtitle = rarityInfo.name .. " · осталось " .. (MCrafts.Limits[item.uid] or 1) .. " шт"
        elseif rarity != "rare" then
            subtitle = rarityInfo.name
        end

        if !subtitle then
            draw.SimpleText( item.name, "actay.21.b", spacing, h / 2, rarityInfo.clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            return
        end

        draw.SimpleText( item.name, "actay.21.b", spacing, h / 2 - 16, rarityInfo.clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        draw.SimpleText( subtitle, "actay.14", spacing, h / 2 + 16, subtitleColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    return itemRow
end

local function itemsScroll( parent )
    local scroll = ui.Create( "ui_scrollpanel", parent ) // vgui.Create( "DScrollPanel", parent )
    scroll:SetSpacing( hh( 8 ) )
    scroll.scrollBar.Paint = function( s, w, h )
        RNDX.Draw( 2, w / 2 - ww( 1 ), 0, ww( 2 ), h, Colors.ScrollbarBackground )
    end
    scroll.scrollBar.scrollButton.Paint = function( s, w, h )
        RNDX.Draw( 2, 0, 0, w, h, Colors.Scrollbar )
    end

    return scroll
end

local MAX_SPRING_STEP = 0.05

function SpringLerp( current, target, velocity, stiffness, damping, deltaTime )
    deltaTime = math.min( deltaTime or 0, MAX_SPRING_STEP )

    -- Convert scalars to vectors for unified processing
    local isNumber = false
    if isnumber( current ) then
        current = Vector( current, 0, 0 )
        target = Vector( target, 0, 0 )
        velocity = Vector( velocity, 0, 0 )
        isNumber = true
    end

    local displacement = current - target
    local springForce = -stiffness * displacement
    local dampingForce = -damping * velocity
    local force = springForce + dampingForce

    local acceleration = force -- mass = 1
    velocity = velocity + acceleration * deltaTime
    current = current + velocity * deltaTime

    if isNumber then
        return current.x, velocity.x
    else
        return current, velocity
    end
end

local function SpringLerpVector( current, target, velocity, dt, stiffness, damping )
    dt = math.min( dt or 0, MAX_SPRING_STEP )

    local displacement = current - target
    local springForce = -stiffness * displacement
    local dampingForce = -damping * velocity
    local force = springForce + dampingForce

    local acceleration = force
    velocity = velocity + acceleration * dt
    current = current + velocity * dt

    return current, velocity
end

local function createFiltersBar( parent )
    local selectedRarities = {}

    local bar = vgui.Create( "EditablePanel", parent )
    bar:Dock( TOP )
    bar:SetTall( hh( 72 ) )
    bar.OnChanged = function( s, text, rarities )
    end

    local searchBar = vgui.Create( "EditablePanel", bar )
    searchBar:Dock( FILL )
    searchBar:SetCursor( "beam" )
    local iconSize = ww( 20 )

    local textEntry = vgui.Create( "DTextEntry", searchBar )
    textEntry:Dock( FILL )
    textEntry:DockMargin( iconSize * 3, 0, 0, 0 )
    textEntry:SetFont( "actay.21.b" )
    textEntry:SetTextColor( Colors.Text )
    textEntry:SetDrawBackground( false )
    textEntry:SetPlaceholderText( "Поиск" )
    textEntry:SetPlaceholderColor( Colors.Text )
    textEntry:SetDrawLanguageID( false )
    textEntry.OnTextChanged = function( s )
        bar:OnChanged( s:GetText( ), selectedRarities )
    end
    textEntry.Paint = function( s, w, h )
        if (s.GetPlaceholderText && s.GetPlaceholderColor && s:GetPlaceholderText( ) && s:GetPlaceholderText( ):Trim( ) != "" && s:GetPlaceholderColor( ) && (!s:GetText( ) || s:GetText( ) == "")) then
            local oldText = s:GetText( )

            s:SetText( s:GetPlaceholderText( ) )
            s:DrawTextEntryText( s:GetPlaceholderColor( ), s:GetHighlightColor( ), s:GetCursorColor( ) )
            s:SetText( oldText )
        end
        s:DrawTextEntryText( Colors.White, Colors.Text, Colors.White )
    end

    bar.FilterItems = function( s, items )
        local result = {}
        local query = utf8.lower( (textEntry:GetText( ) or ""):Trim( ) )
        for _, item in pairs( items ) do
            local matchesText = true
            local matchesRarity = true

            if query != "" then
                matchesText = string.find( utf8.lower( item.name or "" ), query, 1, true ) != nil
            end

            if table.Count( selectedRarities ) > 0 then
                matchesRarity = selectedRarities[MCrafts.GetRarity( item )] == true
            end

            if matchesText and matchesRarity then
                table.insert( result, item )
            end
        end

        return MCrafts.SortByRarity( result )
    end

    searchBar.OnFocusChanged = function( s, focused )
        if focused then
            textEntry:RequestFocus( )
            textEntry:SetFocusTopLevel( true )
        end
    end
    searchBar.OnMousePressed = function( s, mc )
        textEntry:RequestFocus( )
        textEntry:SetFocusTopLevel( true )
    end

    searchBar.Paint = function( s, w, h )
        drawOutlinedRoundedBox( 64, 0, 0, w, h, (s:IsHovered( ) or textEntry:IsEditing( )) and Colors.Primary or Colors.Background, Colors.OutlinePrimary )

        surface.SetMaterial( Materials.Search )
        surface.SetDrawColor( Colors.Text )
        surface.DrawTexturedRect( ww( 24 ), h / 2 - iconSize / 2, iconSize, iconSize )
    end

    local filterPanel = vgui.Create( "DButton", bar )
    filterPanel:Dock( RIGHT )
    filterPanel:SetWide( ww( 267 ) )
    filterPanel:DockMargin( ww( 12 ), 0, 0, 0 )

    local iconSize = ww( 16 )
    local closed = false
    local clearButton = vgui.Create( "DButton", filterPanel )
    clearButton:Dock( LEFT )
    clearButton:DockMargin( ww( 24 ) - iconSize / 2, 0, 0, 0 )
    clearButton:SetWide( iconSize * 2 )
    clearButton.Paint = function( s, w, h )
        surface.SetMaterial( Materials.Close )
        surface.SetDrawColor( Colors.TextActive )
        surface.DrawTexturedRect( w / 2 - iconSize / 2, h / 2 - iconSize / 2, iconSize, iconSize )
        return true
    end
    clearButton.DoClick = function( s )
        selectedRarities = {}
        bar:OnChanged( textEntry:GetText( ), selectedRarities )
    end

    local velocity = Vector( 0, 0, 0 )
    local rotation = -180
    local textXPos
    filterPanel.Paint = function( s, w, h )
        drawOutlinedRoundedBox( 64, 0, 0, w, h, colorOnDown( s, Colors.Background ), Colors.OutlinePrimary )

        local countSelected = table.Count( selectedRarities )
        clearButton:SetVisible( countSelected > 0 )

        local toX = countSelected > 0 and ww( 24 ) * 2 + iconSize * 1.5 or ww( 24 )
        if !textXPos then
            textXPos = toX
        end

        textXPos = Lerp( FrameTime( ) * 10, textXPos, toX )
        draw.SimpleText( countSelected > 0 and "Выбрано: " .. countSelected or "Все виды", "actay.21.b", textXPos, h / 2, Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

        surface.SetMaterial( Materials.Arrow )
        surface.SetDrawColor( Colors.TextActive )

        local dt = RealFrameTime( )
        rotation, velocity = SpringLerp( rotation, closed and -180 or 0, velocity, 100, 10, dt )
        surface.DrawTexturedRectRotated( w - ww( 24 ) - iconSize / 2, h / 2, iconSize * 0.8, iconSize * 0.4, rotation )

        return true
    end
    filterPanel.DoClick = function( s )
        closed = !closed

        if IsValid( s.rarityPanel ) then
            s.rarityPanel:Remove( )
        end

        if closed then
            return
        end

        local w = s:GetWide( )

        local size = ww( 150 )
        local fromX, fromY = s:LocalToScreen( w, s:GetTall( ) )
        local toX, toY = s:LocalToScreen( w - size, s:GetTall( ) )
        s.rarityPanel = vgui.Create( "EditablePanel" )
        s.rarityPanel:SetPos( fromX, fromY )
        s.rarityPanel:SetSize( size, hh( 120 ) )
        s.rarityPanel:MakePopup( )

        function s.rarityPanel:doAnim( toX, toY, speed, cback )
            local anim = self:NewAnimation( 1, 0.1, -1 )
            anim.Pos = Vector( toX, toY, 0 )
            anim.Vel = Vector( 0, 0, 0 )

            local startX, startY = self:GetPos( )
            anim.CurrentPos = Vector( startX, startY, 0 )

            self.Think = function( self )
                local dt = RealFrameTime( )
                if not dt or dt <= 0 then
                    return
                end

                anim.CurrentPos, anim.Vel = SpringLerpVector( anim.CurrentPos, anim.Pos, anim.Vel, dt, speed, 20 )

                self:SetPos( anim.CurrentPos.x, anim.CurrentPos.y )

                if math.abs( anim.Vel.x ) <= 0.0001 then
                    -- self:SetPos( anim.Pos.x, anim.Pos.y )
                    self.Think = nil
                    if cback then
                        cback( self )
                    end
                end
            end
        end
        s.rarityPanel:doAnim( toX, toY, 300 )

        s.rarityPanel.OnFocusChanged = function( s, focused )
            if !focused and IsValid( s ) and vgui.GetHoveredPanel( ) != filterPanel then
                s:Remove( )
                closed = true
            end
        end

        local spacing = ww( 14 )
        local circleSize = ww( 8 )

        surface.SetFont( "actay.14" )

        for rarityType, rarity in SortedPairsByMemberValue( Rarities, "order" ) do
            local btn = vgui.Create( "DButton", s.rarityPanel )
            btn:Dock( TOP )
            btn:DockMargin( 0, hh( 8 ), 0, 0 )
            local tw, th = surface.GetTextSize( rarity.name )

            btn:SetTall( th + spacing )
            local buttonColor = rarity.clr:Copy( )
            buttonColor:SetBrightness( 0.5 )
            btn.Paint = function( s, w, h )
                local wide = tw + spacing * 2 + (selectedRarities[rarityType] and circleSize or 0)
                roundedBox( 32, w - wide, 0, wide, h, colorOnDown( s, buttonColor ) )
                draw.SimpleText( rarity.name, "actay.14", w - spacing, h / 2, Colors.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

                if selectedRarities[rarityType] then
                    RNDX.DrawCircle( w - wide + spacing, h / 2, circleSize, rarity.clr )
                end
                return true
            end
            btn.DoClick = function( s )
                if selectedRarities[rarityType] then
                    selectedRarities[rarityType] = nil
                else
                    selectedRarities[rarityType] = true
                end

                bar:OnChanged( textEntry:GetText( ), selectedRarities )
                if IsValid( s.rarityPanel ) then
                    s.rarityPanel:Remove( )
                end
            end
        end
    end
    filterPanel:DoClick( )

    return bar
end

local function isFreeCraft( item, options )
    if !item or item.limit or item.recipe then
        return false
    end
    if (options.fuel or 0) > 0 or (options.donateChance or 0) > 0 then
        return false
    end

    return LocalPlayer( ):GetNWBool( "FreeCraftAvail", false )
end

---@return string|nil
local function freeCraftHint( item, options )
    if !item or item.limit or item.recipe then
        return
    end
    if (options.fuel or 0) > 0 or (options.donateChance or 0) > 0 then
        return "без топлива и шансов — бесплатно"
    end

    local ply = LocalPlayer( )
    if ply:GetNWBool( "FreeCraftAvail", false ) then
        return
    end

    local needLevel = ply:GetNWInt( "FreeCraftNeedLevel", 0 )
    if needLevel > 0 and ply:GetLevel( ) < needLevel then
        return "бесплатный крафт с " .. needLevel .. " уровня"
    end

    local minutes = ply:GetNWInt( "FreeCraftAvail_time", 0 )
    if minutes > 0 then
        return "бесплатный крафт через " .. minutes .. " мин"
    end

    return "бесплатные крафты на сегодня кончились"
end

local function drawWrappedText( texts, font, color, x, y, w, alignX, alignY )
    local tw, th = 0
    for i, line in ipairs( texts ) do
        tw, th = draw.SimpleText( line, font, x, y + (i - 1) * ((th or 0) + hh( 8 )), color, alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP )

    end
    return th
end

local function craftInfoPanel( parent, options )
    local mainPanel = vgui.Create( "EditablePanel", parent )
    mainPanel:Dock( FILL )
    mainPanel:DockMargin( ww( 54 ), hh( 48 ), 0, 0 )
    mainPanel.OnChange = function( s, fuel, donateChance )
        fuelToAdd = fuel
        donateChance = donateChance
    end

    local texts = {
        "У вас есть возможность повысить шансы для успешного крафта, при помощи ",
        "Можно получить у скупщика топлива или за ежедневный вход в игру.",
        "Для повышения шанса, используется ваш донат-баланс. (10% шанса = 59 RUB)"
    }
    local wrappedTexts
    mainPanel.Paint = function( s, w, h )
        if !wrappedTexts then
            wrappedTexts = {}
            for _, text in ipairs( texts ) do
                wrappedTexts[#wrappedTexts + 1] = string.Wrap( "actay.16", text, w )
            end
            return
        end
    end

    local highChancesInfo = vgui.Create( "EditablePanel", mainPanel )
    highChancesInfo:Dock( TOP )
    highChancesInfo:SetTall( hh( 86 ) )
    highChancesInfo:DockMargin( 0, 0, 0, hh( 48 ) )
    highChancesInfo.Paint = function( s, w, h )
        local tw, th = draw.SimpleText( "Увеличь свои шансы", "actay.30.b", 0, 0, Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        local y = th / 2 + hh( 32 )

        local th = drawWrappedText( wrappedTexts[1], "actay.16", Colors.TextActive, 0, y, w, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

        surface.SetTextColor( Colors.Green )
        surface.DrawText( "донат-валюты" )

        surface.SetTextColor( Colors.TextActive )
        surface.DrawText( " или " )

        surface.SetTextColor( Colors.Blue )
        surface.DrawText( "топливо удачи" )
    end

    local fuelToAdd = 0
    local donateChance = 0
    do
        local fuelInfo = vgui.Create( "EditablePanel", mainPanel )
        fuelInfo:Dock( TOP )
        fuelInfo:SetTall( hh( 232 ) )
        fuelInfo.Paint = function( s, w, h )
            surface.SetDrawColor( Colors.Text )
            surface.DrawLine( 0, 1, w, 1 )

            local tw, th = draw.SimpleText( "Топливо удачи", "actay.26.b", 0, hh( 38 ), Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
            drawWrappedText( wrappedTexts[2], "actay.16", Colors.TextActive, 0, th / 2 + hh( 46 ) + hh( 32 ), w, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
        local addFuelBar = vgui.Create( "EditablePanel", fuelInfo )
        addFuelBar:Dock( BOTTOM )
        addFuelBar:SetTall( hh( 72 ) )

        local totalFuelAdded = vgui.Create( "EditablePanel", addFuelBar )
        totalFuelAdded:Dock( RIGHT )
        totalFuelAdded:SetWide( ww( 117 ) )
        totalFuelAdded:DockMargin( ww( 20 ), 0, 0, 0 )
        totalFuelAdded.Paint = function( s, w, h )
            drawOutlinedRoundedBox( 64, 0, 0, w, h, Colors.Background, Colors.OutlinePrimary )

            draw.SimpleText( "+" .. fuelToAdd * 2 .. "%", "actay.22.b", w / 2, h / 2, Colors.Blue, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end

        local addFuelButton = vgui.Create( "EditablePanel", addFuelBar )
        addFuelButton:Dock( FILL )
        addFuelButton:DockPadding( ww( 20 ), hh( 20 ), ww( 20 ), hh( 20 ) )
        local iconSize = ww( 18 )
        local spacing = ww( 30 )
        addFuelButton.Paint = function( s, w, h )
            drawOutlinedRoundedBox( 64, 0, 0, w, h, Colors.Background, Colors.OutlinePrimary )

            surface.SetMaterial( Materials.Fuel )
            surface.SetDrawColor( Colors.Blue )
            surface.DrawTexturedRect( spacing, h / 2 - iconSize / 2, iconSize, iconSize )
            draw.SimpleText( fuelToAdd, "actay.22.b", spacing + iconSize + ww( 14 ), h / 2, Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end
        local maxFuelButton = vgui.Create( "DButton", addFuelButton )
        maxFuelButton:Dock( RIGHT )
        maxFuelButton:SetWide( ww( 52 ) )
        maxFuelButton.Paint = function( s, w, h )
            roundedBox( 14, 0, 0, w, h, colorOnDown( s, Colors.BackgroundLight ) )
            draw.SimpleText( "MAX", "actay.14.b", w / 2, h / 2, Colors.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            return true
        end
        maxFuelButton.DoClick = function( s )
            fuelToAdd = math.min( 5, LocalPlayer( ):GetLuckyFuel( ) )
            mainPanel:OnChange( fuelToAdd, donateChance )
        end

        local adjustFuelButtons = vgui.Create( "DButton", addFuelButton )
        adjustFuelButtons:Dock( RIGHT )
        adjustFuelButtons:SetWide( ww( 65 ) )
        adjustFuelButtons:DockMargin( 0, 0, ww( 10 ), 0 )
        adjustFuelButtons:SetDoubleClickingEnabled( false )
        adjustFuelButtons.Paint = function( s, w, h )
            local x, y = s:LocalCursorPos( )
            RNDX.Draw( 14, 0, 0, w / 2, h, x < w / 2 and colorOnDown( s, Colors.BackgroundLight ) or Colors.BackgroundLight, RNDX.NO_TR + RNDX.NO_BR )
            draw.SimpleText( "-", "actay.24.b", w / 4, h / 2, Colors.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

            RNDX.Draw( 14, w / 2, 0, w / 2, h, x > w / 2 and colorOnDown( s, Colors.Primary ) or Colors.Primary, RNDX.NO_TL + RNDX.NO_BL )
            draw.SimpleText( "+", "actay.24.b", w / 4 * 3, h / 2, Colors.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

            surface.SetDrawColor( Colors.Scrollbar )
            surface.DrawLine( w / 2, 0, w / 2, h )

            return true
        end
        adjustFuelButtons.DoClick = function( s )
            local x, y = s:LocalCursorPos( )
            if x < s:GetWide( ) / 2 then
                fuelToAdd = math.max( 0, fuelToAdd - 1 )
            else
                fuelToAdd = math.min( 5, LocalPlayer( ):GetLuckyFuel( ), fuelToAdd + 1 )
            end
            mainPanel:OnChange( fuelToAdd, donateChance )
        end
    end

    do
        local donateChanceInfo = vgui.Create( "EditablePanel", mainPanel )
        donateChanceInfo:Dock( TOP )
        donateChanceInfo:SetTall( hh( 185 ) )
        donateChanceInfo:DockMargin( 0, hh( 48 ), 0, 0 )
        donateChanceInfo.Paint = function( s, w, h )
            local tw, th = draw.SimpleText( "За донат-валюту", "actay.26.b", 0, 0, Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
            local y = th / 2 + hh( 32 )

            local th = drawWrappedText( wrappedTexts[3], "actay.16", Colors.TextActive, 0, y, w, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end

        local addDonateBar = vgui.Create( "EditablePanel", donateChanceInfo )
        addDonateBar:Dock( BOTTOM )
        addDonateBar:SetTall( hh( 72 ) )

        local buttons = {}
        local iconSize = ww( 18 )
        local iconSpacing = ww( 14 )
        for index = 1, 3 do
            local addDonateButton = vgui.Create( "DButton", addDonateBar )
            table.insert( buttons, addDonateButton )
            addDonateButton:Dock( LEFT )
            addDonateButton:DockMargin( 0, 0, ww( 16 ), 0 )
            addDonateButton:SetDoubleClickingEnabled( false )
            addDonateButton.Paint = function( s, w, h )
                local selected = donateChance == index
                if selected then
                    roundedBox( 64, 0, 0, w, h, colorOnDown( s, Colors.Yellow ) )
                else
                    drawOutlinedRoundedBox( 64, 0, 0, w, h, colorOnDown( s, Colors.Background ), Colors.OutlinePrimary )
                end

                local tw, th = draw.SimpleText( "+" .. index * 10 .. "%", "actay.22.b", w / 2 + iconSize / 2 + iconSpacing / 2, h / 2, selected and Colors.Black or Colors.White, TEXT_ALIGN_CENTER,
                                                TEXT_ALIGN_CENTER )

                surface.SetMaterial( Materials.Clover )
                surface.SetDrawColor( selected and Colors.Black or Colors.Yellow )
                surface.DrawTexturedRect( w / 2 - tw / 2 - iconSize / 2 - iconSpacing / 2, h / 2 - iconSize / 2, iconSize, iconSize )

                -- draw.SimpleText( (_ * 59) .. " RUB", "actay.14", w / 2, h / 2 + hh( 24 ), Colors.TextActive, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                return true
            end
            addDonateButton.DoClick = function( s )
                if donateChance == index then
                    donateChance = 0
                else
                    donateChance = index
                end
                mainPanel:OnChange( fuelToAdd, donateChance )
            end
        end

        addDonateBar.PerformLayout = function( s, w, h )
            for _, btn in ipairs( buttons ) do
                btn:SetWide( (w - ww( 16 ) * (#buttons - 1)) / #buttons )
            end
        end
    end

    return mainPanel
end

local function createActionButton( parent, text, paintFunc, onClick, outlineColor, buttonColor, buttonTextColor )
    outlineColor = outlineColor or Colors.Yellow
    buttonColor = buttonColor or Colors.Yellow
    buttonTextColor = buttonTextColor or Colors.Black
    local actionPanel = vgui.Create( "EditablePanel", parent )
    actionPanel:SetSize( ww( 252 ), parent:GetTall( ) )
    actionPanel.Paint = function( s, w, h )
        drawOutlinedRoundedBox( 64, 0, 0, w, h, Colors.Background, outlineColor )

        if s.endOn then
            local timeLeft = s.endOn - CurTime( )
            local progress = math.Clamp( timeLeft / 3, 0, 0.91 )
            local buttonWide = (w - 16) * (1 - progress)

            local timeLeftText = math.ceil( math.max( 0, timeLeft ) )

            local message = s.statusText or s.resultMessage or ("Осталось " .. timeLeftText .. " сек")
            render.ClearStencil( )
            render.SetStencilEnable( true )

            render.SetStencilWriteMask( 1 )
            render.SetStencilTestMask( 1 )

            render.SetStencilCompareFunction( STENCIL_ALWAYS )
            render.SetStencilPassOperation( STENCIL_REPLACE )
            render.SetStencilReferenceValue( 1 )

            local buttonTall = h - 16
            if buttonWide <= 64 then
                buttonTall = buttonTall - (64 - buttonWide)
            end
            roundedBox( 64, 8, h / 2 - buttonTall / 2, buttonWide, buttonTall, Colors.Yellow )

            // inside
            render.SetStencilCompareFunction( STENCIL_EQUAL )
            draw.SimpleText( message, "actay.24.b", w / 2, h / 2, Color( 0, 0, 0 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

            // outside
            render.SetStencilCompareFunction( STENCIL_NOTEQUAL )
            draw.SimpleText( message, "actay.24.b", w / 2, h / 2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

            render.SetStencilEnable( false )

            if timeLeft + 3 <= 0 then
                s.endOn = nil
                s.resultMessage = nil
            end
            return
        end

        if paintFunc then
            paintFunc( s, w, h )
        end
    end

    local actionButton = vgui.Create( "DButton", actionPanel )
    actionPanel.button = actionButton
    actionButton:Dock( RIGHT )
    actionButton:DockMargin( 0, hh( 12 ), ww( 12 ), hh( 12 ) )
    actionButton:SetWide( ww( 121 ) )
    actionPanel.text = text
    actionButton.Paint = function( s, w, h )
        if actionPanel.endOn then
            return true
        end
        roundedBox( 32, 0, 0, w, h, colorOnDown( s, buttonColor ) )
        draw.SimpleText( actionPanel.text, "actay.18.b", w / 2, h / 2, buttonTextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        return true
    end

    actionButton.DoClick = function( s )
        onClick( s, actionPanel )
    end

    actionPanel.OnMousePressed = function( s, code )
        if code != MOUSE_LEFT or !s.endOn or !s.clickWhileBusy then
            return
        end

        onClick( actionButton, s )
    end

    return actionPanel
end

local function itemOverviewPanel( parent, options )
    local selectedItem = nil
    local icon = nil

    local mainPanel = vgui.Create( "EditablePanel", parent )
    mainPanel:Dock( FILL )
    mainPanel:DockMargin( ww( 32 ), 0, 0, 0 )
    local wrappedDescription = {}

    local function hasPlus( )
        return false
    end

    local function drawStruckValue( before, after, font, x, y, strikeColor, afterColor )
        surface.SetFont( font )
        local bw, th = surface.GetTextSize( before )
        local gap = surface.GetTextSize( " " )

        draw.SimpleText( before, font, x, y, Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        surface.SetDrawColor( strikeColor )
        surface.DrawLine( x, y + th / 2, x + bw, y + th / 2 )

        draw.SimpleText( after, font, x + bw + gap, y, afterColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

        return bw + gap + surface.GetTextSize( after ), th
    end

    mainPanel.Paint = function( s, w, h )
        if !icon or !selectedItem then
            return
        end

        draw.SimpleText( selectedItem.name, "actay.65.b", w / 2, hh( 8 ), Colors.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

        if wrappedDescription then
            for _, line in ipairs( wrappedDescription ) do
                draw.SimpleText( line, "actay.20.b", w / 2, hh( 80 ) + (_ - 1) * hh( 24 ), Colors.TextActive, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
            end
        end

        if options.isRepair then
            return
        end

        if options.isUpgrade then
            surface.SetFont( "actay.30.b" )

            local totalCount = LocalPlayer( ):GetMCraftsUpgradeProcess( selectedItem.item_ref, options.upgradeId or 1 ) or 0
            local tw, th = surface.GetTextSize( totalCount .. " из 100" )
            draw.SimpleText( totalCount .. " из ", "actay.30.b", w / 2 - tw / 2, h / 2 + (s.overviewSize or 0) / 2, Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            surface.SetTextColor( Colors.Yellow )
            surface.DrawText( "100" )

            draw.SimpleText( "Прогресс улучшения", "actay.18", w / 2, h / 2 + (s.overviewSize or 0) / 2 + th + hh( 28 ), Colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        else
            local baseY = h / 2 + (s.overviewSize or 0) / 2 - hh( 34 )

            local chance = MCrafts.GetCraftChance( LocalPlayer( ), selectedItem, options.fuel, options.donateChance )
            local bonus = hasPlus( ) and MCrafts.SHOWN_SUBSCRIPTION_BONUS or 0

            surface.SetFont( "actay.24.b" )
            local label = "Шанс на успех "
            local lw, th = surface.GetTextSize( label )
            local valueWide = surface.GetTextSize( chance .. "%" )
            if bonus > 0 then
                valueWide = valueWide + surface.GetTextSize( (chance - bonus) .. "% " )
            end

            local x = w / 2 - (lw + valueWide) / 2
            draw.SimpleText( label, "actay.24.b", x, baseY, Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            if bonus > 0 then
                drawStruckValue( (chance - bonus) .. "%", chance .. "%", "actay.24.b", x + lw, baseY, Colors.Red, Colors.Yellow )
            else
                draw.SimpleText( chance .. "%", "actay.24.b", x + lw, baseY, Colors.Yellow, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
            end

            local attempts = LocalPlayer( ):GetMCraftsCraftAttempts( selectedItem.uid )
            local needed = MCrafts.GetGuaranteedAttempts( selectedItem.uid )
            draw.SimpleText( "Гарант через " .. math.max( 0, needed - attempts ) .. " попыток", "actay.18", w / 2, baseY + hh( 40 ), Colors.Yellow, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

        end
    end

    local overviewIcon = vgui.Create( "EditablePanel", mainPanel )
    overviewIcon.Paint = function( s, w, h )
        if !icon then
            return
        end
        surface.SetMaterial( icon )
        surface.SetDrawColor( 255, 255, 255 )
        surface.DrawTexturedRect( 0, 0, w, h )
    end
    mainPanel.PerformLayout = function( s, w, h )
        if !w then
            return
        end
        local size = math.min( ww( 608 ) * 0.8, w )
        s.overviewSize = size
        overviewIcon:SetSize( size, size )
        overviewIcon:SetPos( (w - size) / 2, (h - size) / 2 - hh( 34 ) )
    end

    mainPanel.SetItem = function( s, item )
        selectedItem = item

        icon = item.icon
        wrappedDescription = string.Wrap( "actay.20.b", item.description, s:GetWide( ) - ww( 16 ) * 2 )
    end

    local actionsPanel = vgui.Create( "EditablePanel", mainPanel )
    actionsPanel:Dock( BOTTOM )
    actionsPanel:DockMargin( 0, 0, 0, hh( 24 ) )
    actionsPanel:SetTall( hh( 66 ) )

    if options.isUpgrade then
        local upgradeEndOn = false
        local function paintUpgrade( x )
            return function( s, w, h )
                local upgrade = selectedItem and (selectedItem.upgrades or {})[options.upgradeId or 1]
                if !upgrade then
                    return
                end

                local price = upgrade.costs.rub * x
                draw.SimpleText( price, "actay.24.b", ww( 30 ), h / 2, Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                surface.SetTextColor( Colors.Yellow )
                surface.DrawText( "  ₽" )
            end
        end

        local function onClick( x )
            return function( self, actionPanel )
                if actionPanel.endOn or (upgradeEndOn and upgradeEndOn > CurTime( )) then
                    return
                end

                local upgradeId = options.upgradeId
                if !upgradeId or !selectedItem or !selectedItem.upgrades or !selectedItem.upgrades[upgradeId] then
                    ui.Message( "Крафты", "Этот предмет не подлежит улучшению!" )
                    return
                end

                local totalCount = LocalPlayer( ):GetMCraftsUpgradeProcess( selectedItem.item_ref, upgradeId ) or 0
                if totalCount >= 100 then
                    ui.Message( "Крафты", "Этот предмет уже полностью улучшен!" )
                    return
                end

                if totalCount + x > 100 then
                    ui.Message( "Крафты", "Вы не можете улучшить предмет на большее количество!" )
                    return
                end

                local price = selectedItem.upgrades[upgradeId].costs.rub * x
                if !IGS.CanAfford( LocalPlayer( ), price ) then
                    ui.Message( "Крафты", "У вас недостаточно донат-валюты!" )
                    return
                end

                net.Start( "mcrafts" )
                net.WriteUInt( 4, 4 )
                net.WriteString( selectedItem.item_ref )
                net.WriteUInt( upgradeId, 4 )
                net.WriteBool( x == 10 and true or false )
                net.SendToServer( )

                actionPanel.endOn = CurTime( ) + 3
                upgradeEndOn = actionPanel.endOn
                timer.Simple( 3, function( )
                    if !IsValid( actionPanel ) then
                        return
                    end
                    actionPanel.resultMessage = "Улучшено!"
                end )
            end
        end

        local upgrade1 = createActionButton( actionsPanel, "Улучшить", paintUpgrade( 1 ), onClick( 1 ) )
        local upgrade10 = createActionButton( actionsPanel, "Улучшить 10", paintUpgrade( 10 ), onClick( 10 ) )

        local spacing = ww( 20 )
        actionsPanel.PerformLayout = function( s, w, h )
            upgrade1:SetWide( ww( 252 ) )
            upgrade10:SetWide( ww( 252 ) )

            upgrade1:SetPos( w / 2 - upgrade1:GetWide( ) - spacing / 2, 0 )
            upgrade10:SetPos( w / 2 + spacing / 2, 0 )
        end
    elseif options.isRepair then
        local repairIconSize = ww( 18 )
        local repairIconSpacing = ww( 8 )

        local repairButton = createActionButton( actionsPanel, "Починить", function( s, w, h )
            if !selectedItem then
                return
            end

            local boxSizeWide = ww( 76 )
            drawOutlinedRoundedBox( 32, ww( 14 ), h - ww( 14 ) - hh( 38 ), boxSizeWide, hh( 38 ), Colors.BackgroundLight, Colors.OutlinePrimary )

            surface.SetMaterial( Materials.Repair )
            surface.SetDrawColor( Colors.TextActive )
            surface.DrawTexturedRect( ww( 14 ) + repairIconSpacing, h - ww( 14 ) - hh( 38 ) / 2 - repairIconSize / 2, repairIconSize, repairIconSize )

            local centerX = boxSizeWide + ww( 14 ) - (boxSizeWide - (repairIconSize + repairIconSpacing)) / 2
            draw.SimpleText( selectedItem.durability .. "%", "actay.16", centerX, h - ww( 14 ) - hh( 38 ) / 2, Colors.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end, function( self, actionPanel )
            if !selectedItem or !selectedItem.item_ref then
                ui.Message( "Крафты", "Сначала выберите предмет!" )
                return
            end
            if selectedItem.durability != 0 then
                ui.Message( "Крафты", "Этот предмет не нуждается в починке!" )
                return
            end

            local dmenu = DermaMenu( )
            dmenu:AddOption( "Починить за " .. selectedItem.costs.repair_rub .. " донат-валюты", function( )
                local price = selectedItem.costs.repair_rub
                if !IGS.CanAfford( LocalPlayer( ), price ) then
                    ui.Message( "Крафты", "У вас недостаточно донат-валюты!" )
                    return
                end

                net.Start( "mcrafts" )
                net.WriteUInt( 3, 4 )
                net.WriteString( selectedItem.item_ref )
                net.WriteBool( true )
                net.SendToServer( )
            end ):SetIcon( "icon16/coins.png" )

            dmenu:AddOption( "Починить за " .. selectedItem.costs.repair_game .. " игровой валюты", function( )
                local price = selectedItem.costs.repair_game
                if !LocalPlayer( ):CanAfford( price ) then
                    ui.Message( "Крафты", "У вас недостаточно денег!" )
                    return
                end

                net.Start( "mcrafts" )
                net.WriteUInt( 3, 4 )
                net.WriteString( selectedItem.item_ref )
                net.WriteBool( false )
                net.SendToServer( )
            end ):SetIcon( "icon16/money.png" )
            dmenu:Open( )
        end, Colors.OutlinePrimary, Colors.Primary, Colors.White )

        local equipButton = createActionButton( actionsPanel, "Надеть", nil, function( self, actionPanel )
            if !selectedItem or !selectedItem.item_ref then
                ui.Message( "Крафты", "Сначала выберите предмет!" )
                return
            end
            if selectedItem.durability == 0 and !LocalPlayer( ):GetMCraftsEquiped( selectedItem.target ) then
                ui.Message( "Крафты", "Предмет сломан, сначала почините его!" )
                return
            end

            net.Start( "mcrafts.giveprocess" )
            net.WriteUInt( selectedItem.type, 8 )
            net.WriteString( selectedItem.item_ref )
            net.SendToServer( )
        end )

        -- рамка нужна починке под плашку прочности, здесь она пустая: оставляем одну кнопку
        equipButton.Paint = function( ) end
        equipButton.button:Dock( FILL )
        equipButton.button:DockMargin( 0, hh( 12 ), 0, hh( 12 ) )

        local actionsSpacing = ww( 20 )
        local repairWide, equipWide = ww( 252 ), ww( 168 )

        -- надевается отдельно только аксессуар (маска, плащ, броня), остальное живёт в своих меню
        actionsPanel.Think = function( s )
            local accessory = (selectedItem ~= nil) and (selectedItem.type == MCRAFTS_TYPES_ACCESSORY)

            if accessory then
                equipButton.text = LocalPlayer( ):GetMCraftsEquiped( selectedItem.target ) and "Снять" or "Надеть"
            end

            if equipButton:IsVisible( ) ~= accessory then
                equipButton:SetVisible( accessory )
                s:InvalidateLayout( )
            end
        end

        actionsPanel.PerformLayout = function( s, w, h )
            repairButton:SetWide( repairWide )
            equipButton:SetWide( equipWide )

            if !equipButton:IsVisible( ) then
                repairButton:SetPos( w / 2 - repairWide / 2, 0 )
                return
            end

            local total = repairWide + equipWide + actionsSpacing
            repairButton:SetPos( w / 2 - total / 2, 0 )
            equipButton:SetPos( w / 2 - total / 2 + repairWide + actionsSpacing, 0 )
        end
    else
        local autoCraft = false
        local autoAttempts = 0
        local autoSpent = 0
        local autoTicket = 0
        local autoButton, craftButton

        actionsPanel:SetTall( hh( 94 ) )
        actionsPanel.Paint = function( s, w, h )
            local hint = freeCraftHint( selectedItem, options )
            if hint then
                draw.SimpleText( hint, "actay.14", w / 2, hh( 14 ), Colors.TextActive, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
        end

        local function busy( )
            return (IsValid( craftButton ) and craftButton.endOn) or (IsValid( autoButton ) and autoButton.endOn)
        end

        local function stopAuto( )
            autoCraft = false
            if IsValid( autoButton ) then
                autoButton.text = "Автокрафт"
                autoButton.statusText = autoButton.endOn and "Остановлено" or nil
            end
        end

        local function craftPrice( )
            if !selectedItem or isFreeCraft( selectedItem, options ) then
                return 0
            end

            local price = selectedItem.costs.rub
            if hasPlus( ) then
                price = math.Round( price / 100 * 85 )
            end
            if (options.donateChance or 0) > 0 then
                price = price + options.donateChance * 59
            end

            return price
        end

        local function craftPriceBase( )
            if !selectedItem or isFreeCraft( selectedItem, options ) then
                return 0
            end

            return selectedItem.costs.rub + (options.donateChance or 0) * 59
        end

        local function craftProblem( )
            if !selectedItem or !selectedItem.uid then
                return "Сначала выберите предмет!"
            end
            if LocalPlayer( ):GetLuckyFuel( ) < options.fuel then
                return "У вас недостаточно топлива удачи!"
            end
            if selectedItem.recipe and !LocalPlayer( ):CanCraftWithoutRecipe( ) and !LocalPlayer( ):HasMCraftsRecipe( selectedItem.uid ) then
                return "У вас нет рецепта на этот крафт!"
            end
            if LocalPlayer( ):IGSFunds( ) < craftPrice( ) then
                return "У вас недостаточно донат-валюты!"
            end
        end

        local function sendCraft( actionPanel )
            local problem = craftProblem( )
            if problem then
                return problem
            end

            autoSpent = autoSpent + craftPrice( )
            actionPanel.endOn = CurTime( ) + 3
            actionPanel.resultMessage = nil
            craftResultPanel = actionPanel

            net.Start( "mcrafts" )
            net.WriteUInt( 0, 4 )
            net.WriteString( selectedItem.uid )
            net.WriteUInt( options.fuel, 3 )
            net.WriteUInt( options.donateChance, 2 )
            net.SendToServer( )

            autoTicket = autoTicket + 1
            local ticket = autoTicket
            timer.Simple( 12, function( )
                if !autoCraft or ticket != autoTicket then
                    return
                end

                stopAuto( )
            end )
        end

        craftButton = createActionButton( actionsPanel, "Скрафтить", function( s, w, h )
            if !selectedItem then
                return
            end
            if isFreeCraft( selectedItem, options ) then
                draw.SimpleText( "Бесплатно", "actay.24.b", ww( 30 ), h / 2, Colors.Green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                return
            end

            local price = craftPrice( )
            local base = craftPriceBase( )

            if base != price then
                surface.SetFont( "actay.24.b" )
                local _, th = surface.GetTextSize( tostring( base ) )
                local wide = drawStruckValue( tostring( base ), tostring( price ), "actay.24.b", ww( 30 ), h / 2 - th / 2, Colors.Red, Colors.White )

                draw.SimpleText( " ₽", "actay.24.b", ww( 30 ) + wide, h / 2 - th / 2, Colors.Yellow, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
                return
            end

            draw.SimpleText( price, "actay.24.b", ww( 30 ), h / 2, Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

            surface.SetTextColor( Colors.Yellow )
            surface.DrawText( "  ₽" )
        end, function( self, actionPanel )
            if busy( ) or autoCraft then
                return
            end

            local problem = sendCraft( actionPanel )
            if problem then
                ui.Message( "Крафты", problem )
            end
        end )

        autoButton = createActionButton( actionsPanel, "Автокрафт", function( s, w, h )
            if autoCraft then
                draw.SimpleText( "Попытка " .. autoAttempts, "actay.18.b", ww( 30 ), h / 2 - hh( 11 ), Colors.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                draw.SimpleText( "потрачено " .. autoSpent .. " ₽", "actay.14", ww( 30 ), h / 2 + hh( 11 ), Colors.Yellow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                return
            end

            draw.SimpleText( "Крафт до успеха", "actay.16", ww( 30 ), h / 2, Colors.TextActive, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end, function( self, actionPanel )
            if autoCraft then
                stopAuto( )
                return
            end
            if busy( ) then
                return
            end

            autoAttempts = 0
            autoSpent = 0

            local problem = sendCraft( actionPanel )
            if problem then
                ui.Message( "Крафты", problem )
                return
            end

            autoAttempts = 1
            autoCraft = true
            actionPanel.text = "Остановить"
            actionPanel.statusText = "Остановить"
        end, Colors.OutlinePrimary, Colors.Primary, Colors.White )

        autoButton.clickWhileBusy = true
        autoButton:SetMouseInputEnabled( true )

        autoButton.OnCraftResult = function( s, success )
            s.statusText = nil
            if !autoCraft then
                return
            end
            if success then
                stopAuto( )
                return
            end

            timer.Simple( 0.3, function( )
                if !IsValid( s ) or !autoCraft then
                    return
                end

                s.statusText = "Остановить"
            end )

            timer.Simple( 1.5, function( )
                if !IsValid( s ) or !autoCraft then
                    return
                end

                local problem = sendCraft( s )
                if problem then
                    stopAuto( )
                    ui.Message( "Крафты", problem )
                    return
                end

                autoAttempts = autoAttempts + 1
            end )
        end

        local selectItem = mainPanel.SetItem
        mainPanel.SetItem = function( s, item )
            autoAttempts = 0
            autoSpent = 0
            stopAuto( )

            selectItem( s, item )
        end

        mainPanel.autoButton = autoButton

        actionsPanel.PerformLayout = function( s, w, h )
            local craftWide = math.min( ww( 288 ), w * 0.45 )
            craftButton:SetSize( craftWide, hh( 66 ) )
            craftButton:SetPos( w / 2 - craftWide / 2, h - craftButton:GetTall( ) )
        end
    end

    return mainPanel
end

local function openCraftingMenu( items, parent )
    MCrafts.SortByRarity( items )

    local leftSide = vgui.Create( "EditablePanel", parent )
    leftSide:Dock( LEFT )
    leftSide:SetWide( ww( 512 ) )

    local scroll = itemsScroll( leftSide )
    scroll:Dock( FILL )

    local searchBar = createFiltersBar( leftSide )
    searchBar:Dock( TOP )
    searchBar:DockMargin( 0, 0, ww( 22 ), hh( 32 ) )

    local overviewOptions = { fuel = 0, donateChance = 0 }
    local overview = itemOverviewPanel( parent, overviewOptions )
    overview:SetWide( ww( 640 ) )
    overview:Dock( LEFT )

    local craftInfo = craftInfoPanel( parent, {} )
    craftInfo:Dock( FILL )
    craftInfo.OnChange = function( s, fuel, donateChance )
        overviewOptions.fuel = fuel
        overviewOptions.donateChance = donateChance
    end

    if IsValid( overview.autoButton ) then
        local auto = overview.autoButton
        auto:SetParent( craftInfo )
        auto:Dock( BOTTOM )
        auto:DockMargin( 0, hh( 48 ), 0, hh( 24 ) )
        auto:SetTall( hh( 72 ) )
    end

    local selectedItemButton
    local function createItems( items )
        scroll:Reset( )
        if !IsValid( selectedItemButton ) then
            selectedItemButton = nil
        end

        for k, v in ipairs( items ) do
            local row = vgui.Create( "EditablePanel" )
            row:Dock( TOP )
            row:SetTall( hh( 84 ) )
            if k != 1 then
                row:DockMargin( 0, hh( 8 ), 0, 0 )
            end
            scroll:AddItem( row )

            local itemRow = createItemRow( v, row, {
                showCrafted = true
            } )
            itemRow.DoClick = function( s )
                if IsValid( selectedItemButton ) then
                    selectedItemButton.selected = nil
                end
                s.selected = true
                selectedItemButton = s

                overview:SetItem( v )
            end
            itemRow:Dock( LEFT )
            itemRow:SetWide( ww( 490 ) )
            if !selectedItemButton then
                itemRow:DoClick( )
            end
        end
    end
    createItems( items )

    searchBar.OnChanged = function( s, text, rarities )
        createItems( s:FilterItems( items ) )
    end
end

local function openInventoryMenu( parent )
    local leftSide = vgui.Create( "EditablePanel", parent )
    leftSide:Dock( LEFT )
    leftSide:SetWide( ww( 1056 ) )

    local searchBar = createFiltersBar( leftSide )
    searchBar:Dock( TOP )
    searchBar:DockMargin( 0, 0, ww( 22 ), hh( 32 ) )

    local scrollPanel = itemsScroll( leftSide )
    scrollPanel:Dock( FILL )

    local itemsList = vgui.Create( "DIconLayout", scrollPanel )
    scrollPanel:AddItem( itemsList )
    itemsList:Dock( FILL )
    local spacing = ww( 19 )
    itemsList:SetSpaceY( spacing )
    itemsList:SetSpaceX( spacing )

    local overviewOptions = { isRepair = true }
    local overview = itemOverviewPanel( parent, overviewOptions )
    overview:SetWide( ww( 640 ) )
    overview:Dock( LEFT )

    local selectedItem

    local repairIconSize = ww( 18 )
    local repairIconSpacing = ww( 8 )

    local inventory = {}
    for _, item in pairs( LocalPlayer( ):GetMCraftsInventory( ) or {} ) do
        inventory[#inventory + 1] = item
    end
    MCrafts.SortByRarity( inventory )

    local function createItems( items )
        itemsList:Clear( )
        for _, item in ipairs( items ) do
            local rarityInfo = Rarities[MCrafts.GetRarity( item )]
            local inventoryItem = itemsList:Add( "DButton" )
            local size = ww( 332 )
            inventoryItem:SetSize( size, size )

            inventoryItem.Paint = function( s, w, h )
                if selectedItem == item then
                    drawOutlinedRoundedBox( 16, 0, 0, w, h, Colors.Background, Colors.OutlinePrimary )
                else
                    roundedBox( 16, 0, 0, w, h, Colors.Background )
                end

                surface.SetMaterial( item.icon )
                surface.SetDrawColor( Colors.White )
                surface.DrawTexturedRect( ww( 16 ), ww( 16 ), w - ww( 32 ), h - ww( 32 ) )

                local spacing = ww( 24 )
                draw.SimpleText( item.name, "actay.26.b", spacing, spacing - 8, rarityInfo.clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
                draw.SimpleText( rarityInfo.name, "actay.18", spacing, spacing + hh( 24 ), rarityInfo.clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

                // durability on bottom-left corner
                local boxSizeWide = ww( 73 )
                drawOutlinedRoundedBox( 16, ww( 24 ), h - ww( 24 ) - hh( 38 ), boxSizeWide, hh( 38 ), Colors.BackgroundLight, Colors.OutlinePrimary )

                surface.SetMaterial( Materials.Repair )
                surface.SetDrawColor( Colors.TextActive )
                surface.DrawTexturedRect( ww( 24 ) + repairIconSpacing, h - ww( 24 ) - hh( 38 ) / 2 - repairIconSize / 2, repairIconSize, repairIconSize )

                local centerX = boxSizeWide + ww( 24 ) - (boxSizeWide - (repairIconSize + repairIconSpacing)) / 2
                draw.SimpleText( item.durability .. "%", "actay.16", centerX, h - ww( 24 ) - hh( 38 ) / 2, Colors.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                return true
            end
            inventoryItem.DoClick = function( s )
                selectedItem = item
                overview:SetItem( item )
            end

            if item.type == MCRAFTS_TYPES_GUN then
                local toggleItemButton = vgui.Create( "DButton", inventoryItem )
                toggleItemButton:SetSize( ww( 60 ), ww( 38 ) )
                toggleItemButton.active = item.active
                toggleItemButton.DoClick = function( s )
                    s.active = !s.active

                    net.Start( "mcrafts" )
                    net.WriteUInt( 2, 4 )
                    net.WriteString( item.item_ref )
                    net.WriteBool( s.active )
                    net.SendToServer( )
                end
                toggleItemButton.color = item.active and Colors.Green:Copy( ) or Colors.Primary:Copy( )
                toggleItemButton.Paint = function( s, w, h )
                    drawOutlinedRoundedBox( 32, 0, 0, w, h, Colors.BackgroundLight, Colors.OutlinePrimary )

                    draw.NoTexture( )

                    local circleX = s.active and w - h / 2 or h / 2
                    if s.circleX == nil then
                        s.circleX = circleX
                    end

                    local dt = FrameTime( )
                    s.circleX, s.velocity = SpringLerp( s.circleX, circleX, s.velocity or 0, 150, 10, dt )

                    if !s.circle or math.abs( s.velocity ) > 0.05 then
                        s.circle = createPolyCircle( s.circleX, h / 2, h / 2 - ww( 8 ), 360 )
                    end

                    s.color = toggleItemButton.color:Lerp( s.active and Colors.Green or Colors.Primary, 0.1 )
                    surface.SetDrawColor( s.color )
                    surface.DrawPoly( s.circle )

                    return true
                end
                inventoryItem.PerformLayout = function( s, w, h )
                    toggleItemButton:SetPos( w - toggleItemButton:GetWide( ) - ww( 24 ), h - toggleItemButton:GetTall( ) - ww( 24 ) )
                end
            end

            if !selectedItem then
                inventoryItem:DoClick( )
            end
        end
    end

    createItems( inventory )

    searchBar.OnChanged = function( s, query, rarities )
        selectedItem = nil
        createItems( s:FilterItems( inventory ) )
    end
end

local NavigationButtons = {
    {
        GroupDock = LEFT,
        Elements = {
            {
                Icon = Materials.Close,
                IconSize = ww( 14 ),
                IconColor = Colors.TextActive,
                Selectable = false,
                OnClick = function( _, frame )
                    frame:Remove( )
                end
            }, {
                Icon = Materials.Inventory,
                IconSize = ww( 18 ),
                OnClick = function( parent )
                    openInventoryMenu( parent )
                end
            }
        }
    }, {
        GroupDock = LEFT,
        Margin = ww( 24 ),
        Elements = {
            {
                Text = "Оружие",
                Icon = ImgurImage( "Py0AhnF.png" ),
                IconSize = ww( 15 ),
                forceOpen = true,
                OnClick = function( parent )
                    local content = {}
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_GUN ) )
                    openCraftingMenu( content, parent )
                end
            }, {
                Text = "Эффекты",
                Icon = ImgurImage( "kBlZv49.png" ),
                IconSize = ww( 15 ),
                OnClick = function( parent )
                    local content = {}
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_ACCESSORY ) )
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_EFFECT ) )
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_ZONE ) )
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_HEAD ) )
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_AURA ) )
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_TRAIL ) )

                    openCraftingMenu( content, parent )
                end
            }, {
                Text = "Скины",
                Icon = ImgurImage( "5nBHUlo.png" ),
                IconSize = ww( 15 ),
                OnClick = function( parent )
                    local content = {}
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_OTHER ) )
                    openCraftingMenu( content, parent )
                end
            }, {
                Text = "Профессии",
                Icon = ImgurImage( "DIX1sAX.png" ),
                IconSize = ww( 15 ),
                OnClick = function( parent )
                    local content = {}
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_JOB ) )
                    openCraftingMenu( content, parent )
                end
            }, {
                Text = "Питомцы",
                Icon = ImgurImage( "DngTXRJ.png" ),
                IconSize = ww( 15 ),
                OnClick = function( parent )
                    local content = {}
                    table.Add( content, MCrafts.GetList( MCRAFTS_TYPES_PET ) )
                    openCraftingMenu( content, parent )
                end
            }
        }
    }, {
        GroupDock = RIGHT,
        Elements = {
            {
                Icon = Materials.Fuel,
                IconSize = ww( 18 ),
                IconColor = Colors.Blue,
                TextColor = Colors.White,
                Selectable = false,
                Text = function( )
                    return LocalPlayer( ):GetLuckyFuel( )
                end
            }
        }
    }, {
        GroupDock = RIGHT,
        Margin = ww( 24 ),
        Elements = {
            {
                Class = "EditablePanel",
                Margin = ww( 14 ),
                Selectable = false,
                Text = function( )
                    return LocalPlayer( ):IGSFunds( ) .. " ₽"
                end,
                CreatePanel = function( self, parent )
                    local panel = vgui.Create( "EditablePanel", parent )
                    panel.Paint = function( s, w, h )
                        draw.SimpleText( self.Text( ), "actay.21.b", w / 2, h / 2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                    end
                    return panel
                end,
                CalculateWide = function( self )
                    return surface.GetTextSize( self.Text( ) ) + ww( 14 ) * 2
                end
            }, {
                Text = "Пополнить",
                ButtonColor = Colors.Green,
                TextColor = Colors.Black,
                Selectable = false,
                OnClick = function( _, frame )
                    frame:Remove( )
                    IGS.ShowUI( )
                end
            }
        }
    }
}

function MCrafts.ShowMenu( )
    hook.Run( "MCraftsOpened" )

    requestFreeCraftState( )

    if IsValid( asjhufg312h2iy4g4buigkjrnhureyi ) then
        asjhufg312h2iy4g4buigkjrnhureyi:Remove( )
    end
    local frame = vgui.Create( "EditablePanel" )
    debugPanel( frame )
    asjhufg312h2iy4g4buigkjrnhureyi = frame
    frame:SetSize( ScrW( ), ScrH( ) )
    frame:Center( )
    frame:MakePopup( )
    frame:DockPadding( ww( 96 ), hh( 48 ), ww( 96 ), hh( 48 ) )
    frame.Think = function( s )
        if !input.IsKeyDown( KEY_ESCAPE ) then
            return
        end

        s:Remove( )
        timer.Simple( 0, function( )
            if IsValid( escapeVGUI ) then
                closeESC( )
            end
        end )
    end

    frame.Paint = function( s, w, h )
        paint.startPanel( s )
        paint.rects.drawRect( 0, 0, w, h, Colors.White, paint.blur.getBlurMaterial( ) )
        paint.endPanel( )

        RNDX.Draw( 0, 0, 0, w, h, Colors.Back )
        RNDX.DrawMaterial( 0, 0, 0, w, h, Color( 255, 255, 255, 5 ), Materials.Back )
    end

    local navBar = vgui.Create( "EditablePanel", frame )
    navBar:SetTall( hh( 66 ) )
    navBar:Dock( TOP )

    local padding = ww( 14 )
    -- navBar:DockPadding( padding, padding, padding, padding )

    local mainWindow = vgui.Create( "EditablePanel", frame )
    mainWindow:Dock( FILL )
    mainWindow:DockMargin( 0, hh( 48 ), 0, 0 )

    local spacingByType = { Icon = ww( 14 ), Button = ww( 10 ) }

    local selectedButton = nil
    local iconTextSpacing = ww( 10 )
    local navigationButtonFont = "actay.16.b"
    for _, groupInfo in pairs( NavigationButtons ) do
        local group = vgui.Create( "EditablePanel", navBar )
        group:Dock( groupInfo.GroupDock or LEFT )
        group:DockPadding( padding, padding, padding, padding )
        group.Paint = function( s, w, h )
            drawOutlinedRoundedBox( 128, 0, 0, w, h, Colors.Background, Colors.OutlinePrimary )
        end

        if groupInfo.Margin then
            if groupInfo.GroupDock == LEFT then
                group:DockMargin( groupInfo.Margin, 0, 0, 0 )
            else
                group:DockMargin( 0, 0, groupInfo.Margin, 0 )
            end
        end

        local groupWide = padding * 2
        surface.SetFont( navigationButtonFont )
        local totalElements = #groupInfo.Elements
        for i, buttonInfo in pairs( groupInfo.Elements ) do
            local buttonWide = 0
            if buttonInfo.CalculateWide then
                buttonWide = buttonWide + buttonInfo:CalculateWide( )
            elseif !buttonInfo.Text then
                buttonWide = ww( 38 )
            else
                buttonWide = buttonWide + padding * 2
                if buttonInfo.Icon then
                    buttonWide = buttonWide + buttonInfo.IconSize + iconTextSpacing
                end

                local text = isfunction( buttonInfo.Text ) and buttonInfo.Text( ) or buttonInfo.Text
                local textSize = surface.GetTextSize( text )
                buttonWide = buttonWide + textSize
            end

            groupWide = groupWide + buttonWide
            buttonInfo._calculatedWide = buttonWide

            if i != totalElements then
                buttonInfo._calculatedMargin = buttonInfo.Margin or spacingByType[buttonInfo.Text and "Button" or "Icon"]
                groupWide = groupWide + buttonInfo._calculatedMargin
            end
        end

        group:SetWide( groupWide )

        for i, buttonInfo in pairs( groupInfo.Elements ) do
            if buttonInfo.CreatePanel then
                local panel = buttonInfo:CreatePanel( group )
                panel:Dock( LEFT )
                panel:SetWide( buttonInfo._calculatedWide or ww( 38 ) )
                if buttonInfo._calculatedMargin then
                    panel:DockMargin( 0, 0, buttonInfo._calculatedMargin, 0 )
                end
                continue
            end

            local button = vgui.Create( "DButton", group )
            button:Dock( LEFT )
            button:SetWide( buttonInfo._calculatedWide or ww( 38 ) )
            button:SetText( "" )
            if buttonInfo._calculatedMargin then
                button:DockMargin( 0, 0, buttonInfo._calculatedMargin, 0 )
            end
            local iconSize = buttonInfo.IconSize
            button.Paint = function( s, w, h )
                if buttonInfo.ButtonColor then
                    roundedBox( 64, 0, 0, w, h, colorOnDown( s, buttonInfo.ButtonColor ) )
                elseif selectedButton == s then
                    drawOutlinedRoundedBox( 64, 0, 0, w, h, Colors.Selected, Colors.OutlineSelected )
                elseif s:IsHovered( ) then
                    roundedBox( 64, 0, 0, w, h, colorOnDown( s, Colors.Hover ) )
                end

                local target = selectedButton == s and Colors.OutlineSelected
                    or s:IsHovered( ) and Colors.TextActive
                    or Colors.Text
                s.clr = s.clr and s.clr:Lerp( target, FrameTime( ) * 8 ) or target

                if buttonInfo.Text then
                    local text = isfunction( buttonInfo.Text ) and buttonInfo.Text( ) or buttonInfo.Text
                    local x
                    if iconSize then
                        x = h / 2 + iconSize / 2 + iconTextSpacing
                    else
                        x = w / 2
                    end
                    draw.SimpleText( text, navigationButtonFont, x, h / 2, buttonInfo.TextColor or s.clr, iconSize and TEXT_ALIGN_LEFT or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                if buttonInfo.Icon then
                    surface.SetMaterial( buttonInfo.Icon )
                    surface.SetDrawColor( buttonInfo.IconColor or s.clr )
                    surface.DrawTexturedRect( h / 2 - iconSize / 2, h / 2 - iconSize / 2, iconSize, iconSize )
                end
            end
            button.DoClick = function( s )
                if !buttonInfo.OnClick then
                    return
                end
                if buttonInfo.Selectable != false then
                    selectedButton = s
                end
                if buttonInfo.OnClick then
                    mainWindow:Clear( )
                    buttonInfo.OnClick( mainWindow, frame )
                end
            end
            if !selectedButton and buttonInfo.forceOpen then
                local ok, err = pcall( button.DoClick, button )
                if !ok then
                    ErrorNoHaltWithStack( err )
                end
            end
        end
    end

    local donateMultiplierPanel = vgui.Create( "EditablePanel", navBar )
    donateMultiplierPanel:Dock( RIGHT )
    donateMultiplierPanel:DockMargin( 0, ww( 11 ), ww( 22 ), ww( 11 ) )
    donateMultiplierPanel:SetWide( ww( 44 ) )
    donateMultiplierPanel.Paint = function( s, w, h )
        s.angle = s.angle or 0
        local angle = s.angle
        local m = Matrix( )

        local x, y = s:LocalToScreen( w / 2, h / 2 )
        local center = Vector( x, y, 0 )

        m:Translate( center )
        m:Rotate( Angle( 0, angle, 0 ) )
        m:Translate( -center )

        s.angle = angle + FrameTime( ) * 25
        if s.angle >= 360 then
            s.angle = s.angle - 360
        end

        render.PushFilterMag( TEXFILTER.ANISOTROPIC )
        render.PushFilterMin( TEXFILTER.ANISOTROPIC )

        cam.PushModelMatrix( m )
        surface.SetDrawColor( 255, 255, 255 )
        surface.SetMaterial( Materials.Bonus )
        surface.DrawTexturedRect( 0, 0, w, h )
        cam.PopModelMatrix( )

        render.PopFilterMag( )
        render.PopFilterMin( )

        draw.SimpleText( "X2", "actay.21.b", w / 2, h / 2, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
end

