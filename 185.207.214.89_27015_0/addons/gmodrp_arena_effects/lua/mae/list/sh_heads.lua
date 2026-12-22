-- oink.industries
-- lua source: addons/gmodrp_arena_effects/lua/mae/list/sh_heads.lua
MAE.List.Heads = {}

local function createHead( id, callback )
  MAE.List.Heads[id] = callback
end

createHead( 'blue_fire_head', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_campfire_blue' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:AttachToBone( 'ValveBiped.Bip01_Head1' )
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )

createHead( 'fire_head', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_groundflame1' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:AttachToBone( 'ValveBiped.Bip01_Head1' )
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )

createHead( 'blood_fire_head', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_campfire_red' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:AttachToBone( 'ValveBiped.Bip01_Head1' )
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )

createHead( 'purple_fire_head', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_campfire_purple' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:AttachToBone( 'ValveBiped.Bip01_Head1' )
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )

createHead( 'green_fire_head', function( client )
  if not IsValid( client ) then
    return
  end

  local ent do
    ent = ents.CreateClientside( 'pcf_fumo_campfire_green' )
    ent:SetPos( client:GetPos() )
    ent:SetParent( client )
    ent:Spawn()
    ent:AttachToBone( 'ValveBiped.Bip01_Head1' )
    ent:SetStaticOffset( Vector() )
  end

  return { ent }
end )
