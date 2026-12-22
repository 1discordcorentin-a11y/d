-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/config/config_sh.lua
local gangs = vg.addons.gangs

local config = gangs.config or {}

config.price = 200000

config.baseLimit = 10
config.limitPerLevel = 0
config.maxLevel = 30

config.minNameLen = 3
config.maxNameLen = 20
config.renameCooldown = 60

config.maxRanks = 8
config.maxRankNameLen = 24

config.logLimit = 100

config.leaveCooldown = 24 * 3600

function config.cooldownText()
    return 'В течение ' .. math.ceil(config.leaveCooldown / 3600) .. ' ч. вы не сможете вступать в банды и создавать свои.'
end

config.saveInterval = 1800

config.syncFields = { 'balance', 'exp', 'level', 'points' }
config.syncFieldIDs = {}

for i = 1, #config.syncFields do
    config.syncFieldIDs[config.syncFields[i]] = i
end

config.defaultColor = 'FFFFFF'

function gangs.normalizeAvatarURL(value)
    local url = string.Trim(value or '')
    if url == '' then return '' end

    local imageID = string.match(url, '^https?://[%w%.]*imgur%.com/a/[%w]+#([%w]+)$')
        or string.match(url, '^https?://[%w%.]*imgur%.com/gallery/[%w]+#([%w]+)$')
        or string.match(url, '^https?://imgur%.com/([%w]+)$')
    if imageID then return 'https://i.imgur.com/' .. imageID .. '.png' end

    if string.match(url, '^https?://[%w%.]*imgur%.com/a/')
        or string.match(url, '^https?://[%w%.]*imgur%.com/gallery/') then
        return nil, 'Укажите прямую ссылку на картинку или ссылку на альбом с выбранным изображением.'
    end

    if #url > 256 or not string.match(url, '^https?://[%w%.%-]+/[%w%-%._~/%%]+%.[Pp][Nn][Gg]$')
        and not string.match(url, '^https?://[%w%.%-]+/[%w%-%._~/%%]+%.[Jj][Pp][Ee]?[Gg]$') then
        return nil, 'Нужна прямая ссылка на PNG или JPG изображение.'
    end

    return url
end

function gangs.isAvatarImage(body)
    if not body or #body < 16 or #body > 2097152 then return false end
    return string.sub(body, 1, 8) == '\137PNG\13\10\26\10'
        or string.sub(body, 1, 3) == '\255\216\255'
end
config.colors = {
    '34AAFF', 'E7310D', '31E763', 'E7C531',
    'B531E7', 'E7318E', 'FFFFFF', '2C2C2C',
}

config.permissions = {
    'invite',
    'kick',
    'setRank',
    'deposit',
    'withdraw',
    'manageRanks',
    'editGang',
    'open',
    'disband',
    'upgrades',
    'shop',
}

config.ranks = {
    {
        id = 'leader',
        order = 3,
        permissions = {
            'invite', 'kick', 'setRank', 'deposit', 'withdraw',
            'manageRanks', 'editGang', 'open', 'disband', 'upgrades', 'shop',
        },
    },
    {
        id = 'officer',
        order = 2,
        permissions = { 'invite', 'kick', 'deposit', 'open' },
    },
    {
        id = 'member',
        order = 1,
        permissions = { 'deposit' },
    },
}

config.permissionBits = {}
config.permissionMask = 0

for i = 1, #config.permissions do
    local flag = bit.lshift(1, i - 1)

    config.permissionBits[config.permissions[i]] = flag
    config.permissionMask = bit.bor(config.permissionMask, flag)
end

for i = 1, #config.ranks do
    local rank = config.ranks[i]
    local mask = 0

    for j = 1, #rank.permissions do
        mask = bit.bor(mask, config.permissionBits[rank.permissions[j]])
    end

    rank.permissions = mask
end

function config.getRank(id)
    for i = 1, #config.ranks do
        local rank = config.ranks[i]
        if rank.id ~= id then continue end

        return rank
    end
end

function config.getDefaultRank()
    return config.ranks[#config.ranks]
end

function config.getOwnerRank()
    return config.ranks[1]
end

function config.expToLevel(level)
    return 500 + math.min(level - 1, 4) * 100
end

function config.getLimit(level)
    return config.baseLimit + (level - 1) * config.limitPerLevel
end

gangs.config = config

