-- oink.industries
-- lua source: addons/script_cinema/lua/entities/cinema_screen/shared.lua
ENT.Base = 'cinema_base'
ENT.PrintName = 'Cinema Screen'
ENT.Spawnable = true

function ENT:CanManage(ply)
    return ply:Team() == TEAM_CINEMA
end
