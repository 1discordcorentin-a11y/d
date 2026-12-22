-- oink.industries
-- lua source: addons/gmodrp_superpowers/lua/superpowers/all/cl_aim.lua
local COLOR_INACTIVE = Color( 127, 255, 159, 150 )
local COLOR_ACTIVE = Color( 192, 60, 60, 150 )
local MAT_CIRCLE = WebMaterial( 'superpowers/circle.png', 'smooth nomips' )

local nextUpdate = 0
hook.Add( 'HUDPaint', 'SuperPowers::DoAim', function()
  local client = LocalPlayer()
  if eventmenu and eventmenu.EffectsDisabled(client) then return end

  local products = client:GetNetVar( 'mb_products' )
  if products == nil then
    return
  end

  local purchase = products['superpowers_aim']
  if purchase == nil then
    return
  end

  local status do
    status = SuperPowers.All['aim']

    if status == nil then
      return
    end

    if not status.Enabled then
      return
    end
  end

  local sw = ScrW()
  local sh = ScrH()
  local cx = sw / 2
  local cy = sh / 2
  local radius = 150
  local found = false
  local ceyes = client:EyePos()
  local closest = math.huge

  local bunny
  for _, target in ipairs( player.GetAll() ) do
    if ( target == client ) or ( target:Health() <= 0 ) then
      continue
    end

    local teyes = target:EyePos()
    local pos2d = teyes:ToScreen()

    local dist = math.sqrt( ( ( pos2d.x - cx ) ^ 2 ) + ( ( pos2d.y - cy ) ^ 2 ) )
    if dist > radius then
      continue
    end

    local trace = util.TraceLine( {
      start = ceyes,
      endpos = teyes,
      filter = client
    } )

    if ( ( not trace.Hit ) or ( trace.Entity == target ) ) and ( dist < closest ) then
      closest = dist
      bunny = target
      found = true
    end
  end

  local wep = client:GetActiveWeapon()
  local shouldUpdate = IsValid( wep ) and
    ( wep:GetPrimaryAmmoType() ~= -1 ) and
    ( wep:Clip1() > 0 )

  if ( CurTime() > nextUpdate ) and shouldUpdate then
    RunConsoleCommand( 'superpowers_target', IsValid( bunny ) and bunny:SteamID() or nil )
    nextUpdate = CurTime() + 0.1
  end

  surface.SetDrawColor( found and COLOR_ACTIVE or COLOR_INACTIVE )
  surface.SetMaterial( MAT_CIRCLE )
  surface.DrawTexturedRect( cx - radius, cy - radius, radius * 2, radius * 2 )
end )

net.Receive( 'SuperPowers::MakeBlood', function()
  local target = net.ReadPlayer()
  if not IsValid( target ) then
    return
  end

  for _ = 1, 4 do
    local eff do
      eff = EffectData()
      eff:SetOrigin( target:LocalToWorld( target:OBBCenter() ) + ( VectorRand() * 20 ) )
      eff:SetEntity( target )
    end

    util.Effect( 'BloodImpact', eff )
  end
end )
