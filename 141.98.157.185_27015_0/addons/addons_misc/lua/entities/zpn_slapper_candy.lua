-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_slapper_candy.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

AddCSLuaFile()
DEFINE_BASECLASS("zpn_slapper_base")
ENT.Type                    = "anim"
ENT.Base                    = "zpn_slapper_base"
ENT.Model                   = "models/zerochain/props_pumpkinnight/zpn_slapper.mdl"
ENT.Spawnable               = true
ENT.AdminSpawnable          = false
ENT.PrintName               = "Slapper - Candy"
ENT.Category                = "Zeros PumpkinNight"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

ENT.MakeBounch = true
ENT.StealCandy = {
    min = 25,
    max = 150,
}
ENT.SkinValue = 1
ENT.OnTrigger = function(ent,ply)
    if CLIENT then
        zclib.Effect.ParticleEffect("zpn_candycorn_shot", ent:GetPos(), ent:GetAngles(), ent)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

