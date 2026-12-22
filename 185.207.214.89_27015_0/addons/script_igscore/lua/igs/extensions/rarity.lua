-- oink.industries
-- lua source: addons/script_igscore/lua/igs/extensions/rarity.lua
local STORE_ITEM = FindMetaTable("IGSItem") or MT_IGSItem

if SERVER then 
    function HexColor() return end 
end

IGS.RARITY = {
    ['legendary'] = {
        clr = HexColor('F5B82E'),
        priority = 100
    },
    ['epic'] = {
        clr = HexColor('EF4444'),
        priority = 90,
    },
    ['mythic'] = {
        clr = HexColor('EC4899'),
        priority = 80
    },
    ['very_rare'] = {
        clr = HexColor('8B5CF6'),
        priority = 70
    },
    ['rare'] = {
        clr = HexColor('3B82F6'),
        priority = 60
    }
}

function STORE_ITEM:SetRarity(rarity)
    if !IGS.RARITY[rarity] then return self:SetMeta('rarity_priority', 0) end

    self:SetMeta("rarity", rarity)
    self:SetMeta('rarity_priority', IGS.RARITY[rarity].priority)
    return  self:SetHighlightColor(IGS.RARITY[rarity].clr)
end


