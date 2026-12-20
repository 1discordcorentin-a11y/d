-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_boss/shared.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Model = "models/zerochain/props_pumpkinnight/zpn_pumpkinboss.mdl"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Boss"
ENT.Category = "Zeros PumpkinNight"
ENT.RenderGroup = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

function ENT:SetupDataTables()
    self:NetworkVar( "Int", 0, "MonsterHealth" )
    self:NetworkVar( "Int", 1, "ActionState" )
    self:NetworkVar( "Int", 2, "Shield" )
    self:NetworkVar("Int", 3, "MonsterMaxHealth")
    self:NetworkVar( "Vector", 0, "TargetPos" )

    if SERVER then
        self:SetActionState(-1)
        self:SetTargetPos(Vector(0,0,0))
        self:SetShield(0)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

