-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_ghost/shared.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Model = "models/zerochain/props_pumpkinnight/zpn_ghost.mdl"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Ghost"
ENT.Category = "Zeros PumpkinNight"
ENT.RenderGroup = RENDERGROUP_OPAQUE
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "MonsterHealth")
    self:NetworkVar("Int", 1, "Candy")
    self:NetworkVar("Int", 2, "ActionState")
    self:NetworkVar("Vector", 0, "TargetPos")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

    if SERVER then
        self:SetCandy(0)
        self:SetActionState(0)
        self:SetTargetPos(Vector(0, 0, 0))
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

