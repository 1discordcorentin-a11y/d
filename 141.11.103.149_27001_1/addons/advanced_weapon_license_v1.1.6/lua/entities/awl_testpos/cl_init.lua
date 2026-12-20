-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/entities/awl_testpos/cl_init.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d432b1b59ec095486fc9652104f727d9eaf6412226d18f96dc4abe2260c4844
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

function ENT:Draw()
    self:DrawModel()   
    self:SetColor(AWLicense.Colors["green"])
    self:SetRenderMode(RENDERMODE_TRANSALPHA)
    self:SetMaterial("models/wireframe")
end

