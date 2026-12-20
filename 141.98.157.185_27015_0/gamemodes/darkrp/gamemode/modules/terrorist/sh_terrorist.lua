-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/terrorist/sh_terrorist.lua
function PLAYER:isTerrorist()
    if not IsValid(self) then return false end
    local Team = self:Team()
    return GAMEMODE.Terrorist and GAMEMODE.Terrorist[Team] or false
end

function Terrorist.GetAll()
	local plys = {}
	for k, v in ipairs(player.GetAll()) do
		if v:isTerrorist() then
			table.insert(plys, v)
		end
	end
	return plys
end


