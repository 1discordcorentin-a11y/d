-- oink.industries
-- lua source: addons/rp_bar/lua/entities/rp_bar_supply.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Запас алкоголя"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.RemoveOnJobChange = true
ENT.IsBarSupply = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DrinkKind = "beer"

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Stock")
    self:NetworkVar("Entity", 0, "owning_ent")
end

function ENT:Initialize()
    if CLIENT then return end
    self:SetModel(RPBar.Path .. self.DrinkKind .. "_supply.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    self:SetStock(RPBar.Supplies[self.DrinkKind].refill)
    if IsValid(self.ItemOwner) and self.CPPISetOwner then self:CPPISetOwner(self.ItemOwner) end
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:SetMass(8) phys:EnableMotion(false) end
end

function ENT:PhysgunPickup(ply)
    return ply == self:Getowning_ent() or ply == self.ItemOwner
end

function ENT:GravGunPickupAllowed()
    return false
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
    end
    function ENT:DrawTranslucent()
        RPBar.DrawStock(self, true)
    end
    return
end

function ENT:CanRefill(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or ply:InVehicle() or not RPBar.CanWork(ply) then return false end
    local owner = self:Getowning_ent()
    return (not IsValid(owner) or owner == ply) and ply:GetPos():DistToSqr(self:GetPos()) <= 140*140
end

function ENT:Refill(station, ply)
    if not self:CanRefill(ply) or self.BarCarrier ~= ply or not self:IsPlayerHolding() then return false end
    if not IsValid(station) or not station.IsBarStation or station.DrinkKind ~= self.DrinkKind then return false end
    if IsValid(station:GetOperator()) or not station:ValidOperator(ply, self) then return false end
    local pos = station:LocalToWorld(Vector(0, -4, 48))
    if self:WorldSpaceCenter():DistToSqr(pos) > 36*36 then return false end
    local tr = util.TraceLine({start = self:WorldSpaceCenter(), endpos = pos, filter = {self, ply}})
    if tr.Hit and tr.Entity ~= station then return false end
    local amount = math.min(self:GetStock(), RPBar.Supplies[self.DrinkKind].capacity - station:GetStock())
    if amount <= .001 then return false end
    station:SetStock(station:GetStock() + amount)
    self:SetStock(math.max(0, self:GetStock() - amount))
    station:EmitSound("items/ammo_pickup.wav", 60, 90)
    if self:GetStock() <= .001 then
        DropEntityIfHeld(self)
        self:Remove()
    end
    return true
end

function ENT:Think()
    local ply = self.BarCarrier
    if IsValid(ply) then
        if not self:IsPlayerHolding() then
            self.BarCarrier = nil
        elseif self:CanRefill(ply) then
            for _, station in ipairs(ents.FindInSphere(self:GetPos(), 100)) do
                if self:Refill(station, ply) then break end
            end
        end
    end
    if not IsValid(self) then return end
    self:NextThink(CurTime()+.1)
    return true
end

function ENT:OnTakeDamage(info)
    self:TakePhysicsDamage(info)
end

