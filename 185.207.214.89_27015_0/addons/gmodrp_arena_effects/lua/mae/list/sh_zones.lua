-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/list/sh_zones.lua
MAE.List.Zones = {}

local function createZone( id, callback )
  MAE.List.Zones[id] = callback
end

createZone( 'grav_curve', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_grav_curve' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )

createZone( 'arcs_electric', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_arcs_electric_2' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )

createZone( 'toxic_puddle', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_acid_ground' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )

createZone( 'magic_portal', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_magic_portal_rndx' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )
