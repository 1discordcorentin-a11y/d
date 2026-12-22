-- oink.industries
-- lua source: addons/gmodrp_content/lua/entities/ent_explosivegrenade/cl_init.lua
include('shared.lua')

/*---------------------------------------------------------
Draw
---------------------------------------------------------*/
function ENT:Draw()
    self.Entity:DrawModel()
end


/*---------------------------------------------------------
IsTranslucent
---------------------------------------------------------*/
function ENT:IsTranslucent()
    return true
end

