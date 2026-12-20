-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/entities/realistic_police_camera/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "RptCam" )
    self:NetworkVar( "String", 1, "RptRotate" )
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function ENT:Draw()
    self:DrawModel()   
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a44959cdfc90fd50eb394e27e47f1a3ee73aa3103c6127417360e260f42f9bc

