-- oink.industries
-- lua source: addons/pp_admin/lua/sam/modules/pp_admin_rooms.lua
local function register()
    if not sam or not sam.permissions or not sam.permissions.add then return end
    sam.permissions.add("pp_admin_rooms_manage","Projet Patate",SERVER and "superadmin" or nil)
    timer.Remove("PPAdminRooms.Permission")
end
register()
timer.Create("PPAdminRooms.Permission",1,15,register)

