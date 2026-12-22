-- oink.industries
-- lua source: addons/script_plib_v2/lua/includes/init.lua
-- Temporary hack
local meta = {}
function meta.__index(self, key)
  return FindMetaTable(key)
end

local metas = {}
function meta.__newindex(self, key, value)
  metas[ key ] = value
end

debug.getregistry = function()
  local tbl = {}
  setmetatable(tbl, meta)

  return tbl
end

local oldFindMetaTable = FindMetaTable
FindMetaTable = function( name )
  local f = oldFindMetaTable( name )
  if ( f ) then return f end

  return metas[ name ]
end

-- Init
if (SERVER) then
	AddCSLuaFile()
	AddCSLuaFile 'plib/init.lua'
end
include 'plib/init.lua'

plib.IncludeSH '_init.lua'

-- Extensions
for k, v in pairs(plib.LoadDir('extensions')) do
	plib.IncludeSH(v)
end
for k, v in pairs(plib.LoadDir('extensions/server')) do
	plib.IncludeSV(v)
end
for k, v in pairs(plib.LoadDir('extensions/client')) do
	plib.IncludeCL(v)
end
