-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/sh_theme.lua
local theme = {
    servers = 1,
    roles = {}
}

if CLIENT then
    theme.code = WebMaterial('gmodrpbot/qr-telegram-v2.png', 'smooth noclamp')
end

if SERVER then
    local integrations = util.JSONToTable(file.Read('gmodrp/integrations.json', 'DATA') or '{}')
    local discord = istable(integrations) and integrations.discord or {}
    theme.roles = istable(discord) and istable(discord.roles) and discord.roles or {}
    local socials = istable(integrations) and integrations.socials or {}
    socials = istable(socials) and socials or {}

    for _, name in ipairs({'telegram', 'vkontakte', 'discord', 'bot', 'bot_host'}) do
        local url = socials[name]
        if not isstring(url) or not url:match('^https://') then
            url = ''
        end
        SetGlobalString('gmodrp_social_' .. name, url)
    end
end

function mb.GetSocialURL(name)
    local url = GetGlobalString('gmodrp_social_' .. name, '')
    return url ~= '' and url or nil
end

function mb.theme()
    theme.url = mb.GetSocialURL('bot')
    theme.host = mb.GetSocialURL('bot_host')
    return theme
end

