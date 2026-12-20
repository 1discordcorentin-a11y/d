-- oink.industries
-- lua source: addons/tools/lua/weapons/gmod_tool/stools/nocollideworld.lua
TOOL.Category   = "Construction"
TOOL.Name       = "#No Collide World"
TOOL.Command    = nil
TOOL.ConfigName = ""

if CLIENT then
    language.Add("Tool.nocollideworld.name", "No Collide World")
    language.Add("Tool.nocollideworld.desc", "Make a prop not collide with anything, including the world")
    language.Add("Tool.nocollideworld.0", "Left click on an object to make it not collide with anything. Right click to return an object to normal.")
end

local function CanModifyEntity(ply, ent)
    if not IsValid(ent) then return false end
    if ent:IsWorld() or ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() then return false end
    if ent:CreatedByMap() then return false end
    if (ent:GetPersistent() or ent.PermaProps or ent:GetNWBool("PermaProps")) and (not IsValid(ply) or not ply:IsSuperAdmin()) then
        return false
    end
    return true
end

function TOOL:LeftClick(trace)
    local ent = trace and trace.Entity
    local ply = self:GetOwner()
    if not CanModifyEntity(ply, ent) then return false end

    if CLIENT then return true end

    local PhysObj = ent:GetPhysicsObject()
    if not IsValid(PhysObj) then return false end

    if ent:GetCollisionGroup() ~= COLLISION_GROUP_WORLD or PhysObj:IsCollisionEnabled() then
        ent:SetCollisionGroup(COLLISION_GROUP_WORLD)
        ent.CollisionGroup = COLLISION_GROUP_WORLD
        PhysObj:EnableCollisions(false)
    end

    return true
end

function TOOL:RightClick(trace)
    local ent = trace and trace.Entity
    local ply = self:GetOwner()
    if not CanModifyEntity(ply, ent) then return false end

    if CLIENT then return true end

    local PhysObj = ent:GetPhysicsObject()
    if not IsValid(PhysObj) then return false end

    if ent:GetCollisionGroup() == COLLISION_GROUP_WORLD or not PhysObj:IsCollisionEnabled() then
        ent:SetCollisionGroup(COLLISION_GROUP_NONE)
        ent.CollisionGroup = COLLISION_GROUP_NONE
        PhysObj:EnableCollisions(true)
    end

    return true
end

