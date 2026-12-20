-- oink.industries
-- lua source: addons/noseatowning/lua/autorun/noseatowning.lua
local function patch()
    local meta = FindMetaTable("Entity")
    if not meta.isKeysOwnable or meta.__noSeatPatched then return end
    meta.__noSeatPatched = true

    local oldIsKeysOwnable = meta.isKeysOwnable

    function meta:isKeysOwnable()
        if IsValid(self) and self:GetClass() == "prop_vehicle_prisoner_pod" then
            return false
        end
        return oldIsKeysOwnable(self)
    end
end

hook.Add("DarkRPFinishedLoading", "NoSeatOwning", patch)
patch()
