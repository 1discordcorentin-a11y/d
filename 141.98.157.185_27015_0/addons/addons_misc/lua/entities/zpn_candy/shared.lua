-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_candy/shared.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Candy"
ENT.Category = "Zeros PumpkinNight"
ENT.RenderGroup = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

function ENT:SetupDataTables()
    self:NetworkVar("Int", 1, "Candy")
    self:NetworkVar("Bool", 0, "DisplayCandy")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

    if SERVER then
        self:SetCandy(5)
        self:SetDisplayCandy(false)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45

