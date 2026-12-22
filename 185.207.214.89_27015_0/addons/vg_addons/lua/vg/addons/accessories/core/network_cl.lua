-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/accessories/core/network_cl.lua
local a = vg.accessories
local parts = {}
local playerActions = {buy = true, sell = true, equip = true, unequip = true, position = true}
local function sendRequest(action, id, write)
    if not a.ready or util.NetworkStringToID("vg_acc_action") == 0 then return false end
    net.Start("vg_acc_action")
    net.WriteString(action)
    net.WriteString(id or "")
    if write then write() end
    net.SendToServer()
    return true
end

function a.request(action, id, pos, quote)
    if not playerActions[action] then return false end
    local trade = action == "buy" or action == "sell"
    if trade and (not quote or not isnumber(quote.amount) or not isbool(quote.donate)) then return false end
    return sendRequest(action, id, function()
        net.WriteVector(pos or a.getOffset(LocalPlayer(), id))
        if trade then
            net.WriteUInt(quote.amount, 32)
            net.WriteBool(quote.donate)
        end
    end)
end

function a.adminRequest(action, id, data)
    if not a.canManage(LocalPlayer()) then return false end
    if action == "save" or action == "saveLegacy" then data = a.packItem(data) end
    return sendRequest(action, id, function()
        net.WriteString(util.TableToJSON(data or {}))
    end)
end

net.Receive("vg_acc_state", function()
    local index, count, size = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16)
    if index == 1 then parts = {} end
    parts[index] = net.ReadData(size)
    if index ~= count then return end
    local decoded = util.Decompress(table.concat(parts))
    parts = {}
    local data = decoded and util.JSONToTable(decoded, false, true)
    local ply = LocalPlayer()
    if not data or not IsValid(ply) then return end
    if data.settings then
        a.settings = data.settings
        a.buffaloAvailable = data.buffaloAvailable == true
        local overrides = {}
        for id, item in pairs(data.custom or {}) do
            overrides[id] = item and a.unpackItem(item) or false
        end
        a.rebuildCatalog(overrides, data.workshopPriceMultiplier)
        local legacy = {}
        for id, item in pairs(data.legacy or {}) do
            legacy[id] = a.unpackItem(item)
        end
        for _, id in ipairs(data.hiddenLegacy or {}) do legacy[id] = false end
        a.legacyOverrides = legacy
        if rp and rp.hats and rp.hats.SetWardrobeOverrides then rp.hats.SetWardrobeOverrides(legacy) end
    end
    local slots = {}
    for cat, slot in pairs(data.slots or {}) do
        slots[cat] = {id = slot.id, pos = Vector(unpack(slot.pos))}
    end
    ply.vgAccessorySlots = slots
    ply.vgAccessoryPaid = data.paid or {}
    ply.vgAccessoryOffsets = {}
    for id, pos in pairs(data.offsets or {}) do
        ply.vgAccessoryOffsets[id] = Vector(unpack(pos))
    end
    ply.vgAccessoryOwned = {}
    for id in pairs(ply.vgAccessoryPaid) do ply.vgAccessoryOwned[id] = true end
    if data.settings then
        a.ready = true
        a.syncFailed = false
        timer.Remove("vg.accessories.awaitSync")
    end
    hook.Run("VGAccessoriesChanged")
end)

net.Receive("vg_acc_result", function()
    local action, id, ok, message = net.ReadString(), net.ReadString(), net.ReadBool(), net.ReadString()
    hook.Run("VGAccessoriesResult", action, id, ok, message)
end)

function a.refresh()
    if timer.Exists("vg.accessories.awaitSync") then return end
    a.syncFailed = false
    local attempt = 0
    local function requestState()
        if attempt == 32 then
            timer.Remove("vg.accessories.awaitSync")
            if not a.ready then
                a.syncFailed = true
                hook.Run("VGAccessoriesChanged")
            end
            return
        end
        attempt = attempt + 1
        if not IsValid(LocalPlayer()) or util.NetworkStringToID("vg_acc_sync") == 0 or util.NetworkStringToID("vg_acc_action") == 0 then return end
        if (attempt - 1) % 4 ~= 0 then return end
        net.Start("vg_acc_sync")
        net.SendToServer()
    end
    timer.Create("vg.accessories.awaitSync", 0.5, 32, requestState)
    requestState()
end

hook.Add("InitPostEntity", "vg.accessories.sync", a.refresh)
hook.Add("VGAccessoriesWorkshopLoaded", "vg.accessories.catalog", function()
    if not a.ready then return end
    a.rebuildCatalog()
    hook.Run("VGAccessoriesChanged")
end)
if IsValid(LocalPlayer()) then a.refresh() end

