-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/shop/market_sh.lua
local gangs = vg.addons.gangs
local config = gangs.config

if SERVER then resource.AddSingleFile('materials/vorngames/radial/gang.png') end

config.shop.market = {
    {
        weapon = 'weapon_plasmanade',
        name = 'Плазменные гранаты',
        model = 'models/Items/AR2_Grenade.mdl',
        price = 2500,
        amount = 1,
    },
    {
        weapon = 'sanctum2_mine',
        name = 'Мины',
        model = 'models/weapons/w_slam.mdl',
        price = 2500,
        amount = 1,
    },
    {
        weapon = 'sanctum2_bc',
        name = 'Плазменные заряды',
        model = 'models/Items/AR2_Grenade.mdl',
        price = 2500,
        amount = 1,
    },
    {
        ammo = 'RPG_Round',
    },
}

local function check(ply)
    return ply:HasGangBlackMarket()
end

local function resolveAmmo(entry)
    if entry.ammo then return entry.ammo end

    local swep = weapons.GetStored(entry.weapon)
    local ammo = swep and swep.Primary and swep.Primary.Ammo

    if not isstring(ammo) or ammo == '' or ammo == 'none' or ammo == 'false' then return end

    return ammo
end

local function find(ammo)
    for _, data in ipairs(rp.ammoTypes) do
        if data.ammoType == ammo then return data end
    end
end

local function gate(entry)
    local ammo = resolveAmmo(entry)
    if not ammo then return end

    local data = find(ammo)

    if not data then
        if not entry.name then return end

        data = {
            ammoType = ammo,
            name = entry.name,
            model = entry.model,
            price = entry.price,
            amountGiven = entry.amount,
        }

        rp.ammoTypes[#rp.ammoTypes + 1] = data
    end

    data.customCheck = check
    data.CustomCheckFailMsg = 'GangMarketRequired'
end

local function setup()
    for _, entry in ipairs(config.shop.market) do
        gate(entry)
    end
end

function gangs.getMarketAmmo()
    if not rp or not rp.ammoTypes then return {} end

    setup()

    local result, seen = {}, {}
    for _, entry in ipairs(config.shop.market) do
        local ammo = resolveAmmo(entry)
        if ammo and not seen[ammo] then
            local data = find(ammo)
            if data then
                seen[ammo] = true
                result[#result + 1] = data
            end
        end
    end

    return result
end

gangs:Hook('OnGamemodeLoaded', setup)
gangs:Hook('InitPostEntity', setup)

if rp and rp.ammoTypes then
    setup()
end

