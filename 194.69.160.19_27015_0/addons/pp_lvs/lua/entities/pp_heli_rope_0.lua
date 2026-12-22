-- oink.industries
-- lua source: addons/pp_lvs/lua/entities/pp_heli_rope.lua
AddCSLuaFile()
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Corde d'hélicoptère"
ENT.Spawnable=false
ENT.DoNotDuplicate=true
function ENT:SetupDataTables()
    self:NetworkVar("Entity",0,"Helicopter")
    self:NetworkVar("Entity",1,"Traveller")
    self:NetworkVar("Vector",0,"Anchor")
    self:NetworkVar("Vector",1,"LocalAnchor")
    self:NetworkVar("Vector",2,"LocalGuide")
end
function ENT:Initialize()
    self:SetModel("models/props_junk/PopCan01a.mdl")
    self:SetMoveType(MOVETYPE_NONE) self:SetSolid(SOLID_OBB)
    self:SetCollisionBounds(Vector(-8,-8,0),Vector(8,8,96))
    self:EnableCustomCollisions(true)
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER) self:DrawShadow(false)
    if SERVER then self:SetUseType(SIMPLE_USE) end
end

function ENT:TestCollision(start,delta,isbox)
    if isbox then return false end
    local pos,normal,fraction=util.IntersectRayWithOBB(start,delta,self:GetPos(),angle_zero,
        Vector(-8,-8,0),Vector(8,8,96))
    if pos then return {HitPos=pos,Normal=normal,Fraction=fraction} end
    return false
end
if SERVER then
    function ENT:Use(p)
        if PPAirMobility then PPAirMobility.StartClimb(self,p) end
    end
    function ENT:OnRemove()
        if PPAirMobility then PPAirMobility.RopeRemoved(self) end
    end
else
    local mat=Material("cable/cable2")
    function ENT:RenderEndpoints()
        local heli=self:GetHelicopter()
        if IsValid(heli) then
            return heli:LocalToWorld(self:GetLocalAnchor()),heli:LocalToWorld(self:GetLocalGuide())
        end
        return self:GetAnchor(),self:GetAnchor()
    end
    function ENT:UpdateRopeBounds()
        local a,g=self:RenderEndpoints()
        local b=self:GetPos()
        self:SetRenderBoundsWS(Vector(math.min(a.x,g.x,b.x)-16,math.min(a.y,g.y,b.y)-16,math.min(a.z,g.z,b.z)-16),
            Vector(math.max(a.x,g.x,b.x)+16,math.max(a.y,g.y,b.y)+16,math.max(a.z,g.z,b.z)+16))
    end
    function ENT:Draw()
        if self:GetNWBool("PP_RopeStabilizing",false) then return end
        local a,g=self:RenderEndpoints()
        self:UpdateRopeBounds()
        render.SetMaterial(mat)

        render.DrawBeam(a,g,2,0,a:Distance(g)/64,color_white)
        render.DrawBeam(g,self:GetPos()+Vector(0,0,4),2,0,g:Distance(self:GetPos())/64,color_white)
    end
    function ENT:Think()
        self:UpdateRopeBounds()
    end
end

