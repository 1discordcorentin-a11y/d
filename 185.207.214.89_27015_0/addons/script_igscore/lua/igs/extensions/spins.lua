-- oink.industries
-- lua source: addons/script_igscore/lua/igs/extensions/spins.lua
local STORE_ITEM = FindMetaTable("IGSItem") or MT_IGSItem

if SERVER then
    function HexColor() return end
end

---@param name string
---@param color Color|GColor
---@param chance? number
local function createDrop(name, color, chance)
    chance = chance or 100
    return {
        name = name,
        color = color,
        chance = chance
    }
end

local rare, epic, legendary = HexColor('4B69FF'), HexColor('D32CE6'), HexColor('EAC159')

IGS.SPINS = {
    ['обычный'] = {
        color = HexColor('7E93FF'),
        price = 50,
        drops = {
            createDrop('rare_50rub', rare, 5),
            createDrop('rare_75k', rare, 30),
            createDrop('rare_vip_perma', rare, 10),
            createDrop('nothing', rare, 15),
            createDrop('rare_250rub', rare, 2),
            createDrop('rare_10rub', rare, 50),
            createDrop('rare_luckyfuel', rare, 15),
            createDrop('epic_1000rub', epic, 2),
            createDrop('epic_300k', epic, 10),
            createDrop('legendary_spinoraptor', legendary, 1),
        },
    },
    ['эпический'] = {
        color = HexColor('D063DD'),
        price = 200,
        drops = {
            createDrop('epic_1000rub', epic, 5),
            createDrop('epic_300k', epic, 55),
            createDrop('epic_random_craft', epic, 10),
            createDrop('epic_luckyfuel', epic, 20),
            createDrop('epic_100rub', epic, 20),
            createDrop('rare_250rub', rare, 15),
            createDrop('rare_75k', rare, 50),
            createDrop('rare_50rub', rare, 20),
            createDrop('legendary_spinoraptor', legendary, 2),
            createDrop('legendary_7kk', legendary, 5),
        },
    },
    ['легендарный'] = {
        color = HexColor('EAC159'),
        price = 500,
        drops = {
            createDrop('legendary_3500rub', legendary, 3),
            createDrop('legendary_7kk', legendary, 45),
            createDrop('legendary_spinoraptor', legendary, 10),
            createDrop('weapon_c4', legendary, 7),
            createDrop('legendary_subscription', legendary, 12),
            createDrop('rare_50rub', rare, 70),
            createDrop('rare_luckyfuel', rare, 60),
            createDrop('epic_random_craft', epic, 35),
            createDrop('epic_100rub', epic, 65),
            createDrop('epic_luckyfuel', epic, 50),
        }
    }
}

