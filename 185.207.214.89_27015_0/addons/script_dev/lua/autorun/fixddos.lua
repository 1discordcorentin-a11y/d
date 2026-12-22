-- oink.industries
-- lua source: addons/script_dev/lua/autorun/fixddos.lua
local ENT = FindMetaTable("Entity")
local oldSetModelScale = ENT.SetModelScale

function ENT:SetModelScale( scale, deltaTime )
    if not IsValid( self ) then
        return
    end

    oldSetModelScale( self, scale, deltaTime )

    local min, max = self:OBBMins(), self:OBBMaxs()
    if min:Distance(max) > 12000 then
        print("This entity is way too big!")
        oldSetModelScale( self, 1, 0 )
    end
end
