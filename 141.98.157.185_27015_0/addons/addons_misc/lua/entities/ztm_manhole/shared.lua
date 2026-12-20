-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ztm_manhole/shared.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Model = "models/zerochain/props_trashman/ztm_manhole.mdl"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Manhole"
ENT.Category = "Zeros Trashman"
ENT.RenderGroup = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Trash")
    self:NetworkVar("Bool", 0, "IsClosed")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347

    if (SERVER) then
        self:SetTrash(0)
        self:SetIsClosed(true)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370

