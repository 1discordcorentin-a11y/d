-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/cl_init.lua
MAE.Data = MAE.Data or {}

hook.Add( 'KeyPress', 'MAE::LoadItems', function()
  if MAE.KeyPressed then
    return
  end

  MAE.KeyPressed = true

  for t, d in pairs( MAE.Types ) do
    local eff = cookie.GetString( string.format( 'mae_%s', t ) )
    if eff == nil then
      continue
    end

    local inv = LocalPlayer():GetNetVar( 'PlayerCraftsInventory' )
    if !inv or !inv[eff] then
      continue
    end

    local item = inv[eff]
    if !item then
      continue
    end

    local stored = MCrafts.listsById[eff]
    if stored == nil then
      continue
    end

    local kind = stored.type
    if kind ~= d.MCraftsType then
      continue
    end

    RunConsoleCommand( 'mae', 'on', t, eff )
  end
end )

local function clearEffects( client )
  local data = MAE.Data[client]
  if data == nil then
    return
  end

  MAE.Data[client] = nil
  for _, t in pairs( data ) do
    for _, eff in ipairs( t ) do
      if IsValid(eff) then eff:Remove() end
    end
  end
end

hook.Add( 'EntityRemoved', 'MAE::CleanItems', clearEffects )

local nextItems = 0
hook.Add( 'EntityNetworkedVarChanged', 'MAE::EventEffectsChanged', function( _, name )
  if name == 'eventmenu.effectsDisabled' then nextItems = 0 end
end )

hook.Add( 'Think', 'MAE::UpdateItems', function()
  if CurTime() < nextItems then
    return
  end

  local pos = LocalPlayer():GetPos()
  for _, client in ipairs( player.GetAll() ) do
    local data = MAE.Data[client] or {}
    if ( eventmenu and eventmenu.EffectsDisabled(client) ) or ( pos:DistToSqr( client:GetPos() ) >= ( 1024 * 1024 ) ) or ( client:Health() <= 0 ) or client:GetNoDraw() then
      for t, d in pairs( MAE.Types ) do
        local info = data[d.Category]
        local var = client:GetNetVar( string.format( 'MAE_%s', string.upper( t ) ) )
        if ( var ~= nil ) and ( info ~= nil ) and ( next( info ) ~= nil ) then
          for _, ent in ipairs( info ) do
            if IsValid(ent) then ent:Remove() end
          end

          data[d.Category] = nil
        end
      end
    else
      for t, d in pairs( MAE.Types ) do
        local info = data[d.Category]
        local var = client:GetNetVar( string.format( 'MAE_%s', string.upper( t ) ) )
        if ( var ~= nil ) and ( ( info == nil ) or ( next( info ) == nil ) ) then
          local craft = MCrafts.GetById( var )
          if ( craft ~= nil ) and ( craft.target ~= nil ) and ( MAE.List[d.Category][craft.target] ~= nil ) then
            MAE.Data[client] = MAE.Data[client] or {}
            MAE.Data[client][d.Category] = MAE.Data[client][d.Category] or {}
            MAE.Data[client][d.Category] = MAE.List[d.Category][craft.target]( client )
          end
        end
      end
    end
  end

  nextItems = CurTime() + 3
end )

for t, d in pairs( MAE.Types ) do
  hook.Add( d.NetVarHook, 'MAE::UpdateItems', function( client, value )
    if not IsValid( client ) then
      return
    end

    local data = MAE.Data[client] or {}
    local info = data[d.Category] or {}

    for _, eff in ipairs( info ) do
      if IsValid(eff) then eff:Remove() end
    end

    if ( MAE.Data[client] ~= nil ) and ( MAE.Data[client][d.Category] ~= nil ) then
      MAE.Data[client][d.Category] = nil
    end

    if ( MAE.Data[client] ~= nil ) and ( next( MAE.Data[client] ) == nil ) then
      MAE.Data[client] = nil
    end
  end )
end

hook.Add( 'Think', 'MAE::RuleThirdPerson', function()
  local client = LocalPlayer()
  local data = MAE.Data[client]
  if data == nil then
    return
  end

  local shouldDraw = IsValid(client) and client:ShouldDrawLocalPlayer()
  for category, entities in pairs( data ) do
    if category == 'Trails' then
      continue
    end

    for _, ent in ipairs( entities ) do
      if IsValid(ent) then ent.ShouldStop = not shouldDraw end
    end
  end
end )

hook.Add( 'Think', 'MAE::RuleTrails', function()
  for client, categories in pairs( MAE.Data ) do
    if not IsValid(client) then
      clearEffects(client)
    elseif categories.Trails then
      local stopped = client:GetVelocity():LengthSqr() == 0
      for _, ent in ipairs( categories.Trails ) do
        if IsValid(ent) then ent.ShouldStop = stopped end
      end
    end
  end
end )

