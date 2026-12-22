-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/weaponselector/core/core_cl.lua
local weaponselector = vg.addons.weaponselector

local categories = {'Строительство', 'Ролеплей', 'Другое', 'Оружие'}

local weaponMap = {
    weapon_physgun = {name = 'Физ-Ган', slot = 1},
    weapon_physcannon = {name = 'Гравити-Ган', slot = 1},
    weapon_fists = {name = 'Кулаки', slot = 1},
    gmod_tool = {name = 'Тулган', slot = 1},
    keys = {name = 'Ключи', slot = 2},
    weapon_rpg = {name = 'RPG', slot = 3},
    weapon_crossbow = {name = 'Crossbow', slot = 3},
    weapon_crowbar = {name = 'Монтировка', slot = 3},
    weapon_slam = {name = 'SLAM', slot = 3},
    weapon_stunstick = {name = 'Stunstick', slot = 3},
}

weaponselector.categories = categories

local function getSlot(wep)
    if wep.GetSwitcherSlot then
        wep.Slot = wep:GetSwitcherSlot()
    end

    local data = weaponMap[wep:GetClass()]

    return data and data.slot or wep.Slot and math.Clamp(wep.Slot, 1, 4) or 2
end

function weaponselector.getName(wep)
    local data = weaponMap[wep:GetClass()]

    return data and data.name or wep.PrintName or wep:GetClass()
end

function weaponselector.loadWeapons()
    local byCategory, byOrder = {}, {}
    local weapons = LocalPlayer():GetWeapons()

    for slot in ipairs(categories) do
        byCategory[slot] = {}

        for _, wep in ipairs(weapons) do
            if getSlot(wep) ~= slot then continue end

            table.insert(byCategory[slot], wep)
            table.insert(byOrder, wep)
        end
    end

    weaponselector.byCategory = byCategory
    weaponselector.byOrder = byOrder
end

function weaponselector.open()
    local frame = weaponselector.frame

    local unchanged = IsValid(frame) and frame.count == #weaponselector.byOrder
    if unchanged then
        for i, wep in ipairs(weaponselector.byOrder) do
            if frame.weapons[i] ~= wep then
                unchanged = false
                break
            end
        end
    end

    if unchanged then
        frame:Open()
        return
    end

    if IsValid(frame) then
        frame:Remove()
    end

    frame = vgui.Create('vg.weaponselector.frame')
    frame:ParentToHUD()
    frame:Build()
    frame:Open()

    weaponselector.frame = frame
end

function weaponselector.close()
    if not IsValid(weaponselector.frame) then return end

    weaponselector.frame:Remove()
end

local function scroll(delta)
    local byOrder = weaponselector.byOrder
    local index = (table.KeyFromValue(byOrder, weaponselector.selected) or 0) + delta

    if not byOrder[index] then
        index = delta == 1 and 1 or #byOrder
    end

    weaponselector.selected = byOrder[index]
end

local function selectSlot(slot)
    local weapons = weaponselector.byCategory[slot]
    if not weapons[1] then return end

    local index = table.KeyFromValue(weapons, weaponselector.selected)

    weaponselector.selected = weapons[index and index + 1] or weapons[1]
end

local lastWeapon, currentWeapon

weaponselector:Hook('Think', function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local active = ply:GetActiveWeapon()
    if not IsValid(active) or active == currentWeapon then return end

    if IsValid(currentWeapon) then lastWeapon = currentWeapon end
    currentWeapon = active
end)

local function switchWeapon(wep)
    if LocalPlayer():GetActiveWeapon() == wep then return end

    input.SelectWeapon(wep)
    surface.PlaySound('buttons/lightswitch2.wav')
end

weaponselector:Hook('HUDShouldDraw', function(name)
    if name == 'CHudWeaponSelection' then return false end
end)

local lastSound = 0

weaponselector:Hook('PlayerBindPress', function(ply, bind, pressed)
    if not pressed then return end
    if not ply:Alive() then return end
    if #ply:GetWeapons() == 0 then return end

    local active = ply:GetActiveWeapon()
    if IsValid(active) and active.SWBWeapon and active.dt and active.dt.State == SWB_AIMING and active.AdjustableZoom then return end

    if hook.Call('SuppressWeaponSwitcher', nil, ply, bind, pressed) then return end

    local opened = IsValid(weaponselector.frame)

    if bind == '+attack' and opened then
        weaponselector.close()

        local selected = weaponselector.selected
        if IsValid(selected) and selected ~= active then
            switchWeapon(selected)
        end

        return true
    end

    if bind == 'phys_swap' then
        weaponselector.close()
        return
    end

    local slot = tonumber(string.match(bind, '^slot(%d+)$'))
    local inv = bind == 'invprev' or bind == 'invnext'

    if not slot and not inv and bind ~= 'lastinv' then return end
    if slot and not categories[slot] then return end
    if ply:KeyDown(IN_ATTACK) then return end

    weaponselector.loadWeapons()

    if bind == 'lastinv' then
        if not IsValid(lastWeapon) then return end

        weaponselector.close()
        switchWeapon(lastWeapon)
        weaponselector.selected = lastWeapon
        return true
    elseif not opened then
        weaponselector.selected = active

        if slot then
            selectSlot(slot)
        else
            scroll(bind == 'invprev' and -1 or 1)
        end
    elseif slot then
        selectSlot(slot)
    else
        scroll(bind == 'invprev' and -1 or 1)
    end

    weaponselector.open()

    if lastSound > SysTime() - 0.05 then return true end

    surface.PlaySound('garrysmod/ui_hover.wav')
    lastSound = SysTime()
    return true
end)

