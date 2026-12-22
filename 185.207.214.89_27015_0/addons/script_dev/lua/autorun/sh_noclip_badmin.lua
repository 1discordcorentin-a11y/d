-- oink.industries
-- lua source: addons/script_dev/lua/autorun/sh_noclip_badmin.lua
hook.Add('PlayerNoClip', 'ba.PlayerNoClip', function(pl)
    if pl:Team() == TEAM_ADMIN or pl:GetBVar('adminmode') == true then
        return true
    else
        return false
    end
end)

