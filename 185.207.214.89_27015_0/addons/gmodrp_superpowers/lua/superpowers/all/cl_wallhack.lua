-- oink.industries
-- lua source: addons/gmodrp_superpowers/lua/superpowers/all/cl_wallhack.lua
local MAX_DISTANCE = GetConVar( 'superpowers_wh_distance' ):GetInt() or 800

local CIRCLE_SIZE = GetConVar( 'superpowers_wh_size' ):GetInt() or 16
local CIRCLE_ROUND = GetConVar( 'superpowers_wh_round' ):GetInt() or 16

local CIRCLE_COLOR_R = GetConVar( 'superpowers_wh_color_r' ):GetInt() or 255
local CIRCLE_COLOR_G = GetConVar( 'superpowers_wh_color_g' ):GetInt() or 255
local CIRCLE_COLOR_B = GetConVar( 'superpowers_wh_color_b' ):GetInt() or 255

local DRAW_NAME = GetConVar( 'superpowers_wh_names' ):GetBool() or true
local DRAW_WEAPON = GetConVar( 'superpowers_wh_weapons' ):GetBool() or true
local DRAW_HEALTH = GetConVar( 'superpowers_wh_health' ):GetBool() or true
local DRAW_ARMOR = GetConVar( 'superpowers_wh_armor' ):GetBool() or true

local WEAPON_NAMES = {
  gmod_tool = 'Тулган',
  weapon_physgun = 'Физган',
  weapon_physcannon = 'Гравиган',
  weapon_medkit = 'Аптечка',
  weapon_fists = 'Кулаки',
  weapon_357 = 'Револьвер',
  weapon_crowbar = 'Монтировка',
  weapon_pistol = 'Пистолет',
  weapon_smg1 = 'SMG',
  weapon_ar2 = 'AR2',
  weapon_shotgun = 'Дробовик',
  weapon_crossbow = 'Арбалет',
  weapon_rpg = 'РПГ',
  weapon_slam = 'SLAM',
  weapon_frag = 'Граната'
}

cvars.AddChangeCallback( 'superpowers_wh_distance', function( _, _, new )
  MAX_DISTANCE = tonumber( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_size', function( _, _, new )
  CIRCLE_SIZE = tonumber( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_round', function( _, _, new )
  CIRCLE_ROUND = tonumber( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_color_r', function( _, _, new )
  CIRCLE_COLOR_R = tonumber( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_color_g', function( _, _, new )
  CIRCLE_COLOR_G = tonumber( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_color_b', function( _, _, new )
  CIRCLE_COLOR_B = tonumber( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_names', function( _, _, new )
  DRAW_NAME = tobool( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_weapons', function( _, _, new )
  DRAW_WEAPON = tobool( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_health', function( _, _, new )
  DRAW_HEALTH = tobool( new )
end )

cvars.AddChangeCallback( 'superpowers_wh_armor', function( _, _, new )
  DRAW_ARMOR = tobool( new )
end )

hook.Add( 'HUDPaint', 'SuperPowers::DoWallhack', function()
  local client = LocalPlayer()
  if eventmenu and eventmenu.EffectsDisabled(client) then return end

  local products = client:GetNetVar( 'mb_products' )
  if products == nil then
    return
  end

  local purchase = products['superpowers_wallhack']
  if purchase == nil then
    return
  end

  local status do
    status = SuperPowers.All['wallhack']

    if status == nil then
      return
    end

    if not status.Enabled then
      return
    end
  end

  for _, ent in ipairs( ents.FindInSphere( client:GetPos(), MAX_DISTANCE ) ) do
    if ( ent == client ) or ( not ent:IsPlayer() ) or ( ent:Health() <= 0 ) or ( ent:GetNWBool( 'InvisibleBA' ) == true ) then
      continue
    end

    local pos
    do
        local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
        if bone then
            local bp = ent:GetBonePosition(bone)
            if isvector(bp) then
                pos = bp
            end
        end
        if not pos then
            pos = ent:EyePos()
        end
        if not pos or not isvector(pos) then
            local addZ = ent.Crouching and ent:Crouching() and 48 or 72
            pos = ent:GetPos() + Vector(0, 0, addZ)

        end
    end

    local wep = ent:GetActiveWeapon()
    local pos2d = pos:ToScreen()
    local x = pos2d.x
    local y = pos2d.y

    local col = Color( CIRCLE_COLOR_R, CIRCLE_COLOR_G, CIRCLE_COLOR_B )
    local colout = ColorAlpha( color_black, 120 )

    draw.RoundedBox( CIRCLE_ROUND, x - ( CIRCLE_SIZE / 2 ) - 2, y - ( CIRCLE_SIZE / 2 ) - 2, CIRCLE_SIZE + 4, CIRCLE_SIZE + 4, colout )
    draw.RoundedBox( CIRCLE_ROUND, x - ( CIRCLE_SIZE / 2 ), y - ( CIRCLE_SIZE / 2 ), CIRCLE_SIZE, CIRCLE_SIZE, col )

    y = y + CIRCLE_SIZE + 16

    if DRAW_NAME then
      local name = ent:Name()
      local job = ent.GetJobName and ent.GetJobName( ent ) or nil

      do
        local _, th = draw.SimpleTextOutlined( name, 'superpowers.title', x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, colout )
        y = y + th
      end

      if job ~= nil then
        local _, th = draw.SimpleTextOutlined( job, 'superpowers.title', x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, colout )
        y = y + th
      end
    end

    if DRAW_HEALTH then
      local _, th = draw.SimpleTextOutlined( 'Здоровье: ' .. ent:Health(), 'superpowers.text', x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, colout )
      y = y + th
    end

    if DRAW_ARMOR then
      local _, th = draw.SimpleTextOutlined( 'Броня: ' .. ent:Armor(), 'superpowers.text', x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, colout )
      y = y + th
    end

    if DRAW_WEAPON and IsValid( wep ) and ( ( wep.PrintName ~= nil ) or ( WEAPON_NAMES[wep:GetClass()] ~= nil ) ) then
      local _, th = draw.SimpleTextOutlined( 'В руках: ' .. ( WEAPON_NAMES[wep:GetClass()] or wep.PrintName ), 'superpowers.text', x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, colout )
      y = y + th
    end
  end
end )
