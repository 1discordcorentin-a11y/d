-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/posture/sit/entries/sitanywhere.lua
return function(...)
if SERVER then
	AddCSLuaFile("pp/equipment/modules/posture/sit/client/sit.lua")
	AddCSLuaFile("pp/equipment/modules/posture/sit/helpers.lua")
	include("pp/equipment/modules/posture/sit/helpers.lua")
	include("pp/equipment/modules/posture/sit/server/sit.lua")

	AddCSLuaFile("pp/equipment/modules/posture/sit/ground_sit.lua")
	include("pp/equipment/modules/posture/sit/server/unstuck.lua")
	include("pp/equipment/modules/posture/sit/ground_sit.lua")
else
	include("pp/equipment/modules/posture/sit/helpers.lua")
	include("pp/equipment/modules/posture/sit/client/sit.lua")

	include("pp/equipment/modules/posture/sit/ground_sit.lua")
end
end

