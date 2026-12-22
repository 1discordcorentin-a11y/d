-- oink.industries
-- lua source: addons/gmodrp_cards/lua/autorun/cards.lua
Cards = Cards or {}
Cards.Config = Cards.Config or {}

local dirs = {
  'cards/imp',
  'cards/util',
  'cards/core',
  'cards/cfg',
  'cards/items',
  'cards/vgui'
}

local function load( path )
  local filename = string.GetFileFromFilename( path )
  local prefix = string.Left( filename, 3 )

  if prefix == 'sh_' then
    AddCSLuaFile( path )
    include( path )
  elseif prefix == 'sv_' then
    if SERVER then
      include( path )
    end
  elseif prefix == 'cl_' then
    AddCSLuaFile( path )
    if CLIENT then
      include( path )
    end
  end
end

for _, dir in ipairs( dirs ) do
  local files = file.Find( dir .. '/*', 'LUA' )
  for _, path in ipairs( files ) do
    load( dir .. '/' .. path )
  end
end
