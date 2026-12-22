-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/list/sh_effects.lua
MAE.List.Effects = {}

local function createEffect( id, callback )
  MAE.List.Effects[id] = callback
end

createEffect( 'sphere_effect', function( client )
  if not IsValid( client ) then
    return
  end

  local t = {}

  for i = 0, 2 do
    local ent do
      ent = ents.CreateClientside( 'pcf_fumo_matrix_core' )
      ent:SetPos( client:GetPos() )
      ent:SetParent( client )
      ent:Spawn()
      ent:SetAnimOffset( i * 120 )
    end

    t[#t + 1] = ent
  end

  return t
end )

createEffect( 'black_hole', function( client )
  if not IsValid( client ) then
    return
  end

  local t = {}

  for i = 0, 2 do
    local ent do
      ent = ents.CreateClientside( 'pcf_fumo_micro_black_hole' )
      ent:SetPos( client:GetPos() )
      ent:SetParent( client )
      ent:Spawn()
      ent:SetAnimOffset( i * 120 )
    end

    t[#t + 1] = ent
  end

  return t
end )

createEffect( 'energy_core', function( client )
  if not IsValid( client ) then
    return
  end

  local t = {}

  for i = 0, 2 do
    local ent do
      ent = ents.CreateClientside( 'pcf_fumo_orb_1' )
      ent:SetPos( client:GetPos() )
      ent:SetParent( client )
      ent:Spawn()
      ent:SetAnimOffset( i * 120 )
    end

    t[#t + 1] = ent
  end

  return t
end )

createEffect( 'explosive_rockets', function( client )
  if not IsValid( client ) then
    return
  end

  local t = {}

  for i = 0, 2 do
    local ent do
      ent = ents.CreateClientside( 'pcf_fumo_ar2_gunfire' )
      ent:SetPos( client:GetPos() )
      ent:SetParent( client )
      ent:Spawn()
      ent:SetAnimOffset( i * 120 )
    end

    t[#t + 1] = ent
  end

  return t
end )
