-- oink.industries
-- lua source: addons/rp_bar/lua/entities/rp_bar_drink.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Напиток"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "DrinkKind")
    self:NetworkVar("Float", 0, "Portion")
end

function ENT:Initialize()
    if CLIENT then return end
    if not RPBar.Types[self:GetDrinkKind()] then self:SetDrinkKind("beer") end
    self:SetModel(RPBar.Path .. self:GetDrinkKind() .. "_cup.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    self.BarExpires = CurTime() + 600
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:SetMass(1) phys:Wake() end
end

if CLIENT then
    function ENT:DrawTranslucent()
        RPBar.DrawDrink(self, self:GetDrinkKind(), self:GetPortion())
    end
    function ENT:Draw() end
    function ENT:OnRemove()
        RPBar.RemoveParts(self)
    end
    return
end

function ENT:Use(ply)
    if self.BarTaken or not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
    if ply:GetPos():DistToSqr(self:GetPos()) > 130*130 then return end
    if ply:HasWeapon("weapon_rp_bar_drink") then
        ply:ChatPrint("У вас уже есть напиток. ЛКМ — выпить, ПКМ — передать или поставить.")
        return
    end
    self.BarTaken = true
    local weapon = ply:Give("weapon_rp_bar_drink")
    if not IsValid(weapon) then self.BarTaken = nil return end
    weapon:SetDrinkKind(self:GetDrinkKind())
    weapon:SetPortion(self:GetPortion())
    ply:SelectWeapon("weapon_rp_bar_drink")
    self:Remove()
end

function ENT:Think()
    if CurTime() >= self.BarExpires then self:Remove() end
    self:NextThink(CurTime()+1)
    return true
end

