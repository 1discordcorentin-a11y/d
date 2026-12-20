-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ztm_trashbag/shared.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Model = "models/zerochain/props_trashman/ztm_trashbag.mdl"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Trashbag"
ENT.Category = "Zeros Trashman"
ENT.RenderGroup = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Trash")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347

    if (SERVER) then
        self:SetTrash(100)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 371555c605680fcdec023a8b416c9f85d091e03e36598cae7da24ffa4f511f0f

