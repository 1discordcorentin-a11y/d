-- oink.industries
-- lua source: addons/gmodrp_content/lua/entities/thrown_kunai/shared.lua
ENT.Type 			= "anim"
ENT.Spawnable			= false
ENT.AdminOnly = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true

if SERVER then
AddCSLuaFile("shared.lua")

function ENT:Initialize()
    self:SetModel("models/naki/nsuns4/weapons/minato_kunai.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self.Entity:SetMoveType(MOVETYPE_VPHYSICS)
    self.Entity:SetSolid(SOLID_VPHYSICS)
    local phys = self.Entity:GetPhysicsObject()
    if (phys:IsValid()) then
        phys:Wake()
        phys:SetMass(10)
    end
    self.InFlight = true
    self:GetPhysicsObject():SetMass(2)
    self:GetPhysicsObject():SetAngleVelocity(Vector(0,0,math.random(-90,90)*1.5))
    self.CanTool = false
end
function ENT:Think()
    if not IsValid(self) then return end
    if not IsValid(self.Entity) then return end
    self.lifetime = self.lifetime or CurTime() + 0.07
    if CurTime() > self.lifetime then
        self:Remove()
    end
end
function ENT:Disable()
    self:GetPhysicsObject():EnableGravity(true)
    self.PhysicsCollide = function() end
    self.lifetime = CurTime() + 3
    self.InFlight = false
    self.Entity:SetCollisionGroup(COLLISION_GROUP_WEAPON)
end

function ENT:PhysicsCollide(data, phys)
    local damager
    if  IsValid(self.Owner) then
        damager = self.Owner
        else
        damager = self.Entity
        return
    end
    local Ent = data.HitEntity
    if !(Ent:IsValid() or Ent:IsWorld()) then return end
    if Ent:IsWorld() and self.InFlight then
            if data.Speed > 500 then
                local tr = util.TraceLine( {
                    start = self:GetPos(),
                    endpos = self:GetPos() + self:GetVelocity()*500,
                    filter = {self,self.Owner},
                    mask = MASK_SHOT_HULL
                } )
                if tr.Hit then
                    if tr.Entity:IsNPC() || tr.Entity:IsPlayer() then
                        self:EmitSound( "Weapon_Knife.Stab" )
                    else
                        self:EmitSound( "Weapon_Knife.HitWall" )
                    end
                end
                self:SetPos(data.HitPos - self:GetUp() * 10)
                self:SetAngles(self.Entity:GetAngles())
                self:GetPhysicsObject():EnableMotion(false)
            end
            self:Disable()
    elseif Ent.Health then
        if not(Ent:IsPlayer() or Ent:IsNPC() or Ent:GetClass() == "prop_ragdoll") then
            self:Disable()
        end
        if (Ent:IsPlayer() or Ent:IsNPC()) then
            self:Disable()
            self.Entity:GetPhysicsObject():SetVelocity(data.OurOldVelocity / 8)
            Ent:TakeDamage(100, damager, self.Entity)
        end
    end
    self.Entity:SetOwner(NUL)
end
end
if CLIENT then
    function ENT:Draw()
        self.Entity:DrawModel()
    end
end

