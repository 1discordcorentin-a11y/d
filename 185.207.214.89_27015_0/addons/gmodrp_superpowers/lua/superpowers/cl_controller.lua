-- oink.industries
-- lua source: addons/gmodrp_superpowers/lua/superpowers/cl_controller.lua
CreateClientConVar( 'superpowers_wh_color_r', '255', true, false, '', 0, 255 )
CreateClientConVar( 'superpowers_wh_color_g', '255', true, false, '', 0, 255 )
CreateClientConVar( 'superpowers_wh_color_b', '255', true, false, '', 0, 255 )

local BIND_KEYS = {
  B = KEY_B,
  N = KEY_N,
  L = KEY_L,
  K = KEY_K,
  O = KEY_O,
  H = KEY_H,
  ALT = KEY_LALT
}

local MENU_KEY = CreateClientConVar( 'superpowers_bind_key', KEY_N, true, false )
local MENU_BIND_KEY = MENU_KEY:GetInt()

local WALLHACK_DISTANCE = CreateClientConVar( 'superpowers_wh_distance', '800', true, false, '', 500, 1200 )
local WALLHACK_SIZE = CreateClientConVar( 'superpowers_wh_size', '16', true, false, '', 16, 128 )
local WALLHACK_ROUND = CreateClientConVar( 'superpowers_wh_round', '128', true, false, '', 0, 128 )

local WALLHACK_NAMES = CreateClientConVar( 'superpowers_wh_names', '1', true, false, '', 0, 1 )
local WALLHACK_WEAPONS = CreateClientConVar( 'superpowers_wh_weapons', '1', true, false, '', 0, 1 )
local WALLHACK_HEALTH = CreateClientConVar( 'superpowers_wh_health', '1', true, false, '', 0, 1 )
local WALLHACK_ARMOR = CreateClientConVar( 'superpowers_wh_armor', '1', true, false, '', 0, 1 )

local COLOR_BASE = Color( 22, 22, 22 )
local COLOR_HOVER = Color( 35, 35, 35 )

local COLOR_ENABLED = Color( 127, 255, 159 )
local COLOR_DISABLED = Color( 192, 60, 60 )

local COLOR_TEXT =  Color( 220, 220, 220 )
local COLOR_BUTTON = Color( 200, 200, 200 )

local MAT_SETTINGS = WebMaterial( 'superpowers/settings.png', 'smooth noclamp' )
local MAT_CLOSE = WebMaterial( 'superpowers/close.png', 'smooth noclamp' )

local function scale( ps )
  return ( ps / 1920 ) * ScrW()
end

surface.CreateFont( 'superpowers.text', { font = 'Actay Light', size = scale( 18 ), weight = 400, extended = true, antialias = true } )
surface.CreateFont( 'superpowers.title', { font = 'Actay Wide Bd', size = scale( 32 ), weight = 400, extended = true, antialias = true } )

local function GetProductsKey( products )
  if not products then return '' end
  local t = {}
  for k, v in pairs( products ) do
    t[#t + 1] = tostring( k ) .. ':' .. tostring( v )
  end
  table.sort( t )
  return table.concat( t, '|' )
end

local function createFrame()
  if IsValid( SuperPowers.Frame ) then
    return
  end

  local client = LocalPlayer()
  local products = client:GetNetVar( 'mb_products' ) or {}
  SuperPowers.LastProductsKey = GetProductsKey( products )

  local all = {}
  for id, info in pairs( SuperPowers.All ) do
    if products[string.format( 'superpowers_%s', id )] ~= nil then
      all[id] = info
    end
  end

  local count = table.Count( all )

  local sw = ScrW()
  local sh = ScrH()

  local bh = scale( 48 )
  local bm = scale( 4 )

  local lw = scale( 350 )
  local lh = ( count * bh ) + ( count * bm )

  local p = scale( 128 )

  local fr do
    fr = vgui.Create( 'EditablePanel' )
    fr:SetSize( sw, sh )
    fr:SetPos( 0, 0 )
    fr:MakePopup()
    fr:SetKeyboardInputEnabled( false )

    fr:SetAlpha( 0 )
    fr:SetVisible( false )

    fr.OnMousePressed = function( s, m )
      if m == MOUSE_LEFT then
        s:AlphaTo( 0, 0.2, 0, function()
          s:SetVisible( false )
        end )
      end
    end

    fr.Paint = function( _, w, h )
      if count > 0 then
        return
      end

      local font = 'superpowers.text'
      local text = 'У вас нет суперсил, для покупки перейдите в нашего Telegram-бота'

      surface.SetFont( font )
      local tw, th = surface.GetTextSize( text )
      tw = tw + ( bm * 6 )
      th = th + ( bm * 6 )

      local x = w / 2 - ( tw / 2 )
      local y = ( h / 2 ) + ( p * 2 ) - ( th / 2 )

      surface.SetDrawColor( COLOR_BASE )
      surface.DrawRect( x, y, tw, th )

      x = x + ( tw / 2 )
      y = y + ( th / 2 )

      draw.SimpleText( text, font, x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    SuperPowers.Frame = fr
  end

  local list do
    list = fr:Add( 'EditablePanel' )
    list:SetSize( lw, lh )
    list:SetPos( ( sw / 2 ) - ( lw / 2 ), sh - lh - p )
  end

  for id, info in pairs( all ) do
    local btn = list:Add( 'DButton' )
    btn:SetText( '' )
    btn:SetTall( bh )
    btn:Dock( BOTTOM )
    btn:DockMargin( 0, bm, 0, 0 )

    btn.Paint = function( s, w, h )
      surface.SetDrawColor( s:IsHovered() and COLOR_HOVER or COLOR_BASE )
      surface.DrawRect( 0, 0, w, h )

      surface.SetDrawColor( info.Enabled and COLOR_ENABLED or COLOR_DISABLED )
      surface.DrawRect( w - ( bm * 2 ), bm, bm, h - ( bm * 2 ) )

      draw.SimpleText( info.Name, 'superpowers.text', w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    btn.OnCursorEntered = function()
      surface.PlaySound( 'ambient/water/rain_drip1.wav' )
    end

    btn.DoClick = function()
      if info.Passive then
        return
      end

      RunConsoleCommand( 'superpowers_toggle', id )
      surface.PlaySound( 'ambient/water/rain_drip2.wav' )
    end
  end

  local settings do
    settings = fr:Add( 'DButton' )
    settings:SetText( '' )
    settings:SetSize( bh, bh )
    settings:SetPos( ( sw / 2 ) - ( bh / 2 ), sh - p + bh / 2 )

    settings.Paint = function( s, w, h )
      surface.SetDrawColor( s:IsHovered() and COLOR_HOVER or COLOR_BASE )
      surface.DrawRect( 0, 0, w, h )

      surface.SetDrawColor( color_white )
      surface.SetMaterial( MAT_SETTINGS )
      surface.DrawTexturedRect( 0, 0, w, h )
    end

    settings.OnCursorEntered = function()
      surface.PlaySound( 'ambient/water/rain_drip1.wav' )
    end

    settings.DoClick = function()
      RunConsoleCommand( 'superpowers_settings' )
      surface.PlaySound( 'ambient/water/rain_drip2.wav' )
    end
  end
end

local function toggleFrame()
  local client = LocalPlayer()
  local products = client:GetNetVar( 'mb_products' ) or {}
  local key = GetProductsKey( products )

  if IsValid( SuperPowers.Frame ) and SuperPowers.LastProductsKey ~= key then
    SuperPowers.Frame:Remove()
    SuperPowers.Frame = nil
  end

  if not IsValid( SuperPowers.Frame ) then
    createFrame()
  end

  local fr = SuperPowers.Frame

  if fr:IsVisible() then
    fr:AlphaTo( 0, 0.2, 0, function()
      fr:SetVisible( false )
    end )
  else
    fr:SetVisible( true )
    fr:AlphaTo( 255, 0.2, 0 )
  end
end

hook.Add( 'PlayerBindPress', 'SuperPowers::ToggleBind', function( _, bind )
  if ( bind == '+walk' ) and ( MENU_BIND_KEY == KEY_LALT ) then
    return true
  end
end )

hook.Add( 'InitPostEntity', 'SuperPowers::InitController', function()
  local all = SuperPowers.All
  for name, info in pairs( all ) do
    if info.Passive then
      info.Enabled = true
      continue
    end

    local enabled = cookie.GetNumber( string.format( 'superpowers_%s', name ), 0 )
    info.Enabled = tobool( enabled )
  end

  timer.Simple( 3, function()
    net.Start( 'SuperPowers::InitPlayer' )
      net.WriteTable( all )
    net.SendToServer()

    createFrame()
  end )
end )

concommand.Add( 'superpowers_settings', function()
  if IsValid( SuperPowers.Settings ) then
    return
  end

  toggleFrame()

  local fw = scale( 500 )
  local fh = scale( 550 )
  local hh = scale( 48 )
  local ch = scale( 16 )

  local fr do
    fr = vgui.Create( 'EditablePanel' )
    fr:SetSize( fw, fh )
    fr:Center()
    fr:MakePopup()

    fr:SetAlpha( 0 )
    fr:AlphaTo( 255, 0.2 )

    fr.Close = function( s )
      s:AlphaTo( 0, 0.2, 0, function()
        s:Remove()
      end )
    end

    fr.Paint = function( _, w, h )
      draw.RoundedBox( 14, 0, 0, w, h, COLOR_BASE )
    end

    SuperPowers.Settings = fr
  end

  local pan do
    pan = fr:Add( 'EditablePanel' )
    pan:SetTall( hh )
    pan:Dock( TOP )

    pan.PerformLayout = function( s, w, h )
      local close = s.BtnClose
      if IsValid( close ) then
        close:SetPos( w - ch * 2, ( h / 2  ) - ( ch / 2 ) )
      end
    end

    pan.Paint = function( _, _, h )
      draw.SimpleText( 'Настройки', 'superpowers.title', ch, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end
  end

  local close do
    close = pan:Add( 'DButton' )
    close:SetText( '' )
    close:SetSize( ch, ch )

    close.Paint = function( s, w, h )
      surface.SetDrawColor( ColorAlpha( COLOR_BUTTON, s:IsHovered() and 150 or 50 ) )
      surface.SetMaterial( MAT_CLOSE )
      surface.DrawTexturedRect( 0, 0, w, h )
    end

    close.OnCursorEntered = function()
      surface.PlaySound( 'ambient/water/rain_drip1.wav' )
    end

    close.DoClick = function()
      fr:Close()
      surface.PlaySound( 'ambient/water/rain_drip2.wav' )
    end

    pan.BtnClose = close
  end

  local sheet do
    sheet = fr:Add( 'EditablePanel' )
    sheet:Dock( FILL )
    sheet:DockMargin( ch, 0, ch, ch )
  end

  local distance do
    local ss = scale( 200 )

    distance = sheet:Add( 'EditablePanel' )
    distance:Dock( TOP )

    distance.Paint = function( _, _, h )
      draw.SimpleText( 'Дальность тепловизора', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    distance.PerformLayout = function( s, w, h )
      local slider = s.PnlSlider
      if IsValid( slider ) then
        slider:SetSize( ss, h )
        slider:SetPos( w - ss, 0 )
      end
    end

    local slider do
      slider = distance:Add( 'DNumSlider' )
      slider:SetMin( 500 )
      slider:SetMax( 1200 )
      slider:SetDecimals( 0 )
      slider:SetValue( WALLHACK_DISTANCE:GetInt() )
      slider:SetConVar( 'superpowers_wh_distance' )

      local text = slider:GetTextArea()
      text:SetEnabled( false )

      distance.PnlSlider = slider
    end
  end

  local size do
    local ss = scale( 200 )

    size = sheet:Add( 'EditablePanel' )
    size:Dock( TOP )

    size.Paint = function( _, _, h )
      draw.SimpleText( 'Размер тепловизора', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    size.PerformLayout = function( s, w, h )
      local slider = s.PnlSlider
      if IsValid( slider ) then
        slider:SetSize( ss, h )
        slider:SetPos( w - ss, 0 )
      end
    end

    local slider do
      slider = size:Add( 'DNumSlider' )
      slider:SetMin( 16 )
      slider:SetMax( 128 )
      slider:SetDecimals( 0 )
      slider:SetValue( WALLHACK_SIZE:GetInt() )
      slider:SetConVar( 'superpowers_wh_size' )

      local text = slider:GetTextArea()
      text:SetEnabled( false )

      size.PnlSlider = slider
    end
  end

  local round do
    local ss = scale( 200 )

    round = sheet:Add( 'EditablePanel' )
    round:Dock( TOP )

    round.Paint = function( _, _, h )
      draw.SimpleText( 'Размер закругления тепловизора', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    round.PerformLayout = function( s, w, h )
      local slider = s.PnlSlider
      if IsValid( slider ) then
        slider:SetSize( ss, h )
        slider:SetPos( w - ss, 0 )
      end
    end

    local slider do
      slider = round:Add( 'DNumSlider' )
      slider:SetMin( 16 )
      slider:SetMax( 128 )
      slider:SetDecimals( 0 )
      slider:SetValue( WALLHACK_ROUND:GetInt() )
      slider:SetConVar( 'superpowers_wh_round' )

      local text = slider:GetTextArea()
      text:SetEnabled( false )

      round.PnlSlider = slider
    end
  end

  local name do
    local cs = scale( 16 )

    name = sheet:Add( 'EditablePanel' )
    name:Dock( TOP )

    name.Paint = function( _, _, h )
      draw.SimpleText( 'Показывать имена игроков с тепловизором', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    name.PerformLayout = function( s, w, h )
      local checkbox = s.PnlCheckbox
      if IsValid( checkbox ) then
        checkbox:SetPos( w - ( cs * 3 ), ( h / 2 ) - ( cs / 2 ) )
      end
    end

    local checkbox do
      checkbox = name:Add( 'DButton' )
      checkbox:SetText( '' )
      checkbox:SetSize( cs, cs )
      checkbox.Enabled = WALLHACK_NAMES:GetBool()

      checkbox.Paint = function( s, w, h )
        surface.SetDrawColor( s.Enabled and COLOR_ENABLED or COLOR_DISABLED )
        surface.DrawRect( 0, 0, w, h )
      end

      checkbox.OnCursorEntered = function()
        surface.PlaySound( 'ambient/water/rain_drip1.wav' )
      end

      checkbox.DoClick = function( s )
        s.Enabled = not s.Enabled
        RunConsoleCommand( 'superpowers_wh_names', s.Enabled and '1' or '0' )
        surface.PlaySound( 'ambient/water/rain_drip2.wav' )
      end

      name.PnlCheckbox = checkbox
    end
  end

  local weapon do
    local cs = scale( 16 )

    weapon = sheet:Add( 'EditablePanel' )
    weapon:Dock( TOP )

    weapon.Paint = function( _, _, h )
      draw.SimpleText( 'Показывать оружие игроков с тепловизором', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    weapon.PerformLayout = function( s, w, h )
      local checkbox = s.PnlCheckbox
      if IsValid( checkbox ) then
        checkbox:SetPos( w - ( cs * 3 ), ( h / 2 ) - ( cs / 2 ) )
      end
    end

    local checkbox do
      checkbox = weapon:Add( 'DButton' )
      checkbox:SetText( '' )
      checkbox:SetSize( cs, cs )
      checkbox.Enabled = WALLHACK_WEAPONS:GetBool()

      checkbox.Paint = function( s, w, h )
        surface.SetDrawColor( s.Enabled and COLOR_ENABLED or COLOR_DISABLED )
        surface.DrawRect( 0, 0, w, h )
      end

      checkbox.OnCursorEntered = function()
        surface.PlaySound( 'ambient/water/rain_drip1.wav' )
      end

      checkbox.DoClick = function( s )
        s.Enabled = not s.Enabled
        RunConsoleCommand( 'superpowers_wh_weapons', s.Enabled and '1' or '0' )
        surface.PlaySound( 'ambient/water/rain_drip2.wav' )
      end

      weapon.PnlCheckbox = checkbox
    end
  end

  local health do
    local cs = scale( 16 )

    health = sheet:Add( 'EditablePanel' )
    health:Dock( TOP )

    health.Paint = function( _, _, h )
      draw.SimpleText( 'Показывать здоровье игроков с тепловизором', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    health.PerformLayout = function( s, w, h )
      local checkbox = s.PnlCheckbox
      if IsValid( checkbox ) then
        checkbox:SetPos( w - ( cs * 3 ), ( h / 2 ) - ( cs / 2 ) )
      end
    end

    local checkbox do
      checkbox = health:Add( 'DButton' )
      checkbox:SetText( '' )
      checkbox:SetSize( cs, cs )
      checkbox.Enabled = WALLHACK_HEALTH:GetBool()

      checkbox.Paint = function( s, w, h )
        surface.SetDrawColor( s.Enabled and COLOR_ENABLED or COLOR_DISABLED )
        surface.DrawRect( 0, 0, w, h )
      end

      checkbox.OnCursorEntered = function()
        surface.PlaySound( 'ambient/water/rain_drip1.wav' )
      end

      checkbox.DoClick = function( s )
        s.Enabled = not s.Enabled
        RunConsoleCommand( 'superpowers_wh_health', s.Enabled and '1' or '0' )
        surface.PlaySound( 'ambient/water/rain_drip2.wav' )
      end

      health.PnlCheckbox = checkbox
    end
  end

  local armor do
    local cs = scale( 16 )

    armor = sheet:Add( 'EditablePanel' )
    armor:Dock( TOP )

    armor.Paint = function( _, _, h )
      draw.SimpleText( 'Показывать броню игроков с тепловизором', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    armor.PerformLayout = function( s, w, h )
      local checkbox = s.PnlCheckbox
      if IsValid( checkbox ) then
        checkbox:SetPos( w - ( cs * 3 ), ( h / 2 ) - ( cs / 2 ) )
      end
    end

    local checkbox do
      checkbox = armor:Add( 'DButton' )
      checkbox:SetText( '' )
      checkbox:SetSize( cs, cs )
      checkbox.Enabled = WALLHACK_ARMOR:GetBool()

      checkbox.Paint = function( s, w, h )
        surface.SetDrawColor( s.Enabled and COLOR_ENABLED or COLOR_DISABLED )
        surface.DrawRect( 0, 0, w, h )
      end

      checkbox.OnCursorEntered = function()
        surface.PlaySound( 'ambient/water/rain_drip1.wav' )
      end

      checkbox.DoClick = function( s )
        s.Enabled = not s.Enabled
        RunConsoleCommand( 'superpowers_wh_armor', s.Enabled and '1' or '0' )
        surface.PlaySound( 'ambient/water/rain_drip2.wav' )
      end

      armor.PnlCheckbox = checkbox
    end
  end

  local bind do
    local ow = scale( 50 )
    local oh = scale( 20 )

    bind = sheet:Add( 'EditablePanel' )
    bind:Dock( TOP )

    bind.Paint = function( _, _, h )
      draw.SimpleText( 'Клавиша для открытия меню', 'superpowers.text', 0, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    bind.PerformLayout = function( s, w, h )
      local combo = s.PnlCombo
      if IsValid( combo ) then
        combo:SetPos( w - ow - oh * 1.5, ( h / 2 ) - ( oh / 2 ) )
      end

      local label = s.PnlLabel
      if IsValid( label ) then
        label:SetPos( w - ( ow * 2 ), ( h / 2 ) - ( oh / 2 ) )
      end
    end

    local combo do
      combo = bind:Add( 'DComboBox' )
      combo:SetSize( ow, oh )
      combo:SetValue( table.KeyFromValue( BIND_KEYS, MENU_BIND_KEY ) )

      for key, enum in pairs( BIND_KEYS ) do
        combo:AddChoice( key, enum )
      end

      combo.OnSelect  = function( _, _, _, enum )
        local oldKey = MENU_BIND_KEY
        Beans.Stored[oldKey]['superpowers_menu'] = nil

        RunConsoleCommand( 'superpowers_bind_key', enum )
        Beans:Assign( enum, 'superpowers_menu' ):Simple( toggleFrame )

        MENU_BIND_KEY = enum
      end

      bind.PnlCombo = combo
    end
  end

  local color do
    local tm = scale( 2 )
    local mh = scale( 290 )
    local bs = scale( 16 )

    color = sheet:Add( 'EditablePanel' )
    color:SetTall( mh )
    color:Dock( TOP )

    color.Paint = function()
      draw.SimpleText( 'Цвет тепловизора', 'superpowers.text', 0, tm, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    end

    local palette do
      palette = color:Add( 'DColorMixer' )
      palette:SetPalette( true )
      palette:SetWangs( false )
      palette:SetAlphaBar( false )
      palette:Dock( FILL )
      palette:DockMargin( 0, bs * 1.5, 0, 0 )

      palette:SetConVarR( 'superpowers_wh_color_r' )
      palette:SetConVarG( 'superpowers_wh_color_g' )
      palette:SetConVarB( 'superpowers_wh_color_b' )
    end
  end
end )

concommand.Add( 'superpowers_rebuild', function()
  if IsValid( SuperPowers.Frame ) then
    SuperPowers.Frame:Remove()
  end
  createFrame()
end )

Beans:Assign( MENU_BIND_KEY, 'superpowers_menu' ):Simple( toggleFrame )
concommand.Add( 'superpowers_menu', toggleFrame )

