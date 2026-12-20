-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/entities/realistic_police_jailpos/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0ac1303276eb2ecb75b2cc404b27ca3e7a42ac865721061dd7a7545c2af2ab46
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0ac1303276eb2ecb75b2cc404b27ca3e7a42ac865721061dd7a7545c2af2ab46
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a0c4b63763c6e2371636b05178eeeea74bd9af5300d20527dfb3b5fb1057670
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b

function ENT:Draw()
    self:DrawModel()   
    self:SetColor(Realistic_Police.Colors["green"])
    self:SetRenderMode(RENDERMODE_TRANSALPHA)
    self:SetMaterial("models/wireframe")
end

