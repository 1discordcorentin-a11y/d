-- oink.industries
-- lua source: lua/includes/extensions/player_auth.lua

local meta=FindMetaTable("Player")
if!meta then return end





function meta:IsAdmin()

if self:IsSuperAdmin()then return true end
 if self:IsUserGroup("admin")then return true end

 return false

end





function meta:IsSuperAdmin()

return self:IsUserGroup("superadmin")

end





function meta:IsUserGroup(name)

if!self:IsValid()then return false end

 return self:GetUserGroup()==name

end





function meta:GetUserGroup()

return self:GetNWString("UserGroup","user")

end






 do return end
