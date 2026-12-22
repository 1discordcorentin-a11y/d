-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/pp_ammo_crate/cl_init.lua
include("shared.lua")

local bottomMaterial = Material("models/props_c17/metalladder003")
local stockModel = "models/items/ammocrate_smg1.mdl"

function ENT:Draw()
    self:DrawModel()

    if string.lower(self:GetModel() or "") ~= stockModel then return end
    local mins, maxs = self:GetModelBounds()
    local scale = self:GetModelScale()
    local z = mins.z + 0.25
    local a = self:LocalToWorld(Vector(mins.x + 0.5, mins.y + 0.5, z) * scale)
    local b = self:LocalToWorld(Vector(mins.x + 0.5, maxs.y - 0.5, z) * scale)
    local c = self:LocalToWorld(Vector(maxs.x - 0.5, maxs.y - 0.5, z) * scale)
    local d = self:LocalToWorld(Vector(maxs.x - 0.5, mins.y + 0.5, z) * scale)
    render.SetMaterial(bottomMaterial)
    render.DrawQuad(a, b, c, d, self:GetColor())
end

