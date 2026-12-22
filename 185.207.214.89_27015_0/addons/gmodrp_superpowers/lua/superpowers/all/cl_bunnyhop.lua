-- oink.industries
-- lua source: addons/gmodrp_superpowers/lua/superpowers/all/cl_bunnyhop.lua
local hasJumped = false

hook.Add( 'Think', 'SuperPowers::DoBunnyHop', function()
  local focus = vgui.GetKeyboardFocus()
  if IsValid( focus ) or gui.IsGameUIVisible() then
    return
  end

  local client = LocalPlayer()
  if eventmenu and eventmenu.EffectsDisabled(client) then return end
  if client:GetMoveType() == MOVETYPE_NOCLIP then
    return
  end

  local products = client:GetNetVar( 'mb_products' )
  if products == nil then
    return
  end

  local purchase = products['superpowers_bunnyhop'] or client:GetNWBool("MB_TierKangaroo")
  if purchase == nil then
    return
  end

  local status do
    status = SuperPowers.All['bunnyhop']

    if status == nil then
      return
    end

    if not status.Enabled then
      return
    end
  end

  if input.IsKeyDown( KEY_SPACE ) then
    if client:IsOnGround() then
      RunConsoleCommand( '+jump' )
      hasJumped = true
    else
      RunConsoleCommand( '-jump' )
      hasJumped = false
    end
  elseif client:IsOnGround() then
    if hasJumped then
      RunConsoleCommand( '-jump' )
      hasJumped = false
    end
  end
end )
