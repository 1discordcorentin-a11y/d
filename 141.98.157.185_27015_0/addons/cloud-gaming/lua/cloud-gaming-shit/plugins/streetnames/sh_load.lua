-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/streetnames/sh_load.lua
local meta = FindMetaTable( "Player" )

if SERVER then
    function meta:GetCurrentStreet()
        return self.streets and self.streets[ #self.streets ] or false
    end

    function meta:GetCurrentStreetID()
        return self.streets and IsValid(self.streets[ #self.streets ]) and self.streets[ #self.streets ]:GetStreetID() or false
    end
end

function meta:GetCurrentStreetName()
    if SERVER then
        return self.streets and IsValid(self.streets[ #self.streets ]) and self.streets[ #self.streets ]:GetStreetName() or false
    end

    if CLIENT then
        return StreetNames.CurrentStreet and StreetNames.CurrentStreet or false
    end
end

Cloud.IncludeCL("cl_streetnames.lua")
Cloud.IncludeSV("sv_streetnames.lua")

