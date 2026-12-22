-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/rooms/bootstrap.lua
if SERVER then
    AddCSLuaFile("pp/admin/modules/rooms/sh_contract.lua")
    AddCSLuaFile("pp/admin/modules/rooms/cl_rooms.lua")
end
include("pp/admin/modules/rooms/sh_contract.lua")
local context={R=PPAdminRooms}
if SERVER then
    include("pp/admin/modules/rooms/sv_storage.lua")(context)
    include("pp/admin/modules/rooms/sv_replication.lua")(context)
    include("pp/admin/modules/rooms/sv_teleport.lua")(context)
    include("pp/admin/modules/rooms/sv_tickets.lua")(context)
else
    include("pp/admin/modules/rooms/cl_rooms.lua")(context)
end

