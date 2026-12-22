-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/utilities/sh_utils.lua
function mb.server()
    return mb.cfg.servers[game.GetIPAddress()]
end

function mb.taken( client )
    local bonuses = client:GetNetVar( 'mb_bonuses' )
    if not bonuses then
        return false
    end

    local server = mb.server()
    for _, social in ipairs( { 'telegram', 'discord', 'vkontakte', 'secret' } ) do
        local bonus = bonuses[social]
        if not bonus then
            return false
        end

        if istable( bonus.taken ) then
            if not bonus.taken[server] then
                return false
            end
        elseif not bonus.taken then
            return false
        end
    end

    return true
end

