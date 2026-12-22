-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/list/sh_trails.lua
MAE.List.Trails = {}

local function createTrail( id, callback )
  MAE.List.Trails[id] = callback
end

createTrail( 'rainbow_trail', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_colorful_trail' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:SetStaticOffset( Vector( 0, 0, -32 ) )
  end

  return { ent }
end )

createTrail( 'frost_trail', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_magic_flame' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:SetStaticOffset( Vector( 0, 0, -32 ) )
  end

  return { ent }
end )

createTrail( 'fire_trail', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_flame_trail' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:SetStaticOffset( Vector( 0, 0, -32 ) )
  end

  return { ent }
end )
