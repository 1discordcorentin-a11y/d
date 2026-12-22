-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/matcache.lua
local a=Material local b=_G.MatCache or{}_G.MatCache=b function Material(c,d)local e=b[c]if e~=nil then return e end e=a(c,d)b[c]=e return e end
