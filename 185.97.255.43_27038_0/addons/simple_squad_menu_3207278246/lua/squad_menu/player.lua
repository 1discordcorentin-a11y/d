-- oink.industries
-- lua source: addons/simple_squad_menu_3207278246/lua/squad_menu/player.lua
local PlayerMeta = FindMetaTable( "Player" )

function PlayerMeta:GetSquadID()
    return self:GetNWInt( "squad_menu.id", -1 )
end

