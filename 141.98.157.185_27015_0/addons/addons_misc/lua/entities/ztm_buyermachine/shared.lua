-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ztm_buyermachine/shared.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Model = "models/zerochain/props_trashman/ztm_buyermachine.mdl"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Buyermachine"
ENT.Category = "Zeros Trashman"
ENT.RenderGroup = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "IsInserting")
    self:NetworkVar("Float", 0, "Money")
    self:NetworkVar("Int", 0, "BlockType")
    self:NetworkVar("Entity", 0, "MoneyEnt")
    self:NetworkVar("Int", 1, "PriceModify")
    if (SERVER) then
        self:SetIsInserting(false)
        self:SetMoney(0)
        self:SetBlockType(1)
        self:SetPriceModify(100)
    end
end


function ENT:OnPayoutButton(ply)
    local trace = ply:GetEyeTrace()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

    local lp = self:WorldToLocal(trace.HitPos)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30dbbc77b6f52097810ad6a55580bc1ff0a4c1b9c12944e727195be9e05e8c37

    if lp.x > -13 and lp.x < 13 and lp.y < 10 and lp.y > 9 and lp.z > 79 and lp.z < 85.3 then
        return true
    else
        return false
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370

