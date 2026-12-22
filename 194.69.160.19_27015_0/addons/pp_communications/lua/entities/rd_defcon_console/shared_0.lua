-- oink.industries
-- lua source: addons/pp_communications/lua/entities/rd_defcon_console/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Console des statuts"
ENT.Author = "Projet Patate"
ENT.Category = "Projet Patate"
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:StatusProjection(view)
    local angles = self:GetAngles()
    angles:RotateAroundAxis(angles:Forward(), 90)
    angles:RotateAroundAxis(angles:Right(), -90)
    local normal = angles:Up()
    local bounds = self:OBBMaxs()
    local anchor = self:LocalToWorld(Vector(0, 0, bounds.z - 14))
    local depth = math.max(math.abs(self:OBBMins().x), math.abs(bounds.x)) + 2
    local position = anchor + normal * depth
    if view and normal:Dot(view - position) <= 0 then return end
    return position, angles, .036, normal
end

