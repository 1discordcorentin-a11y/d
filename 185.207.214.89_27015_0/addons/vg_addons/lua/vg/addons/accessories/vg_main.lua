-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/accessories/vg_main.lua
vg.accessories = vg.accessories or {}
local a = vg.accessories
local head = "ValveBiped.Bip01_Head1"
local spine = "ValveBiped.Bip01_Spine"

a.categories = {
    hats = {name = "Головные уборы", targetBone = head},
    glasses = {name = "Очки", targetBone = head},
    masks = {name = "Маски", targetBone = head},
    neck = {name = "На шею", targetBone = spine},
    spine = {name = "На спину", targetBone = spine},
    pets = {name = "Питомцы", targetBone = spine}
}
a.rarities = {
    {name = "Обычный", color = Color(173, 176, 184)},
    {name = "Необычный", color = Color(116, 212, 142)},
    {name = "Редкий", color = Color(93, 168, 246)},
    {name = "Эпический", color = Color(192, 143, 248)},
    {name = "Легендарный", color = Color(250, 197, 103)}
}
a.settings = a.settings or {sell_multiplier = 0.5, draw_distance = 715, workshop = true}
a.workshop = a.workshop or {}
local catalog = a.getStored and a.getStored() or {}

function a.getStored()
    return catalog
end

function a.get(id)
    return catalog[id]
end

function a.canManage(ply)
    return IsValid(ply) and isfunction(ply.IsServerStaff) and ply:IsServerStaff() == true
end

function a.isAvailable(item)
    return item.model ~= "models/sal/buffalo.mdl" or a.buffaloAvailable == true
end

function a.isClassicScarfCopy(item)
    return item.id == "ws_scarf01" and item.model == "models/sal/acc/fix/scarf01.mdl"
end

local workshopPrices = {hats = 990, masks = 1990, glasses = 490, neck = 490, spine = 2450, pets = 1790}

function a.getWorkshopPriceMultiplier()
    return GetHostName():lower():find("magicrp", 1, true) and 3 or 1
end

function a.getWorkshopPrice(category)
    return workshopPrices[category] * a.workshopPriceMultiplier
end

function a.rebuildCatalog(overrides, multiplier)
    a.catalogOverrides = overrides or a.catalogOverrides or {}
    table.Empty(catalog)
    a.workshopPriceMultiplier = multiplier or a.getWorkshopPriceMultiplier()
    for id, item in pairs(a.workshop) do
        item.price = a.getWorkshopPrice(item.category)
        if a.settings.workshop and a.isAvailable(item) then catalog[id] = item end
    end
    for id, item in pairs(a.catalogOverrides) do
        if item and a.workshop[id] and not item.customPrice then
            item.price = a.getWorkshopPrice(item.category)
            item.isDonate = true
        end
        catalog[id] = item and a.isAvailable(item) and item or nil
    end
end

function a.packItem(item)
    local data = table.Copy(item)
    local p, r = item.pos or vector_origin, item.ang or angle_zero
    data.pos = {p.x, p.y, p.z}
    data.ang = {r.p, r.y, r.r}
    if item.shape then data.shape = {item.shape.x, item.shape.y, item.shape.z} end
    local c = item.color or color_white
    data.color = {c.r, c.g, c.b}
    return data
end

function a.unpackItem(data)
    local item = table.Copy(data)
    item.pos = Vector(unpack(data.pos))
    item.ang = Angle(unpack(data.ang))
    if data.shape then item.shape = Vector(unpack(data.shape)) end
    item.color = Color(unpack(data.color))
    return item
end

function a.getSlots(ply)
    if not IsValid(ply) then return {} end
    if SERVER or (ply == LocalPlayer() and a.ready) then return ply.vgAccessorySlots or {} end
    local slots = {}
    for category in pairs(a.categories) do
        local id = ply:GetNW2String("vg_acc_" .. category, "")
        if id ~= "" then
            slots[category] = {id = id, pos = ply:GetNW2Vector("vg_acc_offset_" .. category)}
        end
    end
    return slots
end

function a.hasItem(ply, id)
    return IsValid(ply) and ply.vgAccessoryOwned ~= nil and ply.vgAccessoryOwned[id] == true
end

function a.getOffset(ply, id)
    if IsValid(ply) and ply.vgAccessoryOffsets then return ply.vgAccessoryOffsets[id] or vector_origin end
    return vector_origin
end

function a.isEquipped(ply, id)
    local item = catalog[id]
    if not item then return false end
    local slot = a.getSlots(ply)[item.category]
    return slot ~= nil and slot.id == id
end

function a.getRefund(ply, item)
    if not item or not item.canSell or item.isDonate or not a.hasItem(ply, item.id) then return nil end
    local paid = ply.vgAccessoryPaid and ply.vgAccessoryPaid[item.id]
    if not paid or paid < 0 then return nil end
    return math.floor(math.min(paid, item.price) * a.settings.sell_multiplier)
end

