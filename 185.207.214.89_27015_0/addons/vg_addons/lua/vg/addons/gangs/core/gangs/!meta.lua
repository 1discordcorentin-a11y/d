-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/gangs/!meta.lua
local gangs = vg.addons.gangs
local config = gangs.config

local GANG = {}
GANG.__index = GANG

gangs.list = gangs.list or {}
gangs.members = gangs.members or {}
gangs.meta = GANG

local sub, upper = string.sub, string.upper

local fields = {
    'id', 'name', 'owner', 'color', 'description', 'avatar',
    'members', 'ranks', 'balance', 'level', 'exp', 'points',
    'logs', 'open', 'created', 'tasks', 'upgrades', 'boosts', 'purchases', 'renamedAt',
}

for _, field in ipairs(fields) do
    local cap = upper(sub(field, 1, 1)) .. sub(field, 2)

    GANG['Get' .. cap] = function(self)
        return self[field]
    end

    GANG['Set' .. cap] = function(self, value)
        self[field] = value

        return self
    end
end

function gangs.new(data)
    data.members = data.members or {}
    data.logs = data.logs or {}
    data.ranks = data.ranks or {}
    data.tasks = data.tasks or {}
    data.upgrades = data.upgrades or {}
    data.boosts = data.boosts or {}
    data.purchases = data.purchases or {}
    data.contributions = data.contributions or {}

    data.balance = data.balance or 0
    data.level = data.level or 1
    data.exp = data.exp or 0
    data.points = data.points or data.exp

    data.description = data.description or ''
    data.color = data.color or config.defaultColor
    data.open = data.open ~= false
    data.created = data.created or os.time()

    return setmetatable(data, GANG)
end

function GANG:GetRanks()
    if self.ranks and #self.ranks > 0 then
        return self.ranks
    end

    return config.ranks
end

function gangs.getGang(id)
    return gangs.list[id]
end

function gangs.reindex()
    local index = {}

    for _, gang in pairs(gangs.list) do
        for sid in pairs(gang.members) do
            index[sid] = gang
        end

        local ids = gang.memberIDs
        if not ids then continue end

        for i = 1, #ids do
            index[ids[i]] = gang
        end
    end

    gangs.members = index
end

function gangs.getByMember(sid)
    return gangs.members[sid]
end

function GANG:GetMember(sid)
    return self.members[sid]
end

function GANG:IsMember(sid)
    return self.members[sid] ~= nil
end

function GANG:IsOwner(sid)
    return self.owner == sid
end

function GANG:GetMemberCount()
    return self.memberCount or table.Count(self.members)
end

function GANG:GetUpgradeLevel(id)
    return self.upgrades[id] or 0
end

function GANG:GetUpgradeValue(id)
    local level = self:GetUpgradeLevel(id)
    if level <= 0 then return 0 end

    return config.getUpgrade(id).levels[level].value
end

function GANG:GetLimit()
    if self.limit then
        return self.limit
    end

    return config.getLimit(self.level) + self:GetUpgradeValue(config.upgrades.MEMBERS)
end

function GANG:GetMaxBalance()
    return config.upgrades.baseMaxBalance + self:GetUpgradeValue(config.upgrades.VAULT)
end

function GANG:GetBoost(effect)
    local now = os.time()
    local mult = 1

    for i = 1, #self.boosts do
        local boost = self.boosts[i]
        if boost.effect == effect and boost.expires > now then
            mult = math.max(mult, boost.mult)
        end
    end

    return mult
end

function GANG:GetPurchaseCount(id, sid)
    local purchase = self.purchases[id]
    if not purchase then return 0 end

    if not sid then
        return purchase.count or 0
    end

    local member = purchase.players and purchase.players[sid]

    return member and member.count or 0
end

function GANG:GetPurchaseTime(id, sid)
    local purchase = self.purchases[id]
    if not purchase then return 0 end

    if not sid then
        return purchase.last or 0
    end

    local member = purchase.players and purchase.players[sid]

    return member and member.last or 0
end

function GANG:HasShopItem(id)
    return self:GetPurchaseCount(id) > 0
end

function GANG:CanBuyShopItem(id, sid)
    local item = config.getShopItem(id)
    if not item then
        return false, 'Товар не найден.'
    end

    local limit = item.limit
    if not limit then
        return true
    end

    local personal = limit.scope == 'player'
    local scoped = personal and sid or nil

    if personal and not sid then
        return false, 'Товар не найден.'
    end

    if limit.max and self:GetPurchaseCount(id, scoped) >= limit.max then
        return false, personal and 'Вы исчерпали лимит покупок этого товара.' or 'Банда уже купила этот товар.'
    end

    if limit.cooldown then
        local left = self:GetPurchaseTime(id, scoped) + limit.cooldown - os.time()

        if left > 0 then
            return false, 'Товар будет доступен через ' .. config.formatDuration(left) .. '.'
        end
    end

    return true
end

function GANG:GetSkin()
    if not self:HasShopItem(config.shop.SKIN) then return end

    return config.getShopItem(config.shop.SKIN).model
end

function GANG:IsSkinEnabled(sid)
    local member = self.members[sid]

    return member ~= nil and member.skin ~= false
end

function GANG:GetExtraProps(sid)
    return self:GetPurchaseCount(config.shop.PROPS, sid) * config.shop.propsPerBuy
end

function GANG:IsFull()
    return self:GetMemberCount() >= self:GetLimit()
end

function GANG:GetExpMax()
    return config.expToLevel(self.level)
end

function GANG:GetRank(id)
    local ranks = self:GetRanks()

    for i = 1, #ranks do
        local rank = ranks[i]
        if rank.id ~= id then continue end

        return rank
    end
end

local RANK_NAMES = {
    leader = 'Владелец',
    officer = 'Заместитель',
    member = 'Игрок',
}

function GANG:GetRankName(rank)
    if rank.name and rank.name ~= '' then
        return rank.name
    end

    return RANK_NAMES[rank.id] or rank.id
end

function GANG:GetMemberRankID(sid)
    local member = self.members[sid]

    return member and member.rank
end

function GANG:GetMemberRank(sid)
    local id = self:GetMemberRankID(sid)
    if not id then return end

    return self:GetRank(id)
end

function GANG:HasPermission(sid, permission)
    if self:IsOwner(sid) then
        return true
    end

    local rank = self:GetMemberRank(sid)
    if not rank then return false end

    return bit.band(rank.permissions, config.permissionBits[permission]) ~= 0
end

function GANG:CanTarget(sid, target)
    if sid == target then return false end
    if self:IsOwner(sid) then return true end
    if self:IsOwner(target) then return false end

    local rank = self:GetMemberRank(sid)
    local targetRank = self:GetMemberRank(target)
    if not rank or not targetRank then return false end

    return rank.order > targetRank.order
end

function GANG:CanAssignRank(sid, rank, allowSameRank)
    if self:IsOwner(sid) then return true end

    local current = self:GetMemberRank(sid)
    if not current then return false end

    return rank.order < current.order or (allowSameRank == true and rank.id == current.id)
end

function GANG:GetPublicData()
    return {
        id = self.id,
        name = self.name,
        color = self.color,
        avatar = self.avatar,
        owner = self.owner,
        level = self.level,
        open = self.open,
        memberCount = self:GetMemberCount(),
        limit = self:GetLimit(),
        memberIDs = table.GetKeys(self.members),
    }
end

function GANG:GetData()
    return {
        id = self.id,
        name = self.name,
        owner = self.owner,
        color = self.color,
        avatar = self.avatar,
        description = self.description,
        members = self.members,
        ranks = self.ranks,
        balance = self.balance,
        level = self.level,
        exp = self.exp,
        points = self.points,
        open = self.open,
        created = self.created,
        tasks = self.tasks,
        upgrades = self.upgrades,
        boosts = self.boosts,
        purchases = self.purchases,
        renamedAt = self.renamedAt,
    }
end

function GANG:GetSaveData()
    local data = self:GetData()
    data.contributions = self.contributions

    return data
end

for _, gang in pairs(gangs.list) do
    setmetatable(gang, GANG)
end

