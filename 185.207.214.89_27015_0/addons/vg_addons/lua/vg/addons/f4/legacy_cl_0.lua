-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/legacy_cl.lua
if not GAMEMODE then return end

local a = vg.accessories
local legacy = {}
a.legacy = legacy
local items = {}
local source, workshop, revision
local commands = {buy = 'buyapparel', equip = 'setapparel', unequip = 'removeapparel'}
local pending

function legacy.list()
    if not rp.hats or not rp.hats.List then return items end
    if source == rp.hats.List and workshop == a.workshop and revision == rp.hats.wardrobeRevision then return items end
    source, workshop, revision = rp.hats.List, a.workshop, rp.hats.wardrobeRevision
    items = {}
    for uid in pairs(source) do
        local id = 'rp_hat_' .. uid
        items[id] = rp.hats.GetWardrobeItem(id)
    end
    return items
end

function legacy.get(id)
    return legacy.list()[id]
end

function legacy.ready()
    local ply = LocalPlayer()
    return IsValid(ply) and cmd and cmd.Run and util.NetworkStringToID('cmd.Run') ~= 0
        and ply:GetNetVar('OwnedApparel') ~= nil and ply:GetNetVar('ActiveApparel') ~= nil
end

function legacy.owned(ply, item)
    return IsValid(ply) and item and ply:HasApparel(item.legacyUID) == true
end

function legacy.equipped(ply, item)
    local hat = item and rp.hats.List[item.legacyUID]
    if not IsValid(ply) or not hat or ply:GetApparel()[hat.type] ~= hat.UID then return false end
    local slots = a.getSlots(ply)
    for category in pairs(rp.hats.VGCategories(hat)) do
        if slots[category] then return false end
    end
    return true
end

function legacy.request(action, item, offer)
    local command = commands[action]
    if not command or not legacy.ready() or not item or legacy.get(item.id) ~= item or pending then return false end
    local ply = LocalPlayer()
    local owned, equipped = legacy.owned(ply, item), legacy.equipped(ply, item)
    if action == 'buy' then
        if owned or not offer or offer.amount ~= item.price or offer.donate ~= false or not ply:CanAfford(item.price) then return false end
    elseif not owned or (action == 'unequip') ~= equipped then
        return false
    end
    pending = {action = action, item = item}
    timer.Create('vg.f4.awaitApparel', 8, 1, function()
        pending = nil
        hook.Run('VGAccessoriesResult', action, item.id, false, 'Сервер не подтвердил операцию')
    end)
    cmd.Run(command, item.legacyUID, action == 'buy' and offer.amount or nil)
    return true
end

local function acknowledge()
    if not pending then return end
    local action, item, ply = pending.action, pending.item, LocalPlayer()
    if (action == 'unequip') == legacy.equipped(ply, item) then return end
    if action == 'buy' and not legacy.owned(ply, item) then return end
    pending = nil
    timer.Remove('vg.f4.awaitApparel')
    hook.Run('VGAccessoriesResult', action, item.id, true, '')
end

local function apparelChanged(ply)
    if ply ~= LocalPlayer() then return end
    acknowledge()
    hook.Run('VGAccessoriesChanged')
end

hook.Add('RPActiveApparelChanged', 'vg.f4.apparel', apparelChanged)
hook.Add('RPOwnedApparelChanged', 'vg.f4.apparel', apparelChanged)
hook.Add('VGAccessoriesChanged', 'vg.f4.confirmApparel', acknowledge)

