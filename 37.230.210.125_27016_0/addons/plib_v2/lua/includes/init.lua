-- oink.industries
-- lua source: addons/plib_v2/lua/includes/init.lua
-- Init
if (SERVER) then
	AddCSLuaFile()
	AddCSLuaFile 'plib/init.lua'
end

local OldFindMetaTable = FindMetaTable

local reg = setmetatable({}, {
    __index = function(self, key)
        return OldFindMetaTable(key) or rawget(self, key)
    end
})

_R = reg

function debug.getregistry()
    return reg
end

function FindMetaTable(name)
    return reg[name]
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
